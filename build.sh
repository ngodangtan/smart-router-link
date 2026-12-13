#!/bin/bash
# Build a distributable Browser Router.app (universal: Apple Silicon + Intel).
#
# Usage:
#   ./build.sh              Build, sign and package into dist/ (.zip and .dmg)
#   ./build.sh --install    Same, then install into /Applications and register it
#
# Signing (optional environment variables):
#   SIGN_IDENTITY   Codesign identity. Default "-" (ad-hoc, works without an Apple account).
#                   For distribution use e.g. "Developer ID Application: Your Name (TEAMID)".
#   NOTARY_PROFILE  notarytool keychain profile. If set (with a Developer ID identity),
#                   the app is notarized and stapled so it opens on any Mac without warnings.
#                   Create one with: xcrun notarytool store-credentials <profile-name>
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="Browser Router"
SCHEME="BrowserRouter"
BUILD_DIR="build"
DIST_DIR="dist"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
INSTALL=false
[[ "${1:-}" == "--install" ]] && INSTALL=true

command -v xcodebuild >/dev/null || { echo "error: Xcode is required (xcode-select --install is not enough)." >&2; exit 1; }

echo "==> Building $APP_NAME (Release, universal)"
rm -rf "$BUILD_DIR" "$DIST_DIR"
xcodebuild \
  -project "$SCHEME.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination "generic/platform=macOS" \
  -derivedDataPath "$BUILD_DIR" \
  ARCHS="arm64 x86_64" \
  ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO \
  -quiet \
  build

APP="$BUILD_DIR/Build/Products/Release/$APP_NAME.app"
[[ -d "$APP" ]] || { echo "error: build product not found at $APP" >&2; exit 1; }

echo "==> Signing with identity: $SIGN_IDENTITY"
if [[ "$SIGN_IDENTITY" == "-" ]]; then
  codesign --force --deep --sign - "$APP"
else
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
fi
codesign --verify --strict "$APP"

mkdir -p "$DIST_DIR"
cp -R "$APP" "$DIST_DIR/"
DIST_APP="$DIST_DIR/$APP_NAME.app"

if [[ -n "${NOTARY_PROFILE:-}" && "$SIGN_IDENTITY" != "-" ]]; then
  echo "==> Notarizing (profile: $NOTARY_PROFILE)"
  ditto -c -k --keepParent "$DIST_APP" "$DIST_DIR/notarize.zip"
  xcrun notarytool submit "$DIST_DIR/notarize.zip" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DIST_APP"
  rm "$DIST_DIR/notarize.zip"
fi

echo "==> Packaging"
ZIP="$DIST_DIR/BrowserRouter.zip"
DMG="$DIST_DIR/BrowserRouter.dmg"
ditto -c -k --keepParent "$DIST_APP" "$ZIP"

STAGING="$(mktemp -d)"
cp -R "$DIST_APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
hdiutil create -quiet -volname "$APP_NAME" -srcfolder "$STAGING" -ov -format UDZO "$DMG"
rm -rf "$STAGING"

if $INSTALL; then
  echo "==> Installing to /Applications"
  pkill -x "$APP_NAME" 2>/dev/null || true
  rm -rf "/Applications/$APP_NAME.app"
  cp -R "$DIST_APP" /Applications/
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
    -f "/Applications/$APP_NAME.app"
fi

echo
echo "Done:"
echo "  $DIST_APP"
echo "  $ZIP"
echo "  $DMG"
