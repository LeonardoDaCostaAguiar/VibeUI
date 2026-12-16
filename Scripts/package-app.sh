#!/bin/bash
# Builds VibeUI.app from the SwiftPM package.
#
# Signing: by default the app is signed ad-hoc with the hardened
# runtime (`--options runtime`). For distribution, set
# CODESIGN_IDENTITY to a Developer ID Application identity, e.g.
#   CODESIGN_IDENTITY="Developer ID Application: Leonardo Aguiar (TEAMID)" ./Scripts/package-app.sh
# and notarize the result afterwards (`xcrun notarytool submit …`).
# Ad-hoc + hardened runtime is fine for local use; it is not a
# substitute for Developer ID signing + notarization for sharing.
#
# Gate de empacotamento (P0-A): este script FALHA (exit != 0) se faltar
# resource bundle, default.metallib compilado de VibeShaders.metal,
# icone ou assinatura valida. Nada de "avisa e continua": um .app sem
# qualquer um desses itens abre quebrado ou sem shaders em silencio.
set -euo pipefail

fail() {
  echo "Erro: $1" >&2
  exit 1
}

for tool in swift sips iconutil codesign xcrun lipo file /usr/libexec/PlistBuddy; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Erro: ferramenta necessária não encontrada: $tool" >&2; exit 1; }
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="VibeUI"
APP="$ROOT/dist/$APP_NAME.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Universal binary: arm64 + x86_64 sempre, sem excecao silenciosa.
# Extra flags for SwiftPM, e.g. SWIFT_BUILD_FLAGS="--disable-sandbox" ./Scripts/package-app.sh
ARCH_FLAGS=(--arch arm64 --arch x86_64)
if [[ -n "${SWIFT_BUILD_FLAGS:-}" ]]; then
  # shellcheck disable=SC2086
  swift build -c release "${ARCH_FLAGS[@]}" $SWIFT_BUILD_FLAGS
  # shellcheck disable=SC2086
  BIN_DIR="$(swift build -c release "${ARCH_FLAGS[@]}" $SWIFT_BUILD_FLAGS --show-bin-path)"
else
  swift build -c release "${ARCH_FLAGS[@]}"
  BIN_DIR="$(swift build -c release "${ARCH_FLAGS[@]}" --show-bin-path)"
fi
[[ -x "$BIN_DIR/VibeUI" ]] || fail "executavel universal nao encontrado em $BIN_DIR/VibeUI."
BUILT_ARCHS="$(lipo -archs "$BIN_DIR/VibeUI")" || fail "lipo nao conseguiu ler as arquiteturas de $BIN_DIR/VibeUI."
echo "Arquiteturas compiladas: $BUILT_ARCHS"
file "$BIN_DIR/VibeUI"
for arch in arm64 x86_64; do
  [[ " $BUILT_ARCHS " == *" $arch "* ]] || fail "binario NAO universal: falta $arch (lipo -archs: $BUILT_ARCHS)."
done

rm -rf "$APP"
mkdir -p "$MACOS" "$RESOURCES"

cp "$BIN_DIR/VibeUI" "$MACOS/VibeUI"
chmod +x "$MACOS/VibeUI"
APP_ARCHS="$(lipo -archs "$MACOS/VibeUI")" || fail "lipo nao conseguiu ler as arquiteturas do .app."
for arch in arm64 x86_64; do
  [[ " $APP_ARCHS " == *" $arch "* ]] || fail "binario do .app NAO universal: falta $arch (lipo -archs: $APP_ARCHS)."
done
echo "Binario universal confirmado no .app: $APP_ARCHS"

# SwiftPM's generated `Bundle.module` accessor looks for the resource bundle in
# Contents/Resources (Bundle.main.resourceURL) or in the .app root. Copying it into
# Contents/MacOS makes the app crash in the first Bundle.module access.
RESOURCE_BUNDLE="$BIN_DIR/VibeUI_VibeUI.bundle"
if [[ ! -d "$RESOURCE_BUNDLE" ]]; then
  RESOURCE_BUNDLE="$BIN_DIR/VibeUI_VibeUI.resources"
fi
if [[ ! -d "$RESOURCE_BUNDLE" ]]; then
  fail "resource bundle não encontrado em $BIN_DIR (esperado VibeUI_VibeUI.bundle). Sem ele o app crasha no primeiro acesso a Bundle.module."
fi
cp -R "$RESOURCE_BUNDLE" "$RESOURCES/"
RESOURCE_BUNDLE_IN_APP="$RESOURCES/$(basename "$RESOURCE_BUNDLE")"
[[ -d "$RESOURCE_BUNDLE_IN_APP" ]] || fail "resource bundle não foi copiado para $RESOURCE_BUNDLE_IN_APP."

# Compila os shaders SwiftUI ([[stitchable]]) para default.metallib.
# VibeShaderLibrary procura Bundle.module/default.metallib e cai para
# ShaderLibrary.default (Contents/Resources) se não achar; copiamos para
# os dois lugares para nenhum caminho ficar sem shader em silêncio.
METAL_SOURCE="$ROOT/Sources/VibeUI/VibeShaders.metal"
[[ -f "$METAL_SOURCE" ]] || fail "fonte Metal não encontrado: $METAL_SOURCE"
AIR_FILE="$ROOT/dist/VibeShaders.air"
METALLIB_FILE="$ROOT/dist/default.metallib"
xcrun -sdk macosx metal -c "$METAL_SOURCE" -o "$AIR_FILE" -mmacosx-version-min=14.0 \
  || fail "xcrun metal falhou ao compilar $METAL_SOURCE."
xcrun -sdk macosx metallib "$AIR_FILE" -o "$METALLIB_FILE" \
  || fail "xcrun metallib falhou ao gerar $METALLIB_FILE."
[[ -s "$METALLIB_FILE" ]] || fail "default.metallib gerado vazio ou ausente: $METALLIB_FILE"
cp "$METALLIB_FILE" "$RESOURCES/default.metallib"
cp "$METALLIB_FILE" "$RESOURCE_BUNDLE_IN_APP/default.metallib"
[[ -s "$RESOURCES/default.metallib" ]] || fail "default.metallib ausente em $RESOURCES."
[[ -s "$RESOURCE_BUNDLE_IN_APP/default.metallib" ]] || fail "default.metallib ausente em $RESOURCE_BUNDLE_IN_APP."

# Build the .icns from the largest asset in AppIcon.appiconset (nothing is committed as .icns).
ICON_SET="$ROOT/Sources/VibeUI/Resources/Assets.xcassets/AppIcon.appiconset"
SOURCE_ICON="$(for file in "$ICON_SET"/*.png; do
  width="$(sips -g pixelWidth "$file" 2>/dev/null | awk '/pixelWidth/ {print $2}')"
  echo "$width|$file"
done | sort -t'|' -k1,1 -rn | head -1 | cut -d'|' -f2-)"

if [[ -z "${SOURCE_ICON:-}" || ! -f "$SOURCE_ICON" ]]; then
  fail "nenhum PNG encontrado em $ICON_SET; o app ficaria sem ícone próprio."
fi
if [[ -n "${SOURCE_ICON:-}" && -f "$SOURCE_ICON" ]]; then
  ICONSET="$ROOT/dist/AppIcon.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  for size in 16 32 128 256 512; do
    sips -z "$size" "$size" "$SOURCE_ICON" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    sips -z "$((size * 2))" "$((size * 2))" "$SOURCE_ICON" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
  done
  iconutil -c icns "$ICONSET" -o "$RESOURCES/VibeUI.icns" \
    || fail "iconutil falhou ao gerar $RESOURCES/VibeUI.icns."
  rm -rf "$ICONSET"
fi
[[ -s "$RESOURCES/VibeUI.icns" ]] || fail "ícone ausente ou vazio: $RESOURCES/VibeUI.icns"

ICON_BUNDLE="$ROOT/Sources/VibeUI/Resources/AppIcon.icon"
[[ -f "$ICON_BUNDLE/icon.json" ]] || fail "AppIcon.icon ausente: $ICON_BUNDLE"
ACTOOL_OUT="$ROOT/dist/actool-icon"
rm -rf "$ACTOOL_OUT"
mkdir -p "$ACTOOL_OUT"
xcrun actool "$ICON_BUNDLE" \
  --compile "$ACTOOL_OUT" \
  --output-format human-readable-text \
  --notices --warnings --errors \
  --output-partial-info-plist "$ACTOOL_OUT/partial.plist" \
  --app-icon AppIcon \
  --include-all-app-icons \
  --enable-on-demand-resources NO \
  --development-region en \
  --target-device mac \
  --minimum-deployment-target 26.0 \
  --platform macosx \
  || fail "actool falhou ao compilar $ICON_BUNDLE (requer Xcode 26 ou mais novo)."
[[ -s "$ACTOOL_OUT/Assets.car" ]] || fail "actool nao gerou Assets.car em $ACTOOL_OUT."
cp "$ACTOOL_OUT/Assets.car" "$RESOURCES/Assets.car"
rm -rf "$ACTOOL_OUT"
[[ -s "$RESOURCES/Assets.car" ]] || fail "Assets.car ausente ou vazio: $RESOURCES/Assets.car"

cp "$ROOT/Info.plist" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable VibeUI" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string VibeUI.icns" "$CONTENTS/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile VibeUI.icns" "$CONTENTS/Info.plist" \
  || fail "não foi possível registrar CFBundleIconFile no Info.plist."

# Sign with the hardened runtime. A Developer ID identity signs for
# distribution; ad-hoc (`-`) signs for local use only.
SIGN_IDENTITY="${CODESIGN_IDENTITY:-}"
if [[ -n "$SIGN_IDENTITY" ]]; then
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP" \
    || fail "não foi possível assinar com '$SIGN_IDENTITY'."
else
  echo "AVISO: assinatura ad-hoc, SEM Developer ID e SEM notarizacao (sem certificado nao ha notarizacao). O Gatekeeper pode bloquear a abertura em outro Mac ate haver certificado e notarytool."
  codesign --force --deep --options runtime --sign - "$APP" \
    || fail "não foi possível assinar o app (ad-hoc). Rode 'codesign --force --deep --options runtime --sign - \"$APP\"' manualmente para ver o erro."
fi

# Assinatura inválida é falha de empacotamento, não aviso.
codesign --verify --deep --strict "$APP" \
  || fail "a assinatura não passou em 'codesign --verify --deep --strict'."

# Verificação final do gate: tudo que o app precisa em runtime existe.
[[ -x "$MACOS/VibeUI" ]] || fail "executável ausente: $MACOS/VibeUI"
[[ -d "$RESOURCE_BUNDLE_IN_APP" ]] || fail "resource bundle ausente no .app: $RESOURCE_BUNDLE_IN_APP"
[[ -s "$RESOURCES/default.metallib" ]] || fail "default.metallib ausente no .app: $RESOURCES/default.metallib"
[[ -s "$RESOURCE_BUNDLE_IN_APP/default.metallib" ]] || fail "default.metallib ausente no resource bundle do .app."
[[ -s "$RESOURCES/VibeUI.icns" ]] || fail "ícone ausente no .app: $RESOURCES/VibeUI.icns"
[[ -s "$RESOURCES/Assets.car" ]] || fail "Assets.car ausente no .app: $RESOURCES/Assets.car"

echo "Aplicativo criado em: $APP"
echo "Gate OK: binario universal ($APP_ARCHS), resource bundle, default.metallib (Resources + resource bundle), ícone e assinatura verificados."
