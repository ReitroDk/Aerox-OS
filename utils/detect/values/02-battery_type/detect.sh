#!/usr/bin/env bash

# Detecta bateria(s) e adaptador AC, gravando em ./value:
#     BATTERY_TYPE, BATTERY_COUNT, BATTERY_NAMES, ADAPTER_NAME
#
# BATTERY_NAMES guarda a PRIMEIRA bateria (e' o que o polybar e o
# sysstatus consomem); BATTERY_COUNT agora reflete quantas existem de
# verdade, em vez de ser fixado em 1 -- o `note` do projeto ja pedia
# isso ("adicionar caso de 2 baterias").

set -uo pipefail

OUT="./value"
PS="/sys/class/power_supply"

BATTERY_TYPE="none"
BATTERY_COUNT="0"
BATTERY_NAMES=""
ADAPTER_NAME=""

################################
# 1. Baterias
################################
# Percorre o diretorio em vez de parsear a saida do ls, e confirma pelo
# campo "type" em vez de confiar so no prefixo do nome.
baterias=()
for dir in "$PS"/*; do
    [ -d "$dir" ] || continue
    [ -r "$dir/type" ] || continue
    [ "$(cat "$dir/type" 2>/dev/null)" = "Battery" ] || continue
    baterias+=("$(basename "$dir")")
done

if [ "${#baterias[@]}" -gt 0 ]; then
    BATTERY_COUNT="${#baterias[@]}"
    BATTERY_NAMES="${baterias[0]}"
    if [ "${#baterias[@]}" -eq 1 ]; then
        BATTERY_TYPE="single"
    else
        BATTERY_TYPE="multiple"
        echo "  aviso: ${#baterias[@]} baterias encontradas (${baterias[*]});" >&2
        echo "         polybar e sysstatus vao mostrar apenas ${baterias[0]}." >&2
    fi
fi

################################
# 2. Adaptador AC
################################
# Tambem pelo campo "type". O regex anterior era '^(AC|ADP|Mains)', que
# perde nomes como ACAD (comum em Lenovo/HP) e dependia de parsear ls.
for dir in "$PS"/*; do
    [ -d "$dir" ] || continue
    [ -r "$dir/type" ] || continue
    [ "$(cat "$dir/type" 2>/dev/null)" = "Mains" ] || continue
    ADAPTER_NAME="$(basename "$dir")"
    break
done

################################
# 3. Gravar
################################
cat > "$OUT" <<EOF
BATTERY_TYPE="$BATTERY_TYPE"
BATTERY_COUNT="$BATTERY_COUNT"
BATTERY_NAMES="$BATTERY_NAMES"
ADAPTER_NAME="$ADAPTER_NAME"
EOF

echo "  bateria: $BATTERY_TYPE (${BATTERY_COUNT})  adaptador: ${ADAPTER_NAME:-nenhum}"
