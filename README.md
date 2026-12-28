# WAIncognito App (Desktop & Android)

Desktop and Android wrappers around [WAIncognito](https://github.com/tomer8007/whatsapp-web-incognito) — invisible mode for WhatsApp Web that blocks read receipts, status view receipts, and presence updates, restores deleted/edited messages, and more.

- **Releases (Installers, APK, Zips):** https://github.com/moodynooby/whatsapp-web-incognito-app/releases
- **Extension-only repo (Firefox & Chrome, clean fork):** https://github.com/moodynooby/whatsapp-web-incognito (mounted here as the `ext/` submodule)
- **Firefox Add-ons (AMO):** https://addons.mozilla.org/en-US/firefox/addon/whatsapp-incognito/
- **Original Chrome Web Store:** https://chrome.google.com/webstore/detail/waincognito/alhmbbnlcggfcjjfihglopfopcbigmil

![image](https://user-images.githubusercontent.com/11458759/226142143-70a7bbbd-2f20-4b0d-9a19-ce2342edbae5.png)

## Supported Shells

| Target | Location | Status | Outputs |
|---|---|---|---|
| **Desktop — Electron** | `app/electron/` | **Stable (default)** | Linux (AppImage, `.deb`, `.rpm`, `.pacman`), Windows (NSIS) |
| **Desktop — Tauri v2** | `tauri/` | **Beta / Experimental (all platforms)** | Windows, macOS, Linux (see [tauri/README.md](tauri/README.md)) |
| **Android — GeckoView** | `app/android/` | Supported | Android APK |
| **Browser extensions** | `ext/` (`moodynooby/whatsapp-web-incognito`) | Live on AMO / CWS | Firefox (`.zip`/`.xpi`), Chrome (`.zip`) |

## Notable Features
- Block outgoing read receipts ("blue ticks") and decide when to send them later
- Independent **View statuses privately** toggle (`hideStatusViews`)
- Block typing and online/last-seen updates (also hides others')
- Restore deleted messages, deleted statuses, and original versions of edited messages
- Keep copies of disappearing messages & delete for everyone at any time
- Blur chat list, messages, media, and profile pictures
- Notifications (toasts) on deleted/edited messages
- Hidetag, Send later / receipt scheduler, status downloading, device type badges
- Desktop extras: system tray, autostart on login, safety delay, privacy screen lock (PIN), media auto-download guard

## Settings

Settings are defined in [shared/settings_schema.js](shared/settings_schema.js) (27 shared + 1 desktop-only) and kept in sync with upstream's [core/options_schema.js](core/options_schema.js):

| Group | Settings |
|---|---|
| **Privacy** | `readConfirmationsHook`, `hideStatusViews`, `onlineUpdatesHook`, `typingUpdatesHook`, `privacyScreenLockEnabled`, `privacyScreenLockPIN`, `privacyScreenLockIdleMinutes` |
| **Messages** | `saveDeletedMsgs`, `saveDeletedStatus`, `saveEdits`, `keepDisappearing`, `deleteForEveryoneAnyTime`, `showDeviceTypes`, `autoReceiptOnReplay`, `allowStatusDownload`, `stealthVoiceNotes`, `mediaAutoDownloadGuard`, `showReadWarning` |
| **Notifications** | `toastOnDelete`, `toastOnEdit` |
| **Screen** | `blurChatList`, `blurMessages`, `blurMedia`, `blurAvatars` |
| **Utilities** | `hidetagEnabled`, `sendLaterEnabled` |
| **Timing** | `safetyDelay` |
| **App** | `autostart` (desktop shell only) |

## Building & Testing

```bash
pnpm install

pnpm build             # build all targets (firefox, chrome, electron, geckoview)
pnpm build:electron    # app/.build/             -> Electron desktop app
pnpm build:chrome      # dist/extension/chrome   -> Chrome, "Load unpacked"
pnpm build:firefox     # dist/extension/firefox  -> Firefox
pnpm build:android     # app/android/.../assets  -> GeckoView Android assets

pnpm package:ext       # release/extensions/*.zip + Firefox .xpi
pnpm package:android   # Android APK (requires Android SDK/Gradle)

pnpm verify            # bundle assertions (scripts/verify-bundles.mjs)
pnpm test              # unit tests (app/electron/*.test.js + repo scripts)
pnpm check             # build + package + verify + test, no GUI <- what CI runs
pnpm start             # run the Electron desktop app
pnpm dev               # build, verify, watch, and launch the app
```

Packaging the Electron desktop app:
```bash
pnpm exec electron-builder --linux --x64 --publish never
pnpm exec electron-builder --win --x64 --publish never
```

For the **beta/experimental Tauri v2 shell** (Windows, macOS, and Linux), see [tauri/README.md](tauri/README.md).

> **Linux sandbox note:** The `.deb` install runs with the Chromium zygote sandbox enabled (`chrome-sandbox` setuid `4755` via `postinst`). In dev checkouts (`pnpm start`), `--no-sandbox` is passed explicitly because unprivileged checkouts cannot set root ownership. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) §2 for details.

## How it works
WAIncognito intercepts WebSocket frames between the browser/webview and WhatsApp's servers using a modified `WebSocket` constructor ([core/ws_hook.js](core/ws_hook.js)). Frames are decrypted locally using session keys, decoded from binary XMPP, checked for blocked `read` / `presence` / `played` stanzas, and suppressed when enabled.

For debugging, set `WAdebugMode = true` in the DevTools console to log decrypted incoming/outgoing payloads.

## CI & Releasing

- [`ci.yml`](.github/workflows/ci.yml) runs on every push/PR: version validation, build, extension packaging, bundle assertions, unit tests, and Electron packaging checks on Linux & Windows.
- [`release.yml`](.github/workflows/release.yml) runs on push to `master` (when `package.json` version changes) or `v*` tags: verifies, builds Electron (Linux + Windows), Chrome/Firefox extensions, and Android APK, publishes the GitHub Release, and updates the Linux package repos.

Store submission (Chrome Web Store, AMO) is not automated; extension zips are attached to each GitHub Release and maintained in [moodynooby/whatsapp-web-incognito](https://github.com/moodynooby/whatsapp-web-incognito).

## Privacy
No data is ever transmitted anywhere. See the upstream privacy policy [here](https://github.com/tomer8007/whatsapp-web-incognito/wiki/Chrome-Extension-Privacy-Policy).
