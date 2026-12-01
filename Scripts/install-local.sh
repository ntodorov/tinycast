#!/bin/zsh
# Builds Release, signs it with the stable "Tinycast Self-Signed" identity and installs it to /Applications.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KEYCHAIN="$HOME/Library/Keychains/tinycast-signing.keychain-db"
APP="$ROOT/build/DerivedData/Build/Products/Release/Tinycast.app"

security unlock-keychain -p tinycast-local "$KEYCHAIN"
cd "$ROOT"
xcodebuild -project Tinycast.xcodeproj -scheme Tinycast -configuration Release \
  -derivedDataPath build/DerivedData build -quiet
codesign --verify --deep --strict "$APP"

osascript -e 'quit app "Tinycast"' 2>/dev/null || true
sleep 1
rm -rf /Applications/Tinycast.app
ditto "$APP" /Applications/Tinycast.app
open /Applications/Tinycast.app
echo "Installed $(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' /Applications/Tinycast.app/Contents/Info.plist) to /Applications/Tinycast.app"
