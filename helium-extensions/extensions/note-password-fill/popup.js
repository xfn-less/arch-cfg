const status = document.querySelector("#status");
const accountList = document.querySelector("#accounts");
const codeOutput = document.querySelector("#code");
const accountKeys = "abcdefghijklmnopqrstuvwxyz";
let codeTimer;

function clearCode() {
  clearTimeout(codeTimer);
  codeOutput.hidden = true;
  codeOutput.textContent = "";
}

async function copyPassword(password) {
  try {
    await navigator.clipboard.writeText(password);
    window.close();
  } catch {
    status.textContent = "无法复制，请手动填写。";
  }
}

function recordText(login, runAction, totpMode) {
  const text = document.createElement("span");
  text.className = "record";
  const accountAction = totpMode
    ? login.totp && ["验证码", () => runAction(login, true)]
    : (login.name || login.pass) && ["填充登录", () => runAction(login, false)];
  const actions = [
    null,
    accountAction,
    login.pass && ["复制密码", () => copyPassword(login.pass)],
    login.totp && ["验证码", () => runAction(login, true)]
  ];

  let offset = login.ranges[1][0];
  for (const [index, [start, end]] of login.ranges.entries()) {
    const action = actions[index];
    if (!action) {
      continue;
    }
    const button = document.createElement("button");
    [button.title, button.onclick] = action;
    button.textContent = index === 3 ? "验证码" : login.raw.slice(start, end);
    text.append(login.raw.slice(offset, start), button);
    offset = end;
  }
  text.append(login.raw.slice(offset));
  return text;
}

function showAccounts(logins, runAction, totpMode) {
  const pageCount = Math.ceil(logins.length / accountKeys.length);
  const hint = document.querySelector("#account-hint");
  const pagination = document.querySelector("#pages");
  const previous = document.querySelector("#previous");
  const next = document.querySelector("#next");
  const pageLabel = document.querySelector("#page-count");
  let page = 0;
  let visibleLogins = [];
  hint.textContent = totpMode ? "按字母填验证码" : "按字母填登录";

  function showPage(index) {
    if (index < 0 || index >= pageCount) {
      return;
    }
    page = index;
    const start = page * accountKeys.length;
    visibleLogins = logins.slice(start, start + accountKeys.length);
    const rows = visibleLogins.map((login, rowIndex) => {
      const row = document.createElement("li");
      if (logins.length > 1) {
        const key = document.createElement("kbd");
        key.textContent = accountKeys[rowIndex];
        row.append(key);
      }
      row.append(recordText(login, runAction, totpMode));
      return row;
    });
    accountList.replaceChildren(...rows);
    accountList.scrollTop = 0;
    previous.disabled = page === 0;
    next.disabled = page === pageCount - 1;
    pageLabel.textContent = `${page + 1} / ${pageCount}`;
    clearCode();
    status.textContent = "";
    accountList.focus({ preventScroll: true });
  }

  accountList.hidden = false;
  showPage(0);
  if (pageCount > 1) {
    pagination.hidden = false;
    previous.onclick = () => showPage(page - 1);
    next.onclick = () => showPage(page + 1);
  }
  if (logins.length > 1) {
    document.addEventListener("keydown", event => {
      if (event.ctrlKey || event.altKey || event.metaKey || event.repeat || event.isComposing) {
        return;
      }
      if (pageCount > 1 && (event.key === "[" || event.key === "]")) {
        event.preventDefault();
        showPage(page + (event.key === "[" ? -1 : 1));
        return;
      }
      if (!/^[a-z]$/i.test(event.key)) {
        return;
      }
      const login = visibleLogins[accountKeys.indexOf(event.key.toLowerCase())];
      if (login) {
        event.preventDefault();
        void runAction(login, totpMode);
      }
    });
    hint.hidden = false;
  }
}

async function showMatch() {
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  const origin = webOrigin(tab?.url);
  if (!origin) {
    status.textContent = "请切换到 HTTP 或 HTTPS 登录页。";
    return;
  }

  const title = document.querySelector("#site");
  title.textContent = origin;
  title.hidden = false;
  const logins = await readSiteLogins(origin);
  let busy = false;

  async function runAction(selected, useTotp, displayOnly = false) {
    if (busy) {
      return;
    }
    busy = true;
    clearCode();
    status.textContent = "";
    try {
      const currentLogins = await readSiteLogins(origin);
      const login = resolveSelectedLogin(logins, selected, currentLogins);
      if (!login) {
        throw new Error("笔记中的账号已变化，请重新打开扩展再选择。");
      }

      if (!useTotp) {
        const { name, pass } = login;
        if ((name || pass) && await fillTab(tab, origin, { username: name, password: pass })) {
          window.close();
        } else {
          status.textContent = "请点中账号框或密码框，并确认笔记里有对应字段。";
        }
        return;
      }

      if (!login.totp) {
        status.textContent = "这条记录没有 TOTP。";
        return;
      }
      const { code, expiresAt } = await generateTotp(login.totp).catch(() => {
        throw new Error("无法生成验证码，请检查笔记中的 TOTP 密钥或地址。");
      });
      if (!displayOnly && await fillTab(tab, origin, { code }).catch(() => false)) {
        window.close();
        return;
      }
      codeOutput.textContent = code;
      codeOutput.hidden = false;
      codeTimer = setTimeout(clearCode, Math.max(0, expiresAt - Date.now()));
    } catch (error) {
      status.textContent = error.message;
    } finally {
      busy = false;
    }
  }

  const totpMode = new URL(location.href).searchParams.has("totp");
  showAccounts(logins, runAction, totpMode);
  if (logins.length === 1 && totpMode) {
    await runAction(logins[0], true, true);
  }
}

showMatch().catch(error => {
  status.textContent = error.message;
});
