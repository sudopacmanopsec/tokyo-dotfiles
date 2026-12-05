#!/bin/sh
echo '{"version":1}'
echo '['
echo '[]'

while true; do
    ram=$(free -m | awk '/^Mem:/ {printf "%.1fG", ($2-$7)/1024}')
    clock=$(date +'%I:%M %p')
    cat << JSON
,[
  {"full_text": " RAM ${ram} ", "color": "#7aa2f7", "background": "#1f2030", "border": "#2a2c42", "border_top": 1, "border_bottom": 2, "border_left": 1, "border_right": 1, "separator": true, "separator_block_width": 8},
  {"full_text": " ${clock} ", "color": "#9ece6a", "background": "#1f2030", "border": "#2a2c42", "border_top": 1, "border_bottom": 2, "border_left": 1, "border_right": 1, "separator": false, "separator_block_width": 6}
]
JSON
    sleep 3
done

