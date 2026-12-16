#!/usr/bin/env bash
set -eu
umask 077
state="${XDG_STATE_HOME:-$HOME/.local/state}/desktop-panel"
mkdir -p "$state"
fallback="$HOME/.config/waybar/scripts/launch.sh"
mode=${1:-start}
hyprctl monitors >/dev/null
if [[ $mode == waybar ]]; then
    echo waybar > "$state/selected"
    "$fallback"
    sleep 1
    pgrep -u "$UID" -x waybar >/dev/null || exit 1
    pkill -u "$UID" -x noctalia || true
    exit 0
fi
if [[ $mode != noctalia ]] && { grep -qsx waybar "$state/selected" || ! command -v noctalia >/dev/null; }; then
    if [[ $mode == start ]] && pgrep -u "$UID" -x waybar >/dev/null; then exit 0; fi
    exec "$fallback"
fi
if ! noctalia config validate; then
    pgrep -u "$UID" -x waybar >/dev/null || "$fallback"
    exit 1
fi
if pgrep -u "$UID" -x noctalia >/dev/null; then
    noctalia msg config-reload || true
else
    LOCPATH="$HOME/.config/waybar/locales${LOCPATH:+:$LOCPATH}" LC_TIME=ru_RU.UTF-8 nohup noctalia >"$state/noctalia.log" 2>&1 </dev/null &
    started=$!
fi
for i in {1..50}; do
    sleep .2
    if hyprctl layers | grep -q 'noctalia-bar' && noctalia msg status >/dev/null 2>&1; then
        echo noctalia > "$state/selected"
        pkill -u "$UID" -x waybar || true
        exit 0
    fi
    if [[ -n ${started:-} ]] && ! kill -0 "$started" 2>/dev/null; then break; fi
done
if [[ -n ${started:-} ]]; then kill "$started" 2>/dev/null || true; fi
pgrep -u "$UID" -x waybar >/dev/null || "$fallback"
echo "Не удалось подтвердить запуск панели. Журнал в $state/noctalia.log" >&2
exit 1
