const [noteUrl] = chrome.runtime.getManifest().host_permissions;

async function readSiteLogins(origin) {
  if (!(await chrome.extension.isAllowedFileSchemeAccess())) {
    throw new Error("请在扩展详情里开启「允许访问文件网址」。");
  }

  let note;
  try {
    const response = await fetch(noteUrl, { cache: "no-store" });
    if (!response.ok) {
      throw new Error("File read failed");
    }
    note = await response.text();
  } catch {
    throw new Error("无法读取固定笔记，请检查文件路径。");
  }

  const logins = findLogins(note, origin);
  if (!logins.length) {
    throw new Error("固定笔记里没有当前站点的记录。");
  }
  const invalid = logins.find(login => login.invalid);
  if (invalid) {
    throw new Error(`笔记第 ${invalid.lineNumber} 行格式有误，请检查列数和引号。`);
  }
  return logins;
}

function webOrigin(address) {
  try {
    const url = new URL(address);
    if ((url.protocol === "https:" || url.protocol === "http:") &&
        !url.username && !url.password) {
      return url.origin;
    }
  } catch {
    return null;
  }
  return null;
}

function spaceColumns(row) {
  const token = /("(?:[^"\\]|\\.)*"|[^ \t]+)(?:[ \t]+|$)/y;
  const columns = [];
  try {
    while (token.lastIndex < row.length) {
      if (row[token.lastIndex] === "#") {
        break;
      }
      const match = token.exec(row);
      if (!match) {
        return [];
      }
      const field = match[1];
      columns.push({
        value: field.startsWith('"') ? JSON.parse(field) : field,
        start: match.index,
        end: match.index + field.length
      });
    }
  } catch {
    return [];
  }
  return columns;
}

function separatedColumns(row, delimiter) {
  const quoted = delimiter === "," ? /"(?:[^"]|"")*"/y : /"(?:[^"\\]|""|\\.)*"/y;
  const columns = [];
  let offset = 0;
  while (offset <= row.length) {
    const start = offset + row.slice(offset).match(/^ */)[0].length;
    if (row[start] === "#") {
      break;
    }

    let end, next, value, comment;
    if (row[start] === '"') {
      quoted.lastIndex = start;
      const match = quoted.exec(row);
      if (!match) {
        return [];
      }
      end = quoted.lastIndex;
      next = end + row.slice(end).match(/^ */)[0].length;
      comment = next > end && row[next] === "#";
      if (!comment && next < row.length && row[next] !== delimiter) {
        return [];
      }
      value = match[0].slice(1, -1).replaceAll('""', '"');
      if (delimiter === "\t") {
        try {
          value = JSON.parse(match[0]);
        } catch {
          // Spreadsheet quoting uses doubled quotes rather than JSON escapes.
        }
      }
    } else {
      const boundary = row.indexOf(delimiter, start);
      next = boundary === -1 ? row.length : boundary;
      const field = row.slice(start, next);
      const commentStart = field.search(/[ \t]+#/);
      comment = commentStart !== -1;
      value = (comment ? field.slice(0, commentStart) : field).trimEnd();
      end = start + value.length;
    }

    columns.push({ value, start, end });
    if (comment || next === row.length) {
      break;
    }
    offset = next + 1;
  }
  return columns;
}

function parseLoginRow(raw, delimiter, origin) {
  const row = raw.trimStart();
  const indent = raw.length - row.length;
  const columns = delimiter ? separatedColumns(row, delimiter) : spaceColumns(row.trimEnd());
  const [address, name, pass, totp] = columns.map(column => column.value);
  if (columns.length < 3 || columns.length > 4 || webOrigin(address) !== origin ||
      (!name && !pass && !totp)) {
    return { invalid: true };
  }
  const ranges = columns.map(({ start, end }) => [indent + start, indent + end]);
  return { name, pass, totp, raw, ranges };
}

function findLogins(note, origin) {
  const logins = [];
  const lines = note.split(/\r?\n/);
  for (let index = 0; index < lines.length; index++) {
    const row = lines[index].trimStart();
    const first = row.match(/^(?:"(https?:\/\/[^"]+)"|(https?:\/\/[^, \t]+))/i);
    if (first && webOrigin(first[1] ?? first[2]) === origin) {
      const rest = row.slice(first[0].length);
      let delimiter = "";
      if (/^ *,/.test(rest)) {
        delimiter = ",";
      } else if (/^ *\t[^\t]*\t/.test(rest)) {
        delimiter = "\t";
      }
      logins.push({ ...parseLoginRow(lines[index], delimiter, origin), lineNumber: index + 1 });
    }
  }
  return logins;
}

function resolveSelectedLogin(originalLogins, selected, currentLogins) {
  const sameName = currentLogins.filter(login => login.name === selected.name);
  if (sameName.length === 1 && originalLogins.filter(login => login.name === selected.name).length === 1) {
    return sameName[0];
  }
  return sameName.find(login => login.lineNumber === selected.lineNumber &&
    login.pass === selected.pass && login.totp === selected.totp);
}

async function fillTab(tab, origin, fields) {
  const [activeTab] = await chrome.tabs.query({ active: true, currentWindow: true });
  if (activeTab?.id !== tab.id || webOrigin(activeTab.url) !== origin) {
    return false;
  }
  const [{ result }] = await chrome.scripting.executeScript({
    target: { tabId: tab.id },
    func: fillFocusedLogin,
    args: [origin, fields]
  });
  return result === true;
}

function fillFocusedLogin(origin, { username, password, code }) {
  if (location.origin !== origin) {
    return false;
  }

  const field = document.activeElement;
  if (!(field instanceof HTMLInputElement) || field.matches(":disabled") || field.readOnly) {
    return false;
  }

  const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set;
  function fill(input, value) {
    setter.call(input, value);
    input.dispatchEvent(new Event("input", { bubbles: true }));
  }

  const isCodeField = field.autocomplete.split(/\s+/).includes("one-time-code");
  if (code) {
    if ((!isCodeField && !["text", "tel", "number"].includes(field.type)) ||
        (field.maxLength >= 0 && field.maxLength < code.length)) {
      return false;
    }
    fill(field, code);
    return true;
  }
  if (isCodeField) {
    return false;
  }
  if (field.type === "password" && password) {
    fill(field, password);
    return true;
  }
  if (!username || !["text", "email", "tel"].includes(field.type)) {
    return false;
  }

  const form = field.form;
  fill(field, username);
  if (form?.isConnected && password) {
    const passwordFields = Array.from(form.elements).filter(input =>
      input instanceof HTMLInputElement && input.type === "password" &&
      !input.matches(":disabled") && !input.readOnly && input.checkVisibility({
        visibilityProperty: true,
        opacityProperty: true
      })
    );
    if (passwordFields.length === 1) {
      fill(passwordFields[0], password);
    }
  }
  return true;
}
