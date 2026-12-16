#!/usr/bin/env bash
# One line for the first MPRIS player currently playing.
export LC_ALL=C.UTF-8
while read -r player status; do
    [[ $status == Playing ]] || continue
    line=$(playerctl -p "$player" metadata --format $'{{artist}}\t{{title}}' 2>/dev/null) || continue
    artist=${line%%$'\t'*}
    title=${line#*$'\t'}
    [[ -n $title ]] || continue
    line="${artist:+$artist — }$title"
    line=${line//$'\n'/ }
    line=${line//$'\r'/ }
    line=${line//$'\t'/ }
    if (( ${#line} > 54 )); then line="${line:0:53}…"; fi
    printf '♫   %s\n' "$line" | sed 's/\&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g'
    exit 0
done < <(playerctl -a status --format '{{playerInstance}} {{status}}' 2>/dev/null)
printf '\u200b\n'
