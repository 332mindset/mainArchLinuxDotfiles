#!/usr/bin/env bash
# Tooltip with the non-obvious Hyprland binds (keep in sync with ~/.config/hypr/hyprland.lua).
binds=(
    "Screenshots|"
    "Ctrl + End|area"
    "Ctrl + Shift + End|full screen"
    "Ctrl + Alt + End|area → editor"
    "Tools|"
    "Super + Q|Kitty"
    "Super + E|Thunar"
    "Super + D|applications"
    "Super + Shift + R|run command"
    "Super + Space|EN / RU"
    "Super + Shift + C|color picker"
    "Ctrl + Super + V|clipboard history"
    "Super + F|wallpaper picker"
    "Super + R|reload panel"
    "Super + N|notifications"
    "Super + M|media player"
    "System|"
    "Super + L|lock"
    "Super + Shift + D|lock"
    "Super + Shift + E|power menu and logout"
    "Windows and workspaces|"
    "Super + Shift + Left/Right|move window"
    "Super + Up/Down|previous / next workspace"
    "Super + Shift + Up/Down|move to workspace"
    "Super + Ctrl + Up/Down|focus window"
    "Super + Ctrl + Shift + ↑/↓|move window"
    "Super + S|scratchpad"
    "Super + Shift + S|window → scratchpad"
    "Super + wheel|this monitor's workspaces"
    "Super + P|pseudo-tile"
    "Super + J|toggle split"
    "Super + LMB / RMB|move / resize"
)
tooltip=""
for entry in "${binds[@]}"; do
    key="${entry%%|*}" desc="${entry#*|}"
    if [ -z "$desc" ]; then
        [ -n "$tooltip" ] && tooltip+="\n"
        tooltip+="<b>$key</b>\n"
    else
        pad=$(( 27 - ${#key} ))
        tooltip+="<tt>$key$(printf '%*s' "$pad" '')</tt> $desc\n"
    fi
done
printf '{"text": "󰌌", "tooltip": "%s"}\n' "${tooltip%\\n}"
