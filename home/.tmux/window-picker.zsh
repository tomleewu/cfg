#!/bin/zsh

set -eu

readonly script=${0:A}

rename_window() {
  local pane=$1 client=$2 window_id window_name

  window_id=$(tmux display-message -p -t "$pane" '#{window_id}' 2>/dev/null) || return 0
  [[ $window_id == @<-> ]] || return 0
  window_name=$(tmux display-message -p -t "$pane" '#{window_name}')
  # A command block substitutes the name as an argument without reparsing it.
  printf '%s\n' \
    "command-prompt -b -t ${(qq)client} -l -I ${(qq)window_name} -p 'window name:' { rename-window -t $window_id -- \"%%\" }" |
    tmux source-file -
}

new_window() {
  local pane=$1
  local session current_path

  session=$(tmux display-message -p -t "$pane" '#{session_name}')
  current_path=$(tmux display-message -p -t "$pane" '#{pane_current_path}')
  tmux new-window -t "$session:" -c "$current_path"
}

select_window() {
  local pane=$1
  local window_index=$2
  local session windows index window_id

  # Empty, invalid, or stale selections should leave the current window alone.
  [[ $window_index == <-> ]] || return 0
  session=$(tmux display-message -p -t "$pane" '#{session_id}' 2>/dev/null) || return 0
  [[ -n $session ]] || return 0
  windows=$(tmux list-windows -t "$session" -F '#{window_index}|#{window_id}' 2>/dev/null) || return 0
  while IFS='|' read -r index window_id; do
    if [[ $index == "$window_index" ]]; then
      # Use the ID so tmux cannot interpret a missing index as a name prefix.
      tmux select-window -t "$window_id" 2>/dev/null || return 0
      return 0
    fi
  done <<< "$windows"
  return 0
}

pick_window() {
  local pane=$1
  local columns=$2
  local lines=$3
  local session result key selected window_index index name active display centered
  local position=0 active_position=1 max_width=0 horizontal_padding vertical_padding
  local expected_keys
  local -a rows centered_rows

  session=$(tmux display-message -p -t "$pane" '#{session_name}')

  while IFS='|' read -r index name active; do
    (( position += 1 ))
    display="$index  $name"
    rows+=("$index|$display")
    (( ${#display} > max_width )) && max_width=${#display}
    [[ $active == 1 ]] && active_position=$position
  done < <(tmux list-windows -t "$session" -F '#{window_index}|#{window_name}|#{window_active}')

  horizontal_padding=$(( (columns - max_width) / 2 - 1 ))
  (( horizontal_padding < 0 )) && horizontal_padding=0

  for display in "${rows[@]}"; do
    index=${display%%|*}
    display=${display#*|}
    printf -v centered '%*s%s' "$horizontal_padding" '' "$display"
    centered_rows+=("$index|$centered")
  done

  # fzf needs spare layout rows even when its input and header are hidden.
  vertical_padding=$(( (lines - ${#rows} - 2) / 2 ))
  (( vertical_padding < 0 )) && vertical_padding=0

  expected_keys='n,r,enter'
  for display in "${rows[@]}"; do
    index=${display%%|*}
    if [[ $index == [0-9] ]]; then
      expected_keys+=",$index"
    fi
  done

  result=$(
    printf '%s\n' "${centered_rows[@]}" |
      fzf \
        --no-input \
        --no-multi \
        --no-sort \
        --layout=reverse \
        --delimiter='|' \
        --with-nth=2 \
        --border=none \
        --info=hidden \
        --no-scrollbar \
        --gutter=' ' \
        --pointer='' \
        --marker='' \
        --margin="$vertical_padding,0" \
        --color='bg:-1,bg+:-1,fg:-1,fg+:green,hl:green,hl+:green,pointer:green,gutter:-1' \
        --header='' \
        --expect="$expected_keys" \
        --bind="load:pos($active_position)"
  ) || return 0

  key=${result%%$'\n'*}
  selected=${result#*$'\n'}

  # Ask the launcher to show the prompt after the popup has closed.
  [[ $key == r ]] && return 10

  if [[ $key == n ]]; then
    new_window "$pane"
    return
  fi

  if [[ $key == [0-9] ]]; then
    select_window "$pane" "$key"
    return
  fi

  window_index=${selected%%|*}
  select_window "$pane" "$window_index"
}

case ${1:-} in
  --pick)
    pick_window "$2" "$3" "$4"
    ;;
  --new)
    new_window "$2"
    ;;
  --select)
    select_window "$2" "$3"
    ;;
  *)
    pane=${1:-${TMUX_PANE:?window-picker must be run from tmux}}
    client=${2:-$(tmux display-message -p '#{client_name}')}
    [[ -n $client ]] || exit 0
    client_width=$(tmux display-message -p -c "$client" '#{client_width}')
    client_height=$(tmux display-message -p -c "$client" '#{client_height}')
    [[ $client_width == <-> && $client_height == <-> ]] || exit 0
    popup_width=$(( client_width * 32 / 100 ))
    popup_height=$(( client_height * 26 / 100 ))
    (( popup_width >= 3 && popup_height >= 3 )) || exit 0
    popup_status=0
    tmux display-popup -c "$client" -t "$pane" -E -w "$popup_width" -h "$popup_height" \
      "$script --pick $pane $(( popup_width - 2 )) $(( popup_height - 2 ))" || popup_status=$?
    # tmux 3.8 returns 128 + SIGHUP when the popup closes before its job exits.
    case $popup_status in
      0|129|130) exit 0 ;;
      10) rename_window "$pane" "$client" ;;
      *) exit "$popup_status" ;;
    esac
    ;;
esac
