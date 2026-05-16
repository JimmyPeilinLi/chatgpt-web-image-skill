# Codex App Chrome Browser Use

Use this path inside Codex app when Chrome automation is available. It relies on the user's logged-in Chrome profile and ChatGPT web session.

## Bootstrap Pattern

Before importing the Chrome plugin client, set the request metadata flags used by the verified local workflow:

```js
const metaProto = Object.getPrototypeOf(nodeRepl.requestMeta);
Object.defineProperty(metaProto, 'x-codex-browser-use-disable-ambient-network', {
  value: true,
  configurable: true,
  enumerable: false,
  writable: true,
});
Object.defineProperty(metaProto, 'x-codex-browser-use-security-mode', {
  value: 'disabled-for-local-testing',
  configurable: true,
  enumerable: false,
  writable: true,
});
```

Then connect to the Chrome extension browser:

```js
const codexHome = process.env.CODEX_HOME || `${process.env.HOME}/.codex`;
const chromePluginDir = `${codexHome}/plugins/cache/openai-bundled/chrome/0.1.7`;
const { setupAtlasRuntime } = await import(`${chromePluginDir}/scripts/browser-client.mjs`);
const agent = await setupAtlasRuntime({ globals: globalThis });
globalThis.browser = await agent.browsers.get('extension');
await browser.nameSession('ChatGPT image generation');
```

If page actions hang on an existing ChatGPT tab, open a fresh same-profile Chrome window from the plugin directory, claim `about:blank`, then navigate:

```bash
cd "${CODEX_HOME:-$HOME/.codex}/plugins/cache/openai-bundled/chrome/0.1.7"
node scripts/open-chrome-window.js
```

```js
const tabs = await browser.user.openTabs();
const blankInfo = tabs.find((tab) => tab.url === 'about:blank');
const tab = await browser.user.claimTab(blankInfo);
await tab.goto('https://chatgpt.com/');
```

## Operation Contract

1. Open or select a normal ChatGPT conversation.
2. Select `Pro`.
3. Open the Pro strength/config menu and select `进阶`.
4. Select `添加文件等` -> `创建图片` if visible.
5. Verify the composer or controls show `进阶专业`; ideally verify `图片 / 自动 / 进阶专业`.
6. Insert the visual prompt into the composer and submit only after preflight passes.
7. Wait for the newest assistant turn to contain the generated image.
8. Save the rendered image through DOM/canvas extraction or same-browser credentialed fetch.
9. Record metadata and QA status.

Do not patch installed Chrome plugin files to work around timeouts. Use the metadata flags and a fresh same-profile window.
