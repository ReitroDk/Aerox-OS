#!/bin/bash
# Geometry + Layout Helpers
# MUST be sourced

set -euo pipefail

################################
# 1) RESOLUTION/SCALE SETUP    #
################################

source $UTILS_DIR/detect/values/*-resolution_type/value

SW=${RESOLUTION%x*}
SH=${RESOLUTION#*x}

# DEFINIÇÃO DA BASE (Layout original desenhado em 1366x768)
BASE_W=1366
BASE_H=768

# Calcula o fator de escala com precisão de ponto flutuante via awk
# Isso substitui a leitura de arquivos externos para garantir que a matemática bata
SCALE_X=$(awk "BEGIN {print $SW / $BASE_W}")
SCALE_Y=$(awk "BEGIN {print $SH / $BASE_H}")

# Fator unico para o que precisa manter PROPORCAO. Em 16:9 SCALE_X e
# SCALE_Y sao praticamente iguais e isto nao muda nada; fora de 16:9 eles
# divergem e escalar cada eixo pelo seu proprio fator distorce o layout
# (16:10 -> +11% de altura, 4:3 -> +33%).
#
# E' a mesma estrategia que o dunst_calc.sh ja usava; so nao tinha sido
# replicada aqui.
SCALE_UI=$(awk -v ax="$SCALE_X" -v ay="$SCALE_Y" 'BEGIN{print (ax<ay)?ax:ay}')

################################
# 2) SCALE HELPERS             #
################################

scale_w () {
    # Arredonda para o inteiro mais próximo
    awk "BEGIN {printf \"%.0f\", $1 * $SCALE_X}"
}

scale_h () {
    # Arredonda para o inteiro mais próximo
    awk "BEGIN {printf \"%.0f\", $1 * $SCALE_Y}"
}

# Para TAMANHO de janela (largura/altura), nao para posicao.
# Usa o menor dos dois fatores para a janela nao deformar quando a tela
# nao e' 16:9. Posicao continua escalando por eixo, para as janelas
# seguirem distribuidas pela tela toda.
scale_ui () {
    awk "BEGIN {printf \"%.0f\", $1 * $SCALE_UI}"
}

################################
# 3) CLAMP & RECT HELPERS      #
################################

# Garante que um valor não exceda o máximo
clamp_val () {
    local v=$1 max=$2
    if [ "$v" -gt "$max" ]; then
        echo "$max"
    elif [ "$v" -lt 0 ]; then
        echo "0"
    else
        echo "$v"
    fi
}

clamp_rect () {
    local w_in=$1 h_in=$2 x_in=$3 y_in=$4

    # 1. Escalar os valores originais da base para a resolução atual
    #    tamanho -> SCALE_UI (preserva a proporcao da janela)
    #    posicao -> por eixo (mantem a distribuicao na tela)
    local w=$(scale_ui "$w_in")
    local h=$(scale_ui "$h_in")
    local x=$(scale_w  "$x_in")
    local y=$(scale_h  "$y_in")

    # 2. CORREÇÃO DE SEGURANÇA (Crucial para 960x540)
    # Primeiro, garanta que a largura/altura não sejam maiores que a tela inteira
    # Se forem, força a ser o tamanho da tela (menos uma margem de segurança opcional)
    if [ "$w" -gt "$SW" ]; then w=$SW; fi
    if [ "$h" -gt "$SH" ]; then h=$SH; fi

    # 3. CORREÇÃO DE POSIÇÃO
    # Se (Posição X + Largura) > Largura da Tela, empurra o X para trás
    local max_x=$((SW - w))
    local max_y=$((SH - h))

    x=$(clamp_val "$x" "$max_x")
    y=$(clamp_val "$y" "$max_y")

    # Retorna o formato geometry do X11
    echo "${w}x${h}+${x}+${y}"
}

################################
# 4) BASE LAYOUT (1366x768)    #
################################

# Configurações globais escaladas
BORDER=$(scale_w 2)
# Se a resolução for muito pequena, garante gap mínimo de 1 ou 2
GAP=$(scale_w 10)
if [ "$GAP" -lt 2 ]; then GAP=2; fi

SPLIT_RATIO=0.5

# --- DEFINIÇÃO DOS RETÂNGULOS (Baseados no layout 1366x768) ---
# A função clamp_rect agora aceita os valores originais e faz a escala internamente

# Desktop 10
STATUS_RECT=$(clamp_rect 746 350 602 40)
NFECH_RECT=$(clamp_rect  681 337 14  410)
MPV1_RECT=$(clamp_rect   604 124 729 587)
MPV2_RECT=$(clamp_rect   604 124 729 443)
TERM10_RECT=$(clamp_rect 532 337 32  46)

# Desktop 9
NVIM_RECT=$(clamp_rect   933 674 30  62)
RANGER_RECT=$(clamp_rect 365 312 983 75)
PIPES_RECT=$(clamp_rect  365 70  983 615)
MP3_RECT=$(clamp_rect    365 205 983 398)

