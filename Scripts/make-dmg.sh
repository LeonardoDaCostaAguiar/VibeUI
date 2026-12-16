#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/dist/VibeUI.app"
DMG="$ROOT/dist/VibeUI-macOS.dmg"
if [[ ! -d "$APP" ]]; then
  echo "Erro: $APP nao existe. Rode ./Scripts/package-app.sh antes." >&2
  exit 1
fi
if ! command -v create-dmg >/dev/null 2>&1; then
  echo "Erro: create-dmg nao encontrado. Instale com: brew install create-dmg" >&2
  exit 1
fi
# create-dmg copia o CONTEUDO da pasta fonte para a raiz do DMG:
# passar o .app direto colocaria Contents/ na raiz. Staging com so
# o bundle dentro e o que faz VibeUI.app aparecer na janela.
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/VibeUI.app"
rm -f "$DMG"
create-dmg \
  --volname "VibeUI" \
  --background "$ROOT/Scripts/dmg-background.png" \
  --window-pos 200 120 \
  --window-size 720 440 \
  --icon-size 128 \
  --icon "VibeUI.app" 200 200 \
  --app-drop-link 520 200 \
  --text-size 13 \
  --hide-extension "VibeUI.app" \
  --no-internet-enable \
  "$DMG" \
  "$STAGE"
echo "DMG criado em: $DMG"
