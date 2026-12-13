#!/bin/bash
set -e

source $UTILS_DIR/detect/values/*-XDPI_type/value

# o diretorio de saida pode nao existir num clone limpo do git
# (git nao versiona diretorio vazio)
mkdir -p "./arquiv/temp_conf/rofi"

cat <<EOF > ./arquiv/temp_conf/rofi/config.rasi
@theme "/usr/share/aerox/configs/rofi/themes/01-rofi_theme"

configuration {
    // Ícones e aparência
    show-icons: true;

    // Tamanho geral da interface (aumenta ícones, fonte, espaçamento)
    dpi: $DPI;

    // Comportamento padrão
    modi: "drun,run,window";
    sidebar-mode: false;  // esse true fica legal tb
    fullscreen: false;
    lines: 10;
    columns: 1;

    // Histórico e entradas
    sort: true;
    cycle: true;
    fuzzy: true;
    disable-history: false;

    font: "JetBrainsMono Nerd Font 16";
}
EOF

