#!/bin/bash
# run-harness.sh - compila e roda o subconjunto puro do VibeUI fora do Xcode.
#
# Uso: ./Scripts/harness/run-harness.sh
# Variaveis: SWIFTC=/caminho/swiftc, HARNESS_KEEP_BUILD=1 mantem o build.
#
# Compila com swiftc direto (sem SwiftPM, sem git) os arquivos puros:
# Localization, AnimationPreset, ColorToken, PresetPalettes,
# ColorMathServices, PerformancePolicy, AppIconVariantMath,
# CodeExportGenerator, os cinco *Exports e SeededRandom, mais o
# HarnessMain.swift de assercoes. No Linux, SwiftUIStub.swift vira um modulo
# SwiftUI minimo (so Color) para os arquivos que importam SwiftUI sem
# usar UI; no macOS usa o SwiftUI real. NativeEngineBadge,
# MapStyleOption e MapDefaults sao shims no HarnessMain.swift porque as
# definicoes reais vivem em arquivos de UI/CoreLocation fora do
# subconjunto puro (MapDefaults espelha os valores de MapLocationService).
#
# Depois das assercoes, despeja todos os snippets exportados
# (100 animacoes, 85 micros, transicoes century/renewed/recipe, 28 paletas,
# 3 estilos de mapa, formatos SwiftUI/Metal) e roda swiftc -parse em
# cada um: export que nao parseia falha o harness com o arquivo nomeado.
# Parse nao e typecheck: SwiftUI/AppKit/metallib/layout continuam
# sendo prova do Mac/CI, nao daqui.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HARNESS_DIR="$ROOT/Scripts/harness"
SRC="$ROOT/Sources/VibeUI"

SWIFTC="${SWIFTC:-}"
if [[ -z "$SWIFTC" && -x "$HOME/workspace/toolchains/swift-6.0.3-RELEASE-ubuntu24.04/usr/bin/swiftc" ]]; then
  SWIFTC="$HOME/workspace/toolchains/swift-6.0.3-RELEASE-ubuntu24.04/usr/bin/swiftc"
fi
if [[ -z "$SWIFTC" ]]; then
  SWIFTC="$(command -v swiftc || true)"
fi
if [[ -z "$SWIFTC" || ! -x "$SWIFTC" ]]; then
  echo "Erro: swiftc nao encontrado. Defina SWIFTC=/caminho/swiftc." >&2
  exit 2
fi
echo "swiftc: $SWIFTC"
"$SWIFTC" --version | head -n 1

BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/vibeui-harness.XXXXXX")"
cleanup() {
  if [[ "${HARNESS_KEEP_BUILD:-0}" == "1" ]]; then
    echo "build mantido em $BUILD_DIR"
  else
    rm -rf "$BUILD_DIR"
  fi
}
trap cleanup EXIT

PURE_FILES=(
  "$SRC/Localization/Localization.swift"
  "$SRC/Models/AnimationPreset.swift"
  "$SRC/Models/PlaybackContract.swift"
  "$SRC/Models/SmoothValueMath.swift"
  "$SRC/Models/ColorToken.swift"
  "$SRC/Models/PresetPalettes.swift"
  "$SRC/Models/StudioPalettePreset.swift"
  "$SRC/Localization/PresetTranslations.swift"
  "$SRC/Models/SavedWorkspace.swift"
  "$SRC/Services/ColorMeasurement.swift"
  "$SRC/Services/ColorMathServices.swift"
  "$SRC/Services/WindowChromeTheme.swift"
  "$SRC/Services/PerformancePolicy.swift"
  "$SRC/Services/AppIconVariantMath.swift"
  "$SRC/Services/CodeExportGenerator.swift"
  "$SRC/Services/CenturyAnimationExports.swift"
  "$SRC/Services/CenturyTransitionExports.swift"
  "$SRC/Services/RenewedAnimationExports.swift"
  "$SRC/Services/RenewedMicroExports.swift"
  "$SRC/Services/RenewedTransitionExports.swift"
  "$SRC/Services/TokenMatchMorphExport.swift"
  "$SRC/Services/RecipeTransitionExports.swift"
  "$SRC/Views/Particles/SeededRandom.swift"
  "$HARNESS_DIR/HarnessMain.swift"
)

for file in "${PURE_FILES[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Erro: arquivo puro nao encontrado: $file" >&2
    exit 2
  fi
done

STUB_FLAGS=()
if [[ "$(uname -s)" == "Linux" ]]; then
  echo "compilando stub SwiftUI (Linux)..."
  "$SWIFTC" -swift-version 6 -emit-module -emit-library \
    -module-name SwiftUI \
    -emit-module-path "$BUILD_DIR/SwiftUI.swiftmodule" \
    "$HARNESS_DIR/SwiftUIStub.swift" \
    -o "$BUILD_DIR/libSwiftUI.so" || exit 1
  STUB_FLAGS=(-I "$BUILD_DIR" -L "$BUILD_DIR" -lSwiftUI -Xlinker -rpath -Xlinker '$ORIGIN')
fi

echo "compilando subconjunto puro (${#PURE_FILES[@]} arquivos)..."
"$SWIFTC" -swift-version 6 -parse-as-library -O ${STUB_FLAGS[@]+"${STUB_FLAGS[@]}"} "${PURE_FILES[@]}" -o "$BUILD_DIR/harness" || exit 1

echo "rodando assercoes + dump de exports..."
mkdir -p "$BUILD_DIR/snippets"
"$BUILD_DIR/harness" --dump-exports "$BUILD_DIR/snippets"
HARNESS_STATUS=$?
if [[ $HARNESS_STATUS -ne 0 ]]; then
  echo "harness: FALHOU nas assercoes (exit $HARNESS_STATUS)." >&2
  exit $HARNESS_STATUS
fi

echo "parseando snippets exportados..."
PARSE_OK=0
PARSE_FAIL=0
FAILED_FILES=()
set -- "$BUILD_DIR"/snippets/*.swift
while [[ $# -gt 0 ]]; do
  BATCH=()
  while [[ $# -gt 0 && ${#BATCH[@]} -lt 40 ]]; do
    BATCH+=("$1")
    shift
  done
  if "$SWIFTC" -parse "${BATCH[@]}" 2>"$BUILD_DIR/parse-error.txt"; then
    PARSE_OK=$((PARSE_OK + ${#BATCH[@]}))
  else
    for snippet in "${BATCH[@]}"; do
      if "$SWIFTC" -parse "$snippet" 2>"$BUILD_DIR/parse-error.txt"; then
        PARSE_OK=$((PARSE_OK + 1))
      else
        PARSE_FAIL=$((PARSE_FAIL + 1))
        FAILED_FILES+=("$(basename "$snippet")")
        echo "PARSE FAIL $(basename "$snippet")"
        head -n 5 "$BUILD_DIR/parse-error.txt"
      fi
    done
  fi
done
echo "snippets parseados: ok=$PARSE_OK fail=$PARSE_FAIL"

# Contagem esperada: 100 animacoes + 85 micros + 70 transicoes century
# (31...100) + 18 renewed + 28 paletas + 3 mapas + 1 token-match (101)
# + 4 recipe (102...105) + 2 formatos = 311. Catalogo que cresce ou
# snippet que some quebra aqui ate a contagem ser atualizada de proposito.
EXPECTED_SNIPPETS=311
PARSED_TOTAL=$((PARSE_OK + PARSE_FAIL))
if [[ $PARSED_TOTAL -ne $EXPECTED_SNIPPETS ]]; then
  echo "harness: FALHOU, snippets parseados=$PARSED_TOTAL esperado=$EXPECTED_SNIPPETS (faltam $((EXPECTED_SNIPPETS - PARSED_TOTAL)))." >&2
  exit 1
fi

if [[ $PARSE_FAIL -gt 0 ]]; then
  echo "harness: FALHOU, $PARSE_FAIL snippet(s) nao parseiam: ${FAILED_FILES[*]}" >&2
  exit 1
fi
echo "harness: OK"
exit 0
