#!/bin/bash
# lint-chrome.sh - gate de design tokens do chrome do VibeUI.
#
# Proibe, nas telas de chrome (casca + stages):
#   - .padding(...) com numero magico (use DesignTokens.Spacing)
#   - cornerRadius com numero magico (use DesignTokens.Radius)
#   - .regularMaterial (use o tema do chrome derivado dos tokens)
#   - Color.accentColor / .accentColor (use o token de destaque da paleta)
#   - branco puro como fill/background do chrome (use a escada do tema)
#
# Escopo padrao: Sources/VibeUI/Views/*.swift (somente o nivel das telas).
# Os subdiretorios de Views sao conteudo de catalogo (presets/previews),
# nao chrome. Para varrer uma arvore maior, passe caminhos:
#   ./Scripts/lint-chrome.sh Sources/VibeUI/Views
#
# Sempre excluidos, em qualquer escopo:
#   - Views/Components/** (componentes e tokens vivem la)
#   - arquivos *DesignTokens*.swift e *ChromeTheme*.swift
#   - arquivos de mock de iPhone (*IPhone*Mockup*, *MockupFrame*)
#
# Trechos legitimos fora do chrome dentro de um arquivo de tela (ex.:
# renderer de preset embutido) podem ser isentados com marcadores:
#   // lint-chrome:off
#   ... codigo isento ...
#   // lint-chrome:on
# Linhas de comentario e strings multilinha ("""...""") sao ignoradas.
#
# Saida: uma linha por violacao (arquivo:linha: [categoria] trecho),
# resumo por categoria e total. Exit 1 se houver violacao, 0 se limpo,
# 2 em erro de uso. Roda local e na CI (macOS e Linux, so bash + perl).

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  sed -n '2,33p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

# Monta a lista de arquivos.
FILES=()
if [[ $# -gt 0 ]]; then
  for path in "$@"; do
    if [[ -f "$path" ]]; then
      FILES+=("$path")
    elif [[ -d "$path" ]]; then
      while IFS= read -r file; do
        FILES+=("$file")
      done < <(find "$path" -name '*.swift' -type f | sort)
    else
      echo "Erro: caminho nao encontrado: $path" >&2
      exit 2
    fi
  done
else
  while IFS= read -r file; do
    FILES+=("$file")
  done < <(find "$ROOT/Sources/VibeUI/Views" -maxdepth 1 -name '*.swift' -type f | sort)
fi

# Aplica as exclusoes permanentes.
SELECTED=()
for file in "${FILES[@]}"; do
  base="$(basename "$file")"
  case "$file" in
    */Views/Components/*) continue ;;
  esac
  case "$base" in
    *DesignTokens*.swift|*ChromeTheme*.swift) continue ;;
    *IPhone*Mockup*.swift|*iPhone*Mockup*.swift|*MockupFrame*.swift) continue ;;
  esac
  SELECTED+=("$file")
done

if [[ ${#SELECTED[@]} -eq 0 ]]; then
  echo "Erro: nenhum arquivo Swift no escopo do lint." >&2
  exit 2
fi

# Scanner: imprime violacoes e, na ultima linha, os totais por categoria.
REPORT_FILE="$(mktemp "${TMPDIR:-/tmp}/lint-chrome.XXXXXX")"
trap 'rm -f "$REPORT_FILE"' EXIT
perl - "$ROOT" "${SELECTED[@]}" > "$REPORT_FILE" <<'PERL'
use strict;
use warnings;

my $root = shift @ARGV;
my %count = (
    "padding-magico"      => 0,
    "cornerRadius-magico" => 0,
    "regularMaterial"     => 0,
    "accentColor"         => 0,
    "branco-puro"         => 0,
);

my @rules = (
    ["padding-magico",      qr/\.padding\s*\(\s*-?\d/],
    ["padding-magico",      qr/\.padding\s*\([^)]*,\s*-?\d/],
    ["padding-magico",      qr/EdgeInsets\s*\([^)]*:\s*-?\d/],
    ["cornerRadius-magico", qr/cornerRadius\s*:\s*-?\d/],
    ["cornerRadius-magico", qr/\.cornerRadius\s*\(\s*-?\d/],
    ["regularMaterial",     qr/\.regularMaterial\b/],
    ["accentColor",         qr/\.accentColor\b/],
    ["branco-puro",         qr/#FFFFFF\b/],
    ["branco-puro",         qr/\.(?:fill|background)\s*\(\s*(?:Color\.white|\.white)\s*[\),]/],
);

for my $file (@ARGV) {
    open(my $fh, "<", $file) or die "Nao foi possivel ler $file: $!";
    my $display = $file;
    $display =~ s/^\Q$root\E\///;
    my $in_multiline_string = 0;
    my $lint_off = 0;
    my $line_number = 0;
    while (my $line = <$fh>) {
        $line_number++;
        chomp $line;

        if ($line =~ /lint-chrome:off/) { $lint_off = 1; next; }
        if ($line =~ /lint-chrome:on/)  { $lint_off = 0; next; }
        next if $lint_off;

        my $triple_quotes = () = $line =~ /"""/g;
        if ($in_multiline_string) {
            $in_multiline_string = 0 if $triple_quotes % 2 == 1;
            next;
        }
        if ($triple_quotes % 2 == 1) {
            $in_multiline_string = 1;
            next;
        }

        next if $line =~ /^\s*\/\//;

        for my $rule (@rules) {
            my ($category, $pattern) = @$rule;
            my $matches = () = $line =~ /$pattern/g;
            next if $matches == 0;
            $count{$category} += $matches;
            my $excerpt = $line;
            $excerpt =~ s/^\s+//;
            $excerpt =~ s/\s+$//;
            $excerpt = substr($excerpt, 0, 140);
            print "$display:$line_number: [$category] $excerpt\n";
        }
    }
    close($fh);
}

my $total = 0;
$total += $_ for values %count;
print "TOTAL padding-magico=$count{'padding-magico'} cornerRadius-magico=$count{'cornerRadius-magico'} regularMaterial=$count{'regularMaterial'} accentColor=$count{'accentColor'} branco-puro=$count{'branco-puro'} total=$total\n";
PERL
REPORT="$(cat "$REPORT_FILE")"

VIOLATIONS="$(printf '%s\n' "$REPORT" | sed -n '1,$p' | grep -v '^TOTAL ' || true)"
TOTALS="$(printf '%s\n' "$REPORT" | grep '^TOTAL ' || true)"
TOTAL="$(printf '%s' "$TOTALS" | sed -n 's/.*total=\([0-9]*\)$/\1/p')"

echo "lint-chrome: ${#SELECTED[@]} arquivo(s) de chrome varrido(s)."
if [[ -n "$VIOLATIONS" ]]; then
  printf '%s\n' "$VIOLATIONS"
fi
echo "Resumo: ${TOTALS#TOTAL }"

if [[ -z "$TOTAL" ]]; then
  echo "Erro: scanner nao retornou total." >&2
  exit 2
fi

if [[ "$TOTAL" -gt 0 ]]; then
  echo "lint-chrome: FALHOU com $TOTAL violacao(oes). Use DesignTokens/tema do chrome em vez de numero magico, .regularMaterial ou accentColor." >&2
  exit 1
fi

echo "lint-chrome: OK, nenhuma violacao."
exit 0
