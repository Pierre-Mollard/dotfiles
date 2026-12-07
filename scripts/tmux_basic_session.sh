#!/bin/bash
# Open the dev session of a project folder, creating it with its windows the first time.
# Usage: tmux_basic_session.sh [folder]   (default: current folder)
# Works from outside tmux (attaches) and inside it (switches the client).
# Also used by the tmux project picker (prefix + f).

dir=$(cd "${1:-$PWD}" && pwd) || exit 1
session=${dir##*/}
session=${session:-root}    # / has no basename
session=${session//[.:]/_}  # tmux doesn't allow . or : in session names

# "=" makes tmux match the exact name, not a prefix ("dot" isn't "dotfiles")
if ! tmux has-session -t "=$session" 2>/dev/null; then
  tmux new-session -d -s "$session" -n "DEV" -c "$dir"
  tmux send-keys -t "=$session:DEV" 'nvim .' C-m

  tmux new-window -d -t "=$session:" -n "AI" -c "$dir"
  tmux send-keys -t "=$session:AI" 'claude' C-m

  tmux new-window -d -t "=$session:" -n "PRD" -c "$dir"

  tmux new-window -d -t "=$session:" -n "TST" -c "$dir"

  tmux new-window -d -t "=$session:" -n "GIT" -c "$dir"
  tmux send-keys -t "=$session:GIT" 'git status' C-m
fi

# TMUX_CLIENT: the client to switch, set by the picker (it runs in a popup)
if [ -n "$TMUX" ]; then
  tmux switch-client ${TMUX_CLIENT:+-c "$TMUX_CLIENT"} -t "=$session:DEV"
else
  tmux attach-session -t "=$session:DEV"
fi
