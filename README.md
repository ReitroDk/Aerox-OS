# system preview 
<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/5988639c-234c-48cd-9735-69cd1029401c" />


# Aerox OS (Work in Progress)

Aerox OS is a custom Linux setup based on Debian 13. It is **not a
standalone distribution**: it is a post-install script you run on a fresh
minimal Debian system, which turns it into a configured bspwm desktop.

A bootable ISO may come later, once the project is stable. This is a
one-person project, so expect it to take a while.

---

## ⚠️ Disclaimer

I am not responsible for any damage, broken hardware, or data loss
caused by using this system or these scripts. **Use at your own risk.**

This script rewrites files under `/etc`, installs and configures
packages, replaces your APT sources, and copies a whole tree into `/`.
Read it before running it. Do not run it on a machine you care about
without a backup. actually it is made for a fresh machine 
(just after the debian 13 installation)

---

## Requirements

Aerox is written for one specific starting point. Anything else is
untested.

- **Debian 13 (trixie), freshly installed, amd64.**
- During the Debian installer's *Software selection* step, tick **only
  "standard system utilities"**. No desktop environment.
- A **single** non-root user.
- An internet connection (the script installs packages).

Leaving the root password **blank** during installation is recommended:
Debian then installs `sudo` and adds your user to the `sudo` group.
Setting a root password also works — the script runs as root either way.

The installer adds the i386 architecture (for Steam and parts of Wine),
so **amd64 only**.

## Usage

```sh
git clone https://github.com/ReitroDk/Aerox-OS.git
cd Aerox-OS
sudo ./main.sh
```

Then reboot. LightDM will start and the bspwm session is the default.

The run takes a while — it installs around 50 packages plus one
Flatpak. A log is written to `/var/log/system_installer.log`.

### Run it once

The script is **not idempotent**. Running it a second time will:

- overwrite configs under `~/.config` (your own versions are kept as
  `file.~1~` backups, but the stubs are restored)
- re-run the APT source rewrite and the package installs

Run it once, on a fresh system.

---

## What it installs

| Area | Choice |
|---|---|
| Window manager | bspwm + sxhkd |
| Bar | polybar |
| Launcher | rofi |
| Notifications | dunst |
| Compositor | picom |
| Terminals | kitty, alacritty |
| Login | LightDM + GTK greeter |
| Browser | LibreWolf (via extrepo) |
| Editor | Neovim |
| Files | ranger |
| Audio | PipeWire + WirePlumber |
| Other | Steam, Wine, mpv, Flameshot, fastfetch, cava |
| Flatpak | Discord |

## How it works

```
main.sh                     orchestrator; runs every step in order
├── roles/
│   ├── 01-Basic/           APT sources, package install, brightness, beep
│   ├── 02-system-pre-assets/
│   │   ├── arquiv/         tree copied verbatim into /
│   │   └── optional/       installed conditionally (battery daemon)
│   └── 03-interface-configuration/
│       ├── 01-scripts_conf/  *_gC.sh generators -> arquiv/temp_conf/
│       └── 02-user_conf/     stubs -> /etc/skel and ~/.config
└── utils/detect/values/    one detector per hardware fact
```

Two ideas hold the project together.

**Detection first.** `utils/detect/values/*/detect.sh` each write a
small shell file called `value` holding one fact about the machine:
resolution, physical screen size, PPI, DPI, battery, brightness method,
font size. Everything downstream reads those.

**Heavy config in `/usr`, pointers in `$HOME`.** The generators write
complete configs into `/usr/share/aerox/configs`, and each user only
gets a one-line stub in `~/.config` pointing there. That is what makes
updates easy — and it means you can edit the system config once and
every user picks it up.

### Scaling

The layout was designed at 1366x768 and everything scales from there.
Each axis scales by its own factor (`SCALE_X` = width/1366,
`SCALE_Y` = height/768), which is exactly right on 16:9 and drifts off
it — see Known issues.

Font size is deliberately **not** tied to physical density. The curve in
`07-XDPI_type` was fitted empirically (Lagrange interpolation over
roughly ten points that felt comfortable), so the resulting `Xft.dpi`
does not match the monitor's real PPI and is not supposed to. Likewise
the font size is rounded **down** on purpose — the content in
`sysstatus` and `fastfetch` is laid out in text columns and rows, and
erring small is what keeps it from overflowing its window.

---

## Known issues

- **Ultrawide (21:9) screens: the sysstatus panel is clipped.**

  On 16:9 everything lines up. Off 16:9 the floating windows stretch
  along one axis — about 11% too tall on 16:10, 33% on 4:3 — which is
  only cosmetic. On ultrawide it stops being cosmetic: `sysstatus`
  needs roughly 14 rows of text and only ~11.5 fit, so the bottom
  entries (uptime, local IP) are cut off.

  Why: the font size comes from the screen *width* (`08-font_type`
  picks `BASE_F` from it), while the window's height scales with the
  screen *height*. On a wide, short screen those two pull apart — the
  font grows and the window does not.

  If it bothers you, the one-line fix is in
  `sub_scripts/sources/bspwm/bsp_calc.sh`: compute a single factor and
  use it for window *size*, keeping per-axis scaling for *position*.

  ```sh
  SCALE_UI=$(awk -v ax="$SCALE_X" -v ay="$SCALE_Y" 'BEGIN{print (ax<ay)?ax:ay}')
  ```

  then in `clamp_rect`, scale `w` and `h` by `$SCALE_UI` instead of
  `$SCALE_X`/`$SCALE_Y`. On 16:9 the output is byte-for-byte identical
  (verified at 1366x768, 2560x1440 and 3840x2160), so it costs nothing
  there; it changes 1920x1200 from 1049x547 to 1049x492 and
  3440x1440 from 1879x656 to 1399x656. `dunst_calc.sh` already does
  exactly this.

  It is left out by default because I wanted to only use claude
  to find minor bugs and translate my comments to english.
- **No runtime reconfiguration.** Everything is computed once, at
  install time. Plugging in a different monitor or changing resolution
  afterwards leaves the wallpaper, DPI, fonts and window rectangles at
  their old values. *Planned:* re-running the script should detect the
  new hardware and reapply everything, including restarting the running
  services. Not implemented yet.
- **CPU temperature is Intel-only.** `sysstatus` reads `Package id 0`
  from `sensors`, which AMD reports as `Tctl`/`Tdie`. Also
  `sensors-detect` is never run, so lm-sensors may report nothing on a
  first boot.
- **`xmodmap` assumes an ABNT2 keyboard.** `autostartbs.sh` remaps
  keycode 105; on other layouts that will remap the wrong key. Comment
  the line out if you are not on a Brazilian layout.
- **Multi-monitor is only partly handled.** Detection now matches the
  EDID to the primary monitor's mode, but brightness via `ddcutil` is
  hardcoded to display 1, and the layout targets a single screen.

---

## Third-party components and licences

Aerox itself is GPL-3.0 (see [LICENSE](LICENSE)). It also ships or
installs the following, under their own terms.

### LibreWolf — MPL-2.0

LibreWolf is **not bundled**. It is installed from the official
repository, enabled with `extrepo`:

```sh
apt install extrepo
extrepo enable librewolf
```

LibreWolf is licensed under the **Mozilla Public License 2.0**. The
corresponding source is available from that repository:

```sh
apt source librewolf
```

Aerox ships LibreWolf unmodified and does not alter its branding.

### JetBrains Mono Nerd Font — SIL OFL 1.1

`roles/02-system-pre-assets/arquiv/usr/share/fonts/JetBrainsMono/`
contains eight faces from the Nerd Fonts build of JetBrains Mono.
Copyright 2020 The JetBrains Mono Project Authors, licensed under the
SIL Open Font License 1.1. The full licence ships alongside them in
`OFL.txt`, as the OFL requires.

- Upstream font: https://github.com/JetBrains/JetBrainsMono
- Nerd Fonts patching: https://github.com/ryanoasis/nerd-fonts

### i3lock-fancy — MIT

`roles/02-system-pre-assets/arquiv/usr/local/bin/i3lock-fancy` is a
modified copy of i3lock-fancy.

- Original work © 2016 Dolores Portalatin, https://github.com/meskarune/i3lock-fancy
- Modifications © 2025 aerox
- Licensed under the MIT License.

### Rofi theme — MIT

`roles/.../temp_conf/rofi/themes/01-rofi_theme` is derived from the rofi
themes collection, © 2015 Dave Davenport, MIT licensed. The full licence
text ships next to it as `themes/license`.

### Cursor theme

`ArcStarry-cursors` ships as an archive under
`roles/02-system-pre-assets/arquiv/usr/share/icons/`.

---

## Credits

Aerox is written and maintained by me:
[ReitroDk](https://github.com/ReitroDk). I made the bspwm
layout, the scaling maths, the generator architecture, the detection
pipeline.

This release was debugged with:
[ClaudeCode](https://claude.com/claude-code) (Anthropic) over a single session:
it found and fixed the bugs listed in the commit log, ran an end-to-end
install in a VM, translated the comments from Portuguese to English and
help me wrote this file (README).
The commits it touched carry a `Co-Authored-By` line.

Measured with `git blame` over the 4084 tracked lines of text:

| | lines | share |
|---|---|---|
| original code, as written in v1.0.1 | 2452 | 60% |
| bug fixes and new logic | 658 | 16% |
| comments translated to English | 630 | 15% |
| documentation (this file, `note`) | 344 | 8% |

Line counts flatter the debugging and undersell the design, so read the
table for what it is: nothing in the bottom three rows would exist
without the top one.

## Contributing

Issues and pull requests are welcome. A few things worth knowing:

- **Never edit generated files.** Anything under `arquiv/temp_conf/`
  that a `*_gC.sh` writes, and every `utils/detect/values/*/value`, is
  build output and is gitignored. Edit the generator instead.
- Scripts under `sub_scripts/sources/` are **sourced**, not executed.
  Never use `exit` in them: it terminates the calling generator. Use a
  conditional block or `return`.
- Keep comments in English.
- Run `bash -n` on anything you touch.
