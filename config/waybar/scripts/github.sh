#!/usr/bin/env bash
# Waybar: GitHub contributions today and the current daily streak (needs `gh auth login`).
# `github.sh open` opens your profile. Hidden when gh is missing or never fetched.
set -u

if [[ "${1:-}" == open ]]; then
    login="$(gh api user --jq .login 2>/dev/null)"
    xdg-open "https://github.com/${login}" >/dev/null 2>&1 &
    exit 0
fi

command -v gh >/dev/null || { echo '{"text": ""}'; exit 0; }

# Every monitor runs its own Waybar module: let one instance query the API
# and the others reuse its result. Keep the last good answer when offline.
cache="${XDG_RUNTIME_DIR:-/tmp}/waybar-github"
exec 9>"$cache.lock"
flock 9
if [[ ! -s "$cache" || $(( $(date +%s) - $(stat -c %Y "$cache") )) -ge 60 ]]; then
    days="$(gh api graphql -f query='query { viewer { contributionsCollection { contributionCalendar {
        weeks { contributionDays { date contributionCount } } } } } }' \
        --jq '.data.viewer.contributionsCollection.contributionCalendar.weeks[].contributionDays[]
              | "\(.date) \(.contributionCount)"' 2>/dev/null)"
    [[ -n "$days" ]] && printf '%s\n' "$days" > "$cache"
fi
days="$(cat "$cache" 2>/dev/null)"
exec 9>&-

[[ -n "$days" ]] || { echo '{"text": ""}'; exit 0; }

mapfile -t dates < <(cut -d' ' -f1 <<< "$days")
mapfile -t counts < <(cut -d' ' -f2 <<< "$days")
last=$(( ${#counts[@]} - 1 ))
today=${counts[$last]}

# A streak is still alive while today is empty: count from yesterday then.
streak=0
i=$last
(( today == 0 )) && i=$(( last - 1 ))
while (( i >= 0 && counts[i] > 0 )); do
    streak=$(( streak + 1 ))
    i=$(( i - 1 ))
done

# Last 7 days as a bar chart scaled to the busiest of them.
bars=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
max=1
for (( i = last - 6; i <= last; i++ )); do (( counts[i] > max )) && max=${counts[i]}; done
week=""
for (( i = last - 6; i <= last; i++ )); do
    c=${counts[i]}
    bar="·"
    (( c > 0 )) && bar=${bars[$(( (c * 7 + max - 1) / max ))]}
    week+="$(date -d "${dates[i]}" +%a)  ${bar}  ${c}"$'\n'
done

year=0
for c in "${counts[@]}"; do year=$(( year + c )); done

tooltip="Today: ${today} · streak: ${streak} d"$'\n\n'"${week}"$'\n'"${year} contributions in the last year"$'\n\n'"Click to open profile · right click to refresh"
class="idle"
(( today > 0 )) && class="active"
(( today > 0 && streak >= 7 )) && class="hot"

# JSON-escape backslashes, quotes and newlines.
tooltip="${tooltip//\\/\\\\}"
tooltip="${tooltip//\"/\\\"}"
tooltip="${tooltip//$'\n'/\\n}"
printf '{"text": "󰊤 %s 󰈸 %s", "tooltip": "%s", "class": "%s"}\n' "$today" "$streak" "$tooltip" "$class"
