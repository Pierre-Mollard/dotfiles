#!/bin/sh
# Project picker for tmux (prefix + f): fzf over open sessions and project folders.
# Picking a session switches to it. Picking a folder opens its session, created with
# the dev layout of ~/projects/dotfiles/scripts/tmux_basic_session.sh when found,
# else as a plain session.
# Folders listed: the subfolders of each root in TMUX_PROJECT_ROOTS (":" separated,
# default ~/projects).
# Usage: project-picker.sh [client]
# The client to move defaults to @pmo_popup_client, saved by the prefix + f binding
# just before opening the popup (tmux expands no format in a popup's command)

client=${1:-$(tmux show-option -gqv @pmo_popup_client)}
roots=${TMUX_PROJECT_ROOTS:-$HOME/projects}
layout_script="$HOME/projects/dotfiles/scripts/tmux_basic_session.sh"
accent=$(tmux show-option -gqv @pmo_accent_primary)
[ -n "$accent" ] || accent="#ff9e64"
# current-line bar: the accent mixed into the background, like FZF_DEFAULT_OPTS
selected=$("$(dirname "$0")/fzf-selected-bg.sh" "$accent")

list() {
  # open sessions first, except the hidden scratch ones (prefix + `)
  tmux list-sessions -F '#{session_name}' | grep -v '^_scratch' | sed 's/^/session  /'
  old_ifs=$IFS
  IFS=:
  for root in $roots; do
    for d in "$root"/*/; do
      [ -d "$d" ] && printf 'folder   %s\n' "${d%/}" | sed "s|$HOME|~|"
    done
  done
  IFS=$old_ifs
}

choice=$(
  list | fzf --layout=reverse --no-sort --prompt="Project ❯ " --pointer=❯ --marker=❱ \
    --color="bg+:$selected,prompt:$accent,pointer:$accent,marker:$accent,spinner:$accent,border:$accent"
) || exit 0

kind=${choice%% *}
value=$(printf '%s' "${choice#* }" | sed 's/^ *//')

if [ "$kind" = session ]; then
  tmux switch-client -c "$client" -t "=$value"
  exit 0
fi

dir=$(printf '%s' "$value" | sed "s|^~|$HOME|")
if [ -x "$layout_script" ]; then
  TMUX_CLIENT=$client "$layout_script" "$dir"
else
  name=$(basename "$dir" | tr '.:' '__')
  tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$dir"
  tmux switch-client -c "$client" -t "=$name"
fi
