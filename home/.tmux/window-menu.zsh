#!/bin/zsh

set -eu

pane=$1
client=$2
current=$(tmux display-message -p -t "$pane" '#{session_id}:#{window_index}')
session=${current%:*}
dimensions=$(tmux list-clients -F '#{client_name}|#{client_width}|#{client_height}')
while IFS='|' read -r client_name width height; do
  [[ $client_name == "$client" ]] && break
done <<< "$dimensions"
[[ $client_name == "$client" && $width == <-> && $height == <-> ]] || exit 0

# Reserve four columns each for the frame and tmux's shortcut labels.
label_width=$(( width * 32 / 100 - 8 ))
(( label_width > 0 )) || exit 0
label_format='#{?#{>:#{server_sessions},1},#{session_name}:,}#{window_index}  #{window_name}'
windows=$(tmux list-windows -a -F "#{session_id}:#{window_index}|#{p${label_width}:#{=${label_width}:$label_format}}")
typeset -a items=()
choice=0
row=0

while IFS='|' read -r target label; do
  [[ -n $target ]] || continue
  [[ $target == "$current" ]] && choice=$row
  (( row += 1 ))
  key=''
  if [[ ${target%:*} == "$session" && ${target##*:} == [1-9] ]]; then
    key=${target##*:}
  fi
  label=${label//\#/\#\#}
  items+=(" $label" "$key" "switch-client -t '$target'")
done <<< "$windows"

(( row > 0 )) || exit 0
# The menu needs room for all rows. The tree can scroll in a short terminal.
if (( row + 5 > height )); then
  exec tmux choose-tree -Nw -t "$pane"
fi

items+=('' ' New window' n "new-window -t '$session:' -c #{q:pane_current_path}")

# Match the selection colors in Ghostty's Paper theme.
exec tmux display-menu -c "$client" -t "$pane" -x C -y C -b rounded \
  -s 'fg=terminal,bg=terminal' -S 'fg=colour8,bg=terminal' \
  -H 'fg=#000000,bg=#d8d5c7' -C "$choice" "${items[@]}"
