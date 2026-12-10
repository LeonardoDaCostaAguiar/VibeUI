#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="VibeUI"
APP="$ROOT/dist/$APP_NAME.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
APP_VERSION="${APP_VERSION:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/Info.plist")}"
APP_BUILD_NUMBER="${APP_BUILD_NUMBER:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$ROOT/Info.plist")}"

if [[ -n "${SWIFT_BUILD_FLAGS:-}" ]]; then
  swift build -c release $SWIFT_BUILD_FLAGS
  BUILD_DIR="$(swift build -c release $SWIFT_BUILD_FLAGS --show-bin-path)"
else
  swift build -c release
  BUILD_DIR="$(swift build -c release --show-bin-path)"
fi

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES"

cp "$BUILD_DIR/VibeUI" "$MACOS/VibeUI"
chmod +x "$MACOS/VibeUI"

RESOURCE_BUNDLE="$BUILD_DIR/VibeUI_VibeUI.bundle"
if [[ ! -d "$RESOURCE_BUNDLE" ]]; then
  RESOURCE_BUNDLE="$BUILD_DIR/VibeUI_VibeUI.resources"
fi
if [[ -d "$RESOURCE_BUNDLE" ]]; then
  cp -R "$RESOURCE_BUNDLE" "$RESOURCES/"
else
  echo "Aviso: resource bundle não encontrado em .build/release; o app pode não abrir." >&2
fi

for localization in pt-BR en es; do
  mkdir -p "$RESOURCES/$localization.lproj"
  cp "$ROOT/Sources/VibeUI/Resources/$localization.lproj/InfoPlist.strings" "$RESOURCES/$localization.lproj/InfoPlist.strings"
done

ICON_SET="$ROOT/Sources/VibeUI/Resources/Assets.xcassets/AppIcon.appiconset"
if [[ -f "$ICON_SET/icon-mac-512x512@2x.png" ]]; then
  ICONSET="$ROOT/dist/AppIcon.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  for size in 16 32 128 256 512; do
    cp "$ICON_SET/icon-mac-${size}x${size}.png" "$ICONSET/icon_${size}x${size}.png"
    cp "$ICON_SET/icon-mac-${size}x${size}@2x.png" "$ICONSET/icon_${size}x${size}@2x.png"
  done
  iconutil -c icns "$ICONSET" -o "$RESOURCES/VibeUI.icns"
  rm -rf "$ICONSET"
else
  echo "Aviso: nenhum PNG encontrado em AppIcon.appiconset; o app ficará sem ícone próprio." >&2
fi

cp "$ROOT/Info.plist" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable VibeUI" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $APP_VERSION" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $APP_BUILD_NUMBER" "$CONTENTS/Info.plist"
if [[ -f "$RESOURCES/VibeUI.icns" ]]; then
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string VibeUI.icns" "$CONTENTS/Info.plist" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile VibeUI.icns" "$CONTENTS/Info.plist"
fi

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || \
  echo "Aviso: não foi possível assinar o app (rode 'codesign --force --deep --sign - \"$APP\"' manualmente)." >&2

echo "Aplicativo criado em: $APP"
