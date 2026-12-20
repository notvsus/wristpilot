#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v xcodegen >/dev/null 2>&1; then
  brew install xcodegen
fi

xcodegen generate

rm -rf build
mkdir -p build

set -o pipefail
xcodebuild \
  -project OpenCodeWatch.xcodeproj \
  -scheme OpenCodeWatchHost \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/OpenCodeWatch.xcarchive \
  archive \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" 2>&1 | tail -n 120

APP="build/OpenCodeWatch.xcarchive/Products/Applications/OpenCodeWatchHost.app"
if [ ! -d "$APP" ]; then
  echo "Missing host app at $APP" >&2
  exit 1
fi
if ! find "$APP/Watch" -maxdepth 1 -name '*.app' 2>/dev/null | grep -q .; then
  echo "Missing embedded Watch app under $APP/Watch" >&2
  find "$APP" -maxdepth 3 -print >&2
  exit 1
fi

mkdir -p build/Payload
cp -R "$APP" build/Payload/
(cd build && zip -qry OpenCodeWatch.ipa Payload)

echo "IPA contents:"
unzip -l build/OpenCodeWatch.ipa | grep -E 'Payload/[^/]+\.app/Info\.plist|Payload/[^/]+\.app/Watch/[^/]+\.app/Info\.plist' || true
ls -lh build/OpenCodeWatch.ipa
