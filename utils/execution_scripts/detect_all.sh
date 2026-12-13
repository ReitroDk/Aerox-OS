#!/usr/bin/env bash

# Percorre ../detect/values e executa o "detect.sh" de cada subpasta.
#
# A ordem importa e vem do prefixo numerico das pastas (o glob e'
# alfabetico): 01-resolution e 04-screen alimentam o 05-PPI, que alimenta
# o 07-XDPI, que alimenta o 08-font.

set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
VALUES_DIR="$BASE_DIR/../detect/values"

# Os detectores 05, 06, 07 e 08 fazem `source "$UTILS_DIR/..."`. Essa
# variavel so existia porque o main.sh a exportava, entao rodar este
# script sozinho (para testar) quebrava os quatro ultimos. Agora ele se
# vira sozinho. O comentario original aqui ja reconhecia o problema:
# "I know that i have the Utils_dir but I use Values_dir here".
export UTILS_DIR="${UTILS_DIR:-$(cd "$BASE_DIR/.." && pwd)}"

falhas=0

for dir in "$VALUES_DIR"/*; do
    [ -d "$dir" ] || continue

    DETECT_SCRIPT="$dir/detect.sh"
    nome="$(basename "$dir")"

    [ -f "$DETECT_SCRIPT" ] || continue

    # Antes, um detect.sh sem o bit de execucao era pulado em silencio e
    # o sistema seguia usando um "value" velho -- facil de perder horas
    # depurando. Agora corrigimos e avisamos.
    if [ ! -x "$DETECT_SCRIPT" ]; then
        echo "[detect] $nome: sem permissao de execucao, corrigindo" >&2
        chmod +x "$DETECT_SCRIPT"
    fi

    echo "[detect] $nome"
    if ! ( cd "$dir" && ./detect.sh ); then
        echo "[detect] $nome FALHOU" >&2
        falhas=$((falhas + 1))
    fi
done

if [ "$falhas" -gt 0 ]; then
    echo "[detect] $falhas detector(es) falharam." >&2
    exit 1
fi
