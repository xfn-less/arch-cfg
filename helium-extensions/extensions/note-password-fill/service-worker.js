importScripts("login.js", "totp.js");

async function fillFromShortcut(tab, useTotp) {
  const origin = webOrigin(tab?.url);
  if (!origin || tab.id === undefined) {
    return false;
  }

  try {
    const logins = await readSiteLogins(origin);
    if (logins.length !== 1) {
      return false;
    }
    const [{ name, pass, totp }] = logins;
    if (useTotp) {
      if (!totp) {
        return false;
      }
      const { code } = await generateTotp(totp);
      return await fillTab(tab, origin, { code });
    }
    return (name || pass) && await fillTab(tab, origin, { username: name, password: pass });
  } catch {
    return false;
  }
}

async function isCurrentPopupTab(tab) {
  const [activeTab] = await chrome.tabs.query({ active: true, lastFocusedWindow: true });
  return activeTab?.id === tab.id && activeTab.windowId === tab.windowId &&
    webOrigin(activeTab.url) === webOrigin(tab.url);
}

function isInactivePopupError(error) {
  return error?.message?.startsWith("Cannot show popup for an inactive window.") ||
    error?.message === "Could not find an active browser window.";
}

async function openShortcutPopup(tab, useTotp) {
  if (tab?.id === undefined || tab.windowId === undefined || !(await isCurrentPopupTab(tab))) {
    return;
  }

  const popupTarget = { windowId: tab.windowId };
  if (useTotp) {
    await chrome.action.setPopup({ tabId: tab.id, popup: "popup.html?totp" });
  }
  try {
    if (await isCurrentPopupTab(tab)) {
      await chrome.action.openPopup(popupTarget);
    }
  } catch (error) {
    if (!isInactivePopupError(error)) {
      throw error;
    }

    // A focus transition can briefly prevent Chrome from opening the popup.
    await new Promise(resolve => setTimeout(resolve, 120));
    const browserWindow = await chrome.windows.getLastFocused().catch(() => null);
    if (browserWindow?.id === tab.windowId && browserWindow.focused && await isCurrentPopupTab(tab)) {
      try {
        await chrome.action.openPopup(popupTarget);
      } catch (retryError) {
        if (!isInactivePopupError(retryError)) {
          throw retryError;
        }
      }
    }
  } finally {
    if (useTotp) {
      await chrome.action.setPopup({ tabId: tab.id, popup: "popup.html" }).catch(() => {});
    }
  }
}

chrome.commands.onCommand.addListener(async (command, tab) => {
  if (command !== "login" && command !== "verification-code") {
    return;
  }
  const target = tab ?? (await chrome.tabs.query({ active: true, lastFocusedWindow: true }))[0];
  const useTotp = command === "verification-code";
  if (!(await fillFromShortcut(target, useTotp))) {
    await openShortcutPopup(target, useTotp);
  }
});
