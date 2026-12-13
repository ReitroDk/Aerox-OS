#!/bin/bash

OUT_DIR="./arquiv/temp_conf/polybar/scripts"
mkdir -p "$OUT_DIR"

# brightness-down.sh
cat > "${OUT_DIR}/brightness-down.sh" <<'EOF'
#!/bin/bash
set -euo pipefail

STATE="/tmp/polybar_ddc_bri_target"
WORKER="/tmp/polybar_ddc_bri_worker.pid"

STEP=5
MIN=5
MAX=100
DISPLAY=1
INTERVAL=0.5

cur="$(cat "$STATE" 2>/dev/null || echo 50)"
new=$((cur - STEP))
[ "$new" -lt "$MIN" ] && new="$MIN"
[ "$new" -gt "$MAX" ] && new="$MAX"
printf "%s" "$new" > "$STATE"

if [ -f "$WORKER" ]; then
  pid="$(cat "$WORKER" 2>/dev/null || true)"
  if [ -n "${pid:-}" ] && kill -0 "$pid" 2>/dev/null; then
    exit 0
  fi
fi

(
  last_applied=""
  unchanged_rounds=0

  while :; do
    sleep "$INTERVAL"

    target="$(cat "$STATE" 2>/dev/null || echo 50)"
    [ "$target" -lt "$MIN" ] && target="$MIN"
    [ "$target" -gt "$MAX" ] && target="$MAX"

    if [ "$target" = "$last_applied" ]; then
      unchanged_rounds=$((unchanged_rounds + 1))
    else
      unchanged_rounds=0
      timeout 0.8s ddcutil --display "$DISPLAY" --noverify --sleep-multiplier=0.5 setvcp 10 "$target" >/dev/null 2>&1 || true
      last_applied="$target"
    fi

    if [ "$unchanged_rounds" -ge 3 ]; then
      break
    fi
  done

  rm -f "$WORKER"
) &

echo $! > "$WORKER"
disown
EOF

# brightness.sh (watcher / output)
cat > "${OUT_DIR}/brightness.sh" <<'EOF'
#!/bin/bash
set -euo pipefail
STATE="/tmp/polybar_ddc_bri_target"

last=""
while :; do
  cur="$(cat "$STATE" 2>/dev/null || echo 50)"
  if [ "$cur" != "$last" ]; then
    echo "$cur%"
    last="$cur"
  fi
  sleep 0.1
done
EOF

# brightness-up.sh
cat > "${OUT_DIR}/brightness-up.sh" <<'EOF'
#!/bin/bash
set -euo pipefail

STATE="/tmp/polybar_ddc_bri_target"
WORKER="/tmp/polybar_ddc_bri_worker.pid"

STEP=5
MIN=5
MAX=100
DISPLAY=1
INTERVAL=0.5

cur="$(cat "$STATE" 2>/dev/null || echo 50)"
new=$((cur + STEP))
[ "$new" -lt "$MIN" ] && new="$MIN"
[ "$new" -gt "$MAX" ] && new="$MAX"
printf "%s" "$new" > "$STATE"

if [ -f "$WORKER" ]; then
  pid="$(cat "$WORKER" 2>/dev/null || true)"
  if [ -n "${pid:-}" ] && kill -0 "$pid" 2>/dev/null; then
    exit 0
  fi
fi

(
  last_applied=""
  unchanged_rounds=0

  while :; do
    sleep "$INTERVAL"

    target="$(cat "$STATE" 2>/dev/null || echo 50)"
    [ "$target" -lt "$MIN" ] && target="$MIN"
    [ "$target" -gt "$MAX" ] && target="$MAX"

    if [ "$target" = "$last_applied" ]; then
      unchanged_rounds=$((unchanged_rounds + 1))
    else
      unchanged_rounds=0
      timeout 0.8s ddcutil --display "$DISPLAY" --noverify --sleep-multiplier=0.5 setvcp 10 "$target" >/dev/null 2>&1 || true
      last_applied="$target"
    fi

    if [ "$unchanged_rounds" -ge 3 ]; then
      break
    fi
  done

  rm -f "$WORKER"
) &

echo $! > "$WORKER"
disown
EOF

chmod +x \
  "${OUT_DIR}/brightness.sh" \
  "${OUT_DIR}/brightness-up.sh" \
  "${OUT_DIR}/brightness-down.sh"

# sinaliza para brightness.sh que o [module/brightness] pode ser declarado
BRIGHTNESS_SCRIPTS_OK=1
