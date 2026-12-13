#!/bin/bash
set -e

source $UTILS_DIR/detect/values/*-XDPI_type/value

# the output directory may not exist in a clean git clone
# (git does not track empty directories)
mkdir -p "./arquiv/temp_conf/rofi"

cat <<EOF > ./arquiv/temp_conf/rofi/config.rasi
@theme "/usr/share/aerox/configs/rofi/themes/01-rofi_theme"

configuration {
    // Icons and appearance
    show-icons: true;

    // Overall interface size (scales icons, font and spacing)
    dpi: $DPI;

    // Default behaviour
    modi: "drun,run,window";
    sidebar-mode: false;
    fullscreen: false;
    lines: 10;
    columns: 1;

    // History and entries
    sort: true;
    cycle: true;
    fuzzy: true;
    disable-history: false;

    font: "JetBrainsMono Nerd Font 16";
}
EOF

