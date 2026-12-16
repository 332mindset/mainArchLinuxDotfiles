#!/usr/bin/env bash
"$HOME/.config/hypr/scripts/clipboard-start.sh" &
if command -v swaync >/dev/null && ! busctl --user --no-pager list | grep -q '^org.freedesktop.Notifications[[:space:]]\+[0-9]'; then
    pgrep -u "$UID" -x swaync >/dev/null || swaync &
fi
if ! qs ipc show >/dev/null 2>&1; then
    qs &
fi
if command -v awww >/dev/null; then
    ~/.config/hypr/scripts/wallpaper_picker.py --restore
fi
sleep 3
exec "$HOME/.config/hypr/scripts/panel.sh" start
