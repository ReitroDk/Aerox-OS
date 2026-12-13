# MUST be sourced. Creates the output directory: in a clean git clone it
# may not exist, because git does not track empty directories.
mkdir -p ./arquiv/temp_conf/polybar

cat <<EOF > ./arquiv/temp_conf/polybar/config.ini 
;   To learn more about how to configure Polybar
;   go to https://github.com/polybar/polybar
;   The README contains a lot of information

[colors]
background = #aa021b21
background-alt = #CC021B21
foreground = #C5C8C6
primary = #84a4f8
secondary = #8ABEB7
alert = #A54242
disabled = #707880

[bar/example]
dpi = $DPI
width = 100%
height = 24pt
radius = 0

background = \${colors.background}
foreground = \${colors.foreground}
;line-size = 3pt   
border-size = 0pt
border-color = #00000000

padding-left = 0
padding-right = 1
module-margin = 1

separator = |
separator-foreground = \${colors.disabled}

font-0 = JetBrainsMono Nerd Font:size=13;2

cursor-click = pointer
cursor-scroll = ns-resize

enable-ipc = true
EOF

