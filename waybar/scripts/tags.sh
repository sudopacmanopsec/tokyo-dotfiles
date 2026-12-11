#!/bin/sh
# Waybar tags module for mangowm: ONE module draws all tags so they never desync.
# Highlights ALL active tags (works with comboview!), urgent tags, and occupied tags.

exec 2>/dev/null
MON=${WAYBAR_OUTPUT_NAME:-${TAG_MONITOR:-DP-2}}
PARENT=$PPID
last=""

alive() { kill -0 "$PARENT" 2>/dev/null; }

render() {
  alive || exit 0
  out=$(mmsg get all-tags | jq -c --arg m "$MON" '
    ((.all_tags | (map(select(.monitor == $m)) | .[0]) // .[0]).tags) as $t
    | {
        text: ($t | map(
            if .is_urgent then
              "<span background=\"#2b1e28\" foreground=\"#f7768e\" underline=\"single\" underline_color=\"#f7768e\">  \(.index)  </span>"
            elif .is_active then
              "<span background=\"#25263a\" foreground=\"#ffffff\" underline=\"single\" underline_color=\"#7aa2f7\">  \(.index)  </span>"
            elif .client_count > 0 then
              "<span foreground=\"#7982a9\" underline=\"single\" underline_color=\"#565f89\">  \(.index)  </span>"
            else
              "<span foreground=\"#414868\">  \(.index)  </span>"
            end
          ) | join("<span foreground=\"#2a2c42\">│</span>")),
        tooltip: ($t | map("\(.index): \(.client_count) window(s)") | join("\n")),
        class: "tags"
      }')
  [ -z "$out" ] && return
  if [ "$out" != "$last" ]; then
    last=$out
    printf '%s\n' "$out" || exit 0
  fi
}

render
while :; do
  alive || exit 0
  mmsg watch all-tags | while IFS= read -r _; do render; done
  sleep 1
  render
done

