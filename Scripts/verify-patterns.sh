#!/bin/bash
# verify-patterns.sh - varredura de padroes de erro basico do VibeUI.
#
# Uso:
#   ./Scripts/verify-patterns.sh [--verbose] [--warnings-as-errors] [caminhos...]
#
# Sem caminhos, varre Sources/ e Tests/ inteiros. Com caminhos, varre so
# eles (arquivos .swift ou diretorios), mas as checagens cruzadas
# (EnvironmentObject, L10n, tipos duplicados) so fazem sentido na
# varredura completa; num escopo parcial elas sao puladas e avisadas.
#
# Saida: arquivo:linha: [GRAVE|AVISO|INFO categoria] trecho, resumo com
# contagem por categoria e total. Exit 1 se houver achado GRAVE (ou
# AVISO com --warnings-as-errors), 0 se limpo, 2 em erro de uso.
# Roda em Linux, macOS e CI: so bash + perl, sem toolchain Swift.
#
# Categorias GRAVES (falham o gate):
#   try-forcado, as-forcado, force-unwrap, indice-force (.first!/.last!)
#   fatal-sem-justificativa, precondition-sem-mensagem
#   nsview-sem-init-coder, nstextview-sem-init-designado
#   envobject-sem-injecao, animatable-aninhado-sem-nonisolated
#   dispatch-main-async-representable, renderer-default-clear
#   l10n-usada-nao-definida, l10n-idioma-faltando
#   tipo-duplicado-top-level, comentario, mark, emoji, aspas-curvas
# Categorias AVISO (listadas, nao falham; teto de 50 por categoria,
# --verbose remove o teto):
#   force-unwrap-constante (UUID/URL de literal), fatal-justificado,
#   precondition-com-mensagem, dispatch-main-async, try-opcional,
#   indice-literal, animatable-sem-nonisolated,
#   animator-captura-sem-capture-list, l10n-definida-nao-usada,
#   tipo-duplicado-export, fallback-critico, aspas-curvas-string
# INFO (so contagem no resumo): fallback-total (todos os ??),
#   indice-variavel, indice-com-guarda, envobject-usos, color-clear-total.
#
# Metodo e limites honestos:
#   - Scanner perl caractere a caractere separa codigo, strings
#     (incl. multiline e raw #""") e comentarios preservando linhas.
#     Padroes de codigo nao disparam dentro de string/comentario; o
#     conteudo das strings de export e varrido a parte para tipos.
#   - Force unwrap: ! pos-fixo apos identificador/)/], fora de != e de
#     declaracao de IUO (var x: Tipo!). Nao e typecheck: pode sobrar
#     falso positivo em macro/operador customizado; isente pela
#     allowlist abaixo, nunca editando a regra em silencio.
#   - NSView/NSTextView: subclasse direta que define init(frame:) sem
#     required init?(coder:) e grave; NSTextView sem
#     init(frame:textContainer:) e grave (foi o crash do FontDropTextView).
#     Subclasse sem nenhum init herda os designados e passa.
#   - EnvironmentObject: injecao conhecida = .environmentObject(x) onde
#     x e Tipo(...) ou variavel declarada como Tipo(...) ou
#     @StateObject/@ObservedObject var x: Tipo. Tipo declarado e nunca
#     injetado assim e grave. Todos os usos sao listados como INFO.
#   - Animator: phaseAnimator/keyframeAnimator cuja closure (janela de
#     30 linhas) referencia propriedade @State/@Environment/@Binding/
#     @StateObject/@ObservedObject/@EnvironmentObject do arquivo sem
#     capture list [..] no inicio da closure. Heuristica: aviso.
#   - Animatable: tipo conforme sem nonisolated na declaracao nem em
#     animatableData; aninhado (indentado) e grave, top-level e aviso.
#   - L10n: definidas = chaves da tabela em Localization.swift
#     ("chave": [ .ptBR/.en/.es ]); usadas = literais em
#     L10n.string/stageString/format/stageFormat e qualquer literal
#     igual a uma chave definida. Chave dinamica com interpolacao
#     (ex.: "animations.preset.\(id).title") vira padrao prefixo/sufixo
#     e marca as definidas correspondentes como usadas. Chave montada
#     por concatenacao/variavel fora desses padroes nao e enxergada.
#     Chave literal em Tests/ nao gera grave: teste pode sondar chave
#     inexistente de proposito (fallback da propria chave).
#   - Tipos duplicados: declaracoes em Views/** contra declaracoes
#     dentro das strings dos *Exports.swift/CodeExportGenerator.swift.
#     Export standalone redeclarar e esperado; o risco e deriva entre
#     as copias, por isso aviso com os dois locais, nao grave.
#   - Allowlist opcional: VERIFY_PATTERNS_ALLOWLIST=arquivo com linhas
#     caminho/relativo.swift|categoria|trecho-obrigatorio. Achado grave
#     que casa vira INFO allowlist e nao falha. Sem allowlist padrao:
#     excecao nova exige arquivo explicito e revisavel.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERBOSE=0
WARNINGS_AS_ERRORS=0
PATHS=()

for arg in "$@"; do
  case "$arg" in
    --help|-h)
      sed -n '2,68p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    --verbose) VERBOSE=1 ;;
    --warnings-as-errors) WARNINGS_AS_ERRORS=1 ;;
    --*) echo "Erro: opcao desconhecida: $arg" >&2; exit 2 ;;
    *) PATHS+=("$arg") ;;
  esac
done

FULL_SCOPE=1
FILES=()
if [[ ${#PATHS[@]} -gt 0 ]]; then
  FULL_SCOPE=0
  for path in "${PATHS[@]}"; do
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
  done < <(find "$ROOT/Sources" "$ROOT/Tests" -name '*.swift' -type f | sort)
fi

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "Erro: nenhum arquivo Swift no escopo." >&2
  exit 2
fi

REPORT_FILE="$(mktemp "${TMPDIR:-/tmp}/verify-patterns.XXXXXX")"
trap 'rm -f "$REPORT_FILE"' EXIT
VERIFY_PATTERNS_VERBOSE="$VERBOSE" VERIFY_PATTERNS_FULL_SCOPE="$FULL_SCOPE" \
  perl - "$ROOT" "${FILES[@]}" > "$REPORT_FILE" <<'PERL'
use strict;
use warnings;
use utf8;

my $root = shift @ARGV;
my $verbose = ($ENV{VERIFY_PATTERNS_VERBOSE} // "0") eq "1";
my $full_scope = ($ENV{VERIFY_PATTERNS_FULL_SCOPE} // "1") eq "1";
my $cap = $verbose ? 1000000 : 50;

my @allowlist;
if (my $allow_file = $ENV{VERIFY_PATTERNS_ALLOWLIST}) {
    open(my $afh, "<:encoding(UTF-8)", $allow_file)
        or die "Nao foi possivel ler allowlist $allow_file: $!";
    while (my $row = <$afh>) {
        chomp $row;
        next if $row =~ /^\s*(#|$)/;
        my ($path, $category, $needle) = split(/\|/, $row, 3);
        push @allowlist, [$path, $category, $needle // ""];
    }
    close($afh);
}

my @findings;
my %count;
my %info_count;

sub excerpt_of {
    my ($text) = @_;
    $text //= "";
    $text =~ s/^\s+//;
    $text =~ s/\s+$//;
    $text =~ s/\s+/ /g;
    return substr($text, 0, 140);
}

sub add_finding {
    my ($severity, $category, $file, $line, $excerpt) = @_;
    if ($severity eq "GRAVE") {
        for my $rule (@allowlist) {
            my ($path, $cat, $needle) = @$rule;
            if ($file eq $path && $category eq $cat && index($excerpt, $needle) >= 0) {
                $severity = "INFO";
                $category = "allowlist";
                last;
            }
        }
    }
    push @findings, [$severity, $category, $file, $line, excerpt_of($excerpt)];
    $count{"$severity|$category"}++;
}

sub add_info {
    my ($category, $amount) = @_;
    $info_count{$category} += ($amount // 1);
}

sub scan_file {
    my ($path) = @_;
    open(my $fh, "<:encoding(UTF-8)", $path) or die "Nao foi possivel ler $path: $!";
    local $/;
    my $raw = <$fh>;
    close($fh);
    $raw //= "";

    my @chars = split(//, $raw);
    my @code = @chars;
    my @strings;
    my @comments;
    my @hygiene;
    my $line = 1;
    my $i = 0;
    my $n = scalar @chars;

    my $blank = sub {
        my ($index) = @_;
        $code[$index] = " " if $chars[$index] ne "\n";
    };

    while ($i < $n) {
        my $ch = $chars[$i];
        my $next = $i + 1 < $n ? $chars[$i + 1] : "";

        if ($ch =~ /[\x{201C}\x{201D}\x{2018}\x{2019}]/) {
            push @hygiene, ["aspas-curvas", $line, $ch];
        }
        if ($ch =~ /\p{Extended_Pictographic}/ && $ch !~ /[0-9#*\x{A9}\x{AE}\x{2122}]/) {
            push @hygiene, ["emoji", $line, $ch];
        }

        if ($ch eq "/" && $next eq "/") {
            my $start = $i;
            my $start_line = $line;
            while ($i < $n && $chars[$i] ne "\n") { $blank->($i); $i++; }
            push @comments, [join("", @chars[$start .. $i - 1]), $start_line];
            next;
        }
        if ($ch eq "/" && $next eq "*") {
            my $start = $i;
            my $start_line = $line;
            my $depth = 0;
            while ($i < $n) {
                if ($chars[$i] eq "/" && $i + 1 < $n && $chars[$i + 1] eq "*") {
                    $depth++; $blank->($i); $blank->($i + 1); $i += 2; next;
                }
                if ($chars[$i] eq "*" && $i + 1 < $n && $chars[$i + 1] eq "/") {
                    $depth--; $blank->($i); $blank->($i + 1); $i += 2;
                    last if $depth == 0;
                    next;
                }
                $line++ if $chars[$i] eq "\n";
                $blank->($i); $i++;
            }
            push @comments, [join("", @chars[$start .. $i - 1]), $start_line];
            next;
        }

        my $hashes = 0;
        my $probe = $i;
        while ($probe < $n && $chars[$probe] eq "#") { $hashes++; $probe++; }
        my $is_string_start = 0;
        my $multiline = 0;
        if ($probe < $n && $chars[$probe] eq '"') {
            $is_string_start = 1;
            if ($probe + 2 < $n && $chars[$probe + 1] eq '"' && $chars[$probe + 2] eq '"') {
                $multiline = 1;
            }
        }
        if ($is_string_start && ($hashes > 0 || $ch eq '"')) {
            my $start_line = $line;
            my $content_start = $probe + ($multiline ? 3 : 1);
            my $j = $content_start;
            my $closed = 0;
            while ($j < $n) {
                my $c = $chars[$j];
                if ($hashes == 0 && $c eq "\\" && $j + 1 < $n) {
                    if ($chars[$j + 1] eq "\n") { $line++; }
                    $j += 2;
                    next;
                }
                if ($c eq "\n") {
                    $line++;
                    $j++;
                    if (!$multiline) { last; }
                    next;
                }
                if ($multiline && $c eq '"' && $j + 2 < $n
                    && $chars[$j + 1] eq '"' && $chars[$j + 2] eq '"') {
                    my $k = $j + 3;
                    my $closing_hashes = 0;
                    while ($k < $n && $chars[$k] eq "#") { $closing_hashes++; $k++; }
                    if ($closing_hashes >= $hashes) {
                        my $content = join("", @chars[$content_start .. $j - 1]);
                        push @strings, [$content, $start_line, 1];
                        for my $x ($i .. $j + 2 + $hashes) { $blank->($x) if $x < $n; }
                        $i = $j + 3 + $hashes;
                        $closed = 1;
                        last;
                    }
                    $j++;
                    next;
                }
                if (!$multiline && $c eq '"') {
                    my $k = $j + 1;
                    my $closing_hashes = 0;
                    while ($k < $n && $chars[$k] eq "#") { $closing_hashes++; $k++; }
                    if ($closing_hashes >= $hashes) {
                        my $content = $j > $content_start
                            ? join("", @chars[$content_start .. $j - 1]) : "";
                        push @strings, [$content, $start_line, 0];
                        for my $x ($i .. $j + $hashes) { $blank->($x) if $x < $n; }
                        $i = $j + 1 + $hashes;
                        $closed = 1;
                        last;
                    }
                    $j++;
                    next;
                }
                $j++;
            }
            if (!$closed) {
                my $content = $content_start < $n
                    ? join("", @chars[$content_start .. $n - 1]) : "";
                push @strings, [$content, $start_line, $multiline];
                for my $x ($i .. $n - 1) { $blank->($x); }
                $i = $n;
            }
            next;
        }

        $line++ if $ch eq "\n";
        $i++;
    }

    my $code_text = join("", @code);
    return {
        raw => $raw,
        code => $code_text,
        raw_lines => [split(/\n/, $raw, -1)],
        code_lines => [split(/\n/, $code_text, -1)],
        strings => \@strings,
        comments => \@comments,
        hygiene => \@hygiene,
    };
}

my %envobject_uses;
my %injected_types;
my %var_types;
my %view_types;
my %export_types;
my %top_level_types;
my %defined_keys;
my %used_keys;
my %explicit_used_keys;
my @dynamic_key_patterns;

for my $path (@ARGV) {
    my $display = $path;
    $display =~ s/^\Q$root\E\///;
    my $scan = scan_file($path);
    my @raw_lines = @{$scan->{raw_lines}};
    my @code_lines = @{$scan->{code_lines}};
    my $code_text = $scan->{code};
    my $is_representable = $code_text =~ /Representable/ ? 1 : 0;
    my $is_export_file = $display =~ /(?:Exports|CodeExportGenerator)\.swift$/ ? 1 : 0;
    my $is_view_file = $display =~ m{/Views/} ? 1 : 0;
    my $is_localization = $display =~ m{/Localization\.swift$} ? 1 : 0;

    for my $comment (@{$scan->{comments}}) {
        my ($text, $line) = @$comment;
        if ($text =~ /\bMARK\b/) {
            add_finding("GRAVE", "mark", $display, $line, $text);
        } else {
            add_finding("GRAVE", "comentario", $display, $line, $text);
        }
    }
    for my $item (@{$scan->{hygiene}}) {
        my ($category, $line, $ch) = @$item;
        my $raw_line = $raw_lines[$line - 1] // "";
        my $code_line = $code_lines[$line - 1] // "";
        if ($category eq "emoji") {
            add_finding("GRAVE", "emoji", $display, $line, $raw_line);
        } elsif (index($code_line, $ch) >= 0) {
            add_finding("GRAVE", "aspas-curvas", $display, $line, $raw_line);
        } else {
            add_finding("AVISO", "aspas-curvas-string", $display, $line, $raw_line);
        }
    }

    my @property_names;
    while ($code_text =~ /\@(?:State|Environment|Binding|StateObject|ObservedObject|EnvironmentObject|FocusState|Namespace)\b[^\n=]*?\bvar\s+(\w+)/g) {
        push @property_names, $1;
    }

    for my $index (0 .. $#code_lines) {
        my $line_number = $index + 1;
        my $code = $code_lines[$index];
        my $raw_line = $raw_lines[$index] // "";

        while ($code =~ /\btry!/g) {
            add_finding("GRAVE", "try-forcado", $display, $line_number, $raw_line);
        }
        while ($code =~ /\bas!/g) {
            add_finding("GRAVE", "as-forcado", $display, $line_number, $raw_line);
        }
        while ($code =~ /\btry\?/g) {
            add_finding("AVISO", "try-opcional", $display, $line_number, $raw_line);
        }

        my $search = $code;
        while ($search =~ /([A-Za-z0-9_\)\]])(!)(?![=])/g) {
            my $bang_pos = $-[2];
            my $before = substr($code, 0, $bang_pos);
            next if $before =~ /\b(?:try|as)\s*$/;
            next if $before =~ /(?:var|let)\s+\w+\s*:\s*[\w\.\<\>\[\],\s]*$/;
            next if $before =~ /->\s*[\w\.\<\>\[\],\s]*$/;
            next if $before =~ /\(\s*\w+\s*:\s*[\w\.\<\>\[\],\s]*$/;
            if ($before =~ /\.(?:first|last)$/) {
                add_finding("GRAVE", "indice-force", $display, $line_number, $raw_line);
            } elsif ($raw_line =~ /(?:UUID\(uuidString:|URL\(string:)\s*"[^"]*"\)!/) {
                add_finding("AVISO", "force-unwrap-constante", $display, $line_number, $raw_line);
            } else {
                add_finding("GRAVE", "force-unwrap", $display, $line_number, $raw_line);
            }
        }

        if ($code =~ /\b(?:fatalError|preconditionFailure)\s*\(/) {
            if ($raw_line =~ /\(\s*"/) {
                add_finding("AVISO", "fatal-justificado", $display, $line_number, $raw_line);
            } else {
                add_finding("GRAVE", "fatal-sem-justificativa", $display, $line_number, $raw_line);
            }
        }
        if ($code =~ /\b(?:precondition|assert)\s*\(/) {
            my $window = join("\n", @raw_lines[$index .. ($index + 3 <= $#raw_lines ? $index + 3 : $#raw_lines)]);
            if ($window =~ /,\s*"/) {
                add_finding("AVISO", "precondition-com-mensagem", $display, $line_number, $raw_line);
            } else {
                add_finding("GRAVE", "precondition-sem-mensagem", $display, $line_number, $raw_line);
            }
        }

        if ($code =~ /DispatchQueue\.main\.async/) {
            if ($is_representable) {
                add_finding("GRAVE", "dispatch-main-async-representable", $display, $line_number, $raw_line);
            } else {
                add_finding("AVISO", "dispatch-main-async", $display, $line_number, $raw_line);
            }
        }

        if ($code =~ /default\s*:.*Color\.clear/
            || ($code =~ /default\s*:\s*$/ && ($code_lines[$index + 1] // "") =~ /Color\.clear/)) {
            add_finding("GRAVE", "renderer-default-clear", $display, $line_number, $raw_line);
        }
        my $clear_count = () = $code =~ /Color\.clear/g;
        add_info("color-clear-total", $clear_count) if $clear_count;

        my $fallback_count = () = $code =~ /\?\?/g;
        add_info("fallback-total", $fallback_count) if $fallback_count;
        while ($code =~ /\?\?\s*(?:Color\.clear|\.clear|0\b|\[\]|false|fallback\w*)/g) {
            add_finding("AVISO", "fallback-critico", $display, $line_number, $raw_line);
        }
        if ($raw_line =~ /\?\?\s*""/ && $code =~ /\?\?/) {
            add_finding("AVISO", "fallback-critico", $display, $line_number, $raw_line);
        }

        while ($code =~ /[\w\)\]]\s*\[\s*\d+\s*\]/g) {
            if ($code =~ /indices\.contains|\.count\s*[><]/) {
                add_info("indice-com-guarda");
            } else {
                add_finding("AVISO", "indice-literal", $display, $line_number, $raw_line);
            }
        }
        my $variable_index = () = $code =~ /[\w\)\]]\s*\[\s*[A-Za-z_]\w*\s*\]/g;
        add_info("indice-variavel", $variable_index) if $variable_index;

        if ($code =~ /\@EnvironmentObject\b[^\n=]*?\bvar\s+(\w+)\s*:\s*([\w\.]+)/) {
            my ($name, $type) = ($1, $2);
            $type =~ s/.*\.//;
            push @{$envobject_uses{$type}}, [$display, $line_number, $name, $raw_line];
            add_info("envobject-usos");
        }
        if ($code =~ /\@(?:StateObject|ObservedObject)\b[^\n]*?\bvar\s+(\w+)\s*:\s*([\w\.]+)/) {
            my $type = $2;
            $type =~ s/.*\.//;
            $var_types{$1} = $type;
        }
        if ($code =~ /\b(?:let|var)\s+(\w+)\s*=\s*([A-Z]\w*)\s*\(/) {
            $var_types{$1} //= $2;
        }
        while ($code =~ /\.environmentObject\(\s*([A-Za-z_][\w\.]*)/g) {
            my $expr = $1;
            if ($expr =~ /^([A-Z]\w*)$/) {
                $injected_types{$1} = 1;
            } elsif (my $type = $var_types{$expr}) {
                $injected_types{$type} = 1;
            } else {
                add_info("envobject-injecao-desconhecida");
            }
        }

        if ($code =~ /^(\s*)(?:\@\w+\s+)*(?:public\s+|private\s+|fileprivate\s+|internal\s+|final\s+|open\s+)*(struct|class|enum|actor|protocol)\s+(\w+)(?:\s*<[^>]*>)?\s*(?::\s*([^{]+))?/) {
            my ($indent, $kind, $name, $bases) = ($1, $2, $3, $4 // "");
            if (length($indent) == 0) {
                push @{$top_level_types{$name}}, [$display, $line_number];
            }
            if ($is_view_file) {
                $view_types{$name} //= [$display, $line_number];
            }
            if ($bases =~ /\bAnimatable\b/) {
                my $window_end = $index + 60 <= $#code_lines ? $index + 60 : $#code_lines;
                my $window = join("\n", @code_lines[$index .. $window_end]);
                my $has_nonisolated = $code =~ /\bnonisolated\b/
                    || $window =~ /nonisolated[^\n]*animatableData/
                    || $window =~ /animatableData[^\n]*nonisolated/;
                if (!$has_nonisolated) {
                    if (length($indent) > 0) {
                        add_finding("GRAVE", "animatable-aninhado-sem-nonisolated", $display, $line_number, $raw_line);
                    } else {
                        add_finding("AVISO", "animatable-sem-nonisolated", $display, $line_number, $raw_line);
                    }
                }
            }
            if ($kind eq "class" && $bases =~ /\b(NSView|NSTextView|NSControl|NSScrollView|NSImageView|NSTableView|NSOutlineView|NSCollectionView|NSSplitView|NSStackView|NSVisualEffectView)\b/) {
                my $base = $1;
                my $depth = 0;
                my $started = 0;
                my @body;
                for my $j ($index .. $#code_lines) {
                    push @body, $code_lines[$j];
                    my $opens = () = $code_lines[$j] =~ /\{/g;
                    my $closes = () = $code_lines[$j] =~ /\}/g;
                    $depth += $opens - $closes;
                    $started = 1 if $opens > 0;
                    last if $started && $depth <= 0;
                }
                my $body_text = join("\n", @body);
                my $defines_frame_init = $body_text =~ /\binit\s*\(\s*frame\s*:/ ? 1 : 0;
                my $has_coder_init = $body_text =~ /\binit\?\s*\(\s*coder\s*:/ ? 1 : 0;
                my $has_text_container_init = $body_text =~ /\binit\s*\(\s*frame\s*:[^)]*textContainer\s*:/s ? 1 : 0;
                if ($defines_frame_init && !$has_coder_init) {
                    add_finding("GRAVE", "nsview-sem-init-coder", $display, $line_number,
                        "$name: $base sem required init?(coder:) - $raw_line");
                }
                if ($base eq "NSTextView" && $defines_frame_init && !$has_text_container_init) {
                    add_finding("GRAVE", "nstextview-sem-init-designado", $display, $line_number,
                        "$name: NSTextView sem init(frame:textContainer:) - $raw_line");
                }
            }
        }
        if ($code =~ /^\s*extension\s+(\w+)\s*:\s*([^{]*\bAnimatable\b)/) {
            my $window_end = $index + 60 <= $#code_lines ? $index + 60 : $#code_lines;
            my $window = join("\n", @code_lines[$index .. $window_end]);
            if ($window !~ /nonisolated/) {
                add_finding("AVISO", "animatable-sem-nonisolated", $display, $line_number, $raw_line);
            }
        }

        if ($code =~ /\.(phaseAnimator|keyframeAnimator)\b/) {
            my $animator = $1;
            my $window_end = $index + 30 <= $#code_lines ? $index + 30 : $#code_lines;
            my $window = join("\n", @code_lines[$index .. $window_end]);
            my $has_capture_list = $window =~ /\{\s*\[/ ? 1 : 0;
            if (!$has_capture_list) {
                for my $property (@property_names) {
                    if ($window =~ /\b\Q$property\E\b/) {
                        add_finding("AVISO", "animator-captura-sem-capture-list", $display, $line_number,
                            "$animator captura $property sem capture list - $raw_line");
                        last;
                    }
                }
            }
        }
    }

    if ($is_export_file) {
        for my $string (@{$scan->{strings}}) {
            my ($content, $start_line, $multiline) = @$string;
            next unless $multiline;
            my @content_lines = split(/\n/, $content, -1);
            for my $offset (0 .. $#content_lines) {
                if ($content_lines[$offset] =~ /^\s*(?:public\s+|private\s+|final\s+)*(?:struct|class|enum|actor|protocol)\s+(\w+)/) {
                    $export_types{$1} //= [$display, $start_line + $offset];
                }
            }
        }
    }

    if ($is_localization) {
        for my $index (0 .. $#raw_lines) {
            if ($raw_lines[$index] =~ /^\s*"([^"]+)"\s*:\s*\[/) {
                my $key = $1;
                $defined_keys{$key} = [$display, $index + 1];
                my %languages;
                for my $j ($index + 1 .. ($index + 8 <= $#raw_lines ? $index + 8 : $#raw_lines)) {
                    last if $raw_lines[$j] =~ /^\s*\],?\s*$/;
                    if ($raw_lines[$j] =~ /\.(ptBR|en|es)\s*:/) {
                        $languages{$1} = 1;
                    }
                }
                my @missing = grep { !$languages{$_} } qw(ptBR en es);
                if (@missing) {
                    add_finding("GRAVE", "l10n-idioma-faltando", $display, $index + 1,
                        "$key sem " . join(",", @missing));
                }
            }
        }
    }

    for my $string (@{$scan->{strings}}) {
        my ($content, $start_line, $multiline) = @$string;
        next if $multiline;
        if ($content =~ /\./ && $content !~ /\s/ && length($content) < 90
            && ($content =~ /\\\(/ || $content =~ /%0?\d*[df@]/)) {
            push @dynamic_key_patterns, $content;
        }
    }
    if (!$is_localization) {
        for my $index (0 .. $#raw_lines) {
            my $raw_line = $raw_lines[$index];
            while ($raw_line =~ /L10n\.(?:string|stageString|format|stageFormat)\(\s*"([^"]+)"/g) {
                my $key = $1;
                if ($key =~ /\\\(/) {
                    push @dynamic_key_patterns, $key;
                } else {
                    $used_keys{$key} //= [$display, $index + 1];
                    if ($display !~ m{^Tests/}) {
                        $explicit_used_keys{$key} //= [$display, $index + 1];
                    }
                }
            }
        }
    }
    for my $string (@{$scan->{strings}}) {
        my ($content, $start_line, $multiline) = @$string;
        next if $multiline || $is_localization;
        if ($content =~ /^[a-z][\w]*(?:\.[\w-]+)+$/) {
            $used_keys{$content} //= [$display, $start_line];
        }
    }
}

if ($full_scope) {
    for my $type (sort keys %envobject_uses) {
        for my $use (@{$envobject_uses{$type}}) {
            my ($file, $line, $name, $raw_line) = @$use;
            if ($injected_types{$type}) {
                add_finding("INFO", "envobject-uso", $file, $line, "$type injetado conhecido - $raw_line");
            } else {
                add_finding("GRAVE", "envobject-sem-injecao", $file, $line, "$type sem .environmentObject conhecido - $raw_line");
            }
        }
    }

    for my $name (sort keys %top_level_types) {
        my @locations = @{$top_level_types{$name}};
        next if @locations < 2;
        for my $location (@locations) {
            add_finding("GRAVE", "tipo-duplicado-top-level", $location->[0], $location->[1],
                "$name declarado " . scalar(@locations) . " vezes no top-level");
        }
    }

    for my $name (sort keys %view_types) {
        next unless $export_types{$name};
        my $view = $view_types{$name};
        my $export = $export_types{$name};
        add_finding("AVISO", "tipo-duplicado-export", $view->[0], $view->[1],
            "$name tambem em export $export->[0]:$export->[1]");
    }

    my @dynamic_regexes;
    for my $pattern (@dynamic_key_patterns) {
        my $marked = $pattern;
        $marked =~ s/\\\(.*?\)/\x00/g;
        $marked =~ s/%0?\d*[df@]/\x00/g;
        my $regex = join(".+", map { quotemeta($_) } split(/\x00/, $marked, -1));
        push @dynamic_regexes, qr/^$regex$/;
    }
    for my $key (sort keys %explicit_used_keys) {
        next if $defined_keys{$key};
        my $location = $explicit_used_keys{$key};
        add_finding("GRAVE", "l10n-usada-nao-definida", $location->[0], $location->[1], $key);
    }
    for my $key (sort keys %defined_keys) {
        next if $used_keys{$key};
        next if grep { $key =~ $_ } @dynamic_regexes;
        my $location = $defined_keys{$key};
        add_finding("AVISO", "l10n-definida-nao-usada", $location->[0], $location->[1], $key);
    }
    add_info("l10n-definidas", scalar keys %defined_keys);
    add_info("l10n-usadas-literais", scalar keys %used_keys);
    add_info("l10n-padroes-dinamicos", scalar @dynamic_key_patterns);
    add_info("tipos-views", scalar keys %view_types);
    add_info("tipos-exports", scalar keys %export_types);
}

my %printed;
for my $finding (sort { $a->[2] cmp $b->[2] || $a->[3] <=> $b->[3] || $a->[1] cmp $b->[1] } @findings) {
    my ($severity, $category, $file, $line, $excerpt) = @$finding;
    if ($severity ne "GRAVE") {
        $printed{"$severity|$category"}++;
        next if $printed{"$severity|$category"} > $cap;
    }
    print "$file:$line: [$severity $category] $excerpt\n";
}
for my $key (sort keys %printed) {
    my $total = $count{$key} // 0;
    if ($total > $cap) {
        my ($severity, $category) = split(/\|/, $key, 2);
        print "... e mais " . ($total - $cap) . " achado(s) [$severity $category] (use --verbose)\n";
    }
}

my $grave_total = 0;
my $aviso_total = 0;
for my $key (sort keys %count) {
    my ($severity, $category) = split(/\|/, $key, 2);
    $grave_total += $count{$key} if $severity eq "GRAVE";
    $aviso_total += $count{$key} if $severity eq "AVISO";
    print "RESUMO $severity $category=$count{$key}\n";
}
for my $category (sort keys %info_count) {
    print "RESUMO INFO $category=$info_count{$category}\n";
}
print "TOTAL grave=$grave_total aviso=$aviso_total arquivos=" . scalar(@ARGV) . "\n";
PERL
REPORT="$(cat "$REPORT_FILE")"

printf '%s\n' "$REPORT"
TOTAL_LINE="$(printf '%s\n' "$REPORT" | grep '^TOTAL ' || true)"
GRAVE="$(printf '%s' "$TOTAL_LINE" | sed -n 's/.*grave=\([0-9]*\).*/\1/p')"
AVISO="$(printf '%s' "$TOTAL_LINE" | sed -n 's/.*aviso=\([0-9]*\).*/\1/p')"

if [[ -z "$GRAVE" || -z "$AVISO" ]]; then
  echo "Erro: scanner nao retornou total." >&2
  exit 2
fi

if [[ "$FULL_SCOPE" -eq 0 ]]; then
  echo "verify-patterns: escopo parcial, checagens cruzadas (EnvironmentObject, L10n, tipos duplicados) puladas."
fi

if [[ "$GRAVE" -gt 0 ]]; then
  echo "verify-patterns: FALHOU com $GRAVE achado(s) grave(s) e $AVISO aviso(s)." >&2
  exit 1
fi
if [[ "$WARNINGS_AS_ERRORS" -eq 1 && "$AVISO" -gt 0 ]]; then
  echo "verify-patterns: FALHOU com $AVISO aviso(s) (--warnings-as-errors)." >&2
  exit 1
fi
echo "verify-patterns: OK, nenhum achado grave ($AVISO aviso(s))."
exit 0
