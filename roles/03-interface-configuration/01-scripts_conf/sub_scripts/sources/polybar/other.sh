cat <<EOF >> ./arquiv/temp_conf/polybar/config.ini 

[module/bspwm]
type = internal/bspwm
label-empty =
pin-workspaces = true

; tray-position = right
; wm-restack = generic
; wm-restack = bspwm
; wm-restack = i3
; override-redirect = true

;[module/xworkspaces]
;type = internal/xworkspaces
;label-active = %name%
;label-active-background = \${colors.background-alt}
;label-active-underline= \${colors.primary}
;label-active-padding = 1
;label-occupied = %name%
;label-occupied-padding = 1
;label-urgent = %name%
;label-urgent-background = \${colors.alert}
;label-urgent-padding = 1
;label-empty = %name%
;label-empty-foreground = \${colors.disabled}
;label-empty-padding = 1

[module/xwindow]
type = internal/xwindow
label = %title:0:20:...%

[module/pulseaudio]
type = internal/pulseaudio
format-volume-prefix = "VOL "
format-volume-prefix-foreground = \${colors.primary}
format-volume = <label-volume>
label-volume = %percentage%%
label-muted = muted
label-muted-foreground = \${colors.disabled}

[module/memory]
type = internal/memory
interval = 2
format-prefix = "RAM "
format-prefix-foreground = \${colors.primary}
label = %percentage_used:2%%

[module/cpu]
type = internal/cpu
interval = 2
format-prefix = "CPU "
format-prefix-foreground = \${colors.primary}
label = %percentage:2%%

[module/date]
type = internal/date
interval = 1
date = %H:%M
date-alt = %Y-%m-%d %H:%M:%S
label = %date%
label-foreground = \${colors.primary}

[settings]
screenchange-reload = true
pseudo-transparency = true
EOF

