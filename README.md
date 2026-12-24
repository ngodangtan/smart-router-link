# Browser Router

A small macOS app (14.0+) that becomes your default browser and sends each clicked link to the browser you choose, based on URL prefix rules. Links that match no rule open in a fallback browser you pick (Safari by default).

## Build

Use the script. It works on any Mac with Xcode installed and doesn't need an Apple account:

```sh
./build.sh              # builds dist/Browser Router.app, dist/BrowserRouter.zip, dist/BrowserRouter.dmg
./build.sh --install    # also installs into /Applications and registers with Launch Services
```

The app is universal (Apple Silicon and Intel) and needs macOS 14 or later. By default it is ad-hoc signed.

### Running the app on another Mac

**Copy the .dmg or .zip** to the other Mac, then drag the app into `/Applications`.

**First launch:** macOS blocks a downloaded ad-hoc-signed app. Allow it in one of two ways:
- Open it once, then go to **System Settings › Privacy & Security** and click **Open Anyway**.
- Or run this in Terminal:
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Browser Router.app"
  ```

**Building on the other Mac** with `./build.sh --install` avoids the warning completely.

**No-warning distribution (needs a paid Apple Developer account):**

```sh
xcrun notarytool store-credentials browser-router   # one-time setup
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" NOTARY_PROFILE=browser-router ./build.sh
```

## Set Browser Router as the default browser

1. Open **Browser Router** from `/Applications` once. This registers it with Launch Services as an http/https handler.
2. Click **Set as Default** in the app window, then confirm with **Use "Browser Router"** in the macOS dialog.
   Or: open **System Settings › Desktop & Dock › Default web browser** and choose **Browser Router**.
3. The status line in the window turns green.

If Browser Router is missing from the list, re-register it:

```sh
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "/Applications/Browser Router.app"
```

To undo, choose another browser in the same System Settings menu.

## Rules

- Rules are checked from top to bottom. The first match wins.
- Matching ignores case and respects URL boundaries. For example, `https://google.com` matches `https://google.com/search` but not `https://google.com.vn` or `https://google.com.evil.com`.
- `https://github.com/` and `https://github.com` both match the site's home page. A user name or password in a link is ignored when matching.
- A prefix with no scheme, such as `github.com`, matches both http and https.
- Links that match no rule, or whose rule points to a browser that isn't installed, open in the **Fallback browser** chosen in the app window. It defaults to Safari, which is also used if the chosen fallback is uninstalled.
- Rules are saved in UserDefaults.

## Move your settings to another Mac

1. Click **Export…** at the top right of the window and save `Browser Router Settings.json`. The file holds your rules (in order) and your fallback browser.
2. Copy the file to the other Mac, open Browser Router there and click **Import…**.
3. If that Mac already has rules or a fallback browser other than Safari, confirm **Replace**. Importing replaces its rules and fallback browser; it doesn't merge them.

If a rule points to a browser that isn't installed on the new Mac, it shows as "(not installed)", and its links open in the fallback browser until you install that browser or pick another.
