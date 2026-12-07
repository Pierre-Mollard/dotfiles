#!/bin/sh
# Scratch shell shown in a popup by prefix + ` (see .tmux.conf).
# Attaches the popup to "_scratch-<session>", created on first use, so the same
# shell comes back each time. tmux expands no format in a popup's command or -e,
# and TMUX_PANE there is the popup itself: the binding saves the session in
# @pmo_popup_session (set -F expands it) just before, and the socket is in $TMUX.
session=$(tmux show-option -gqv @pmo_popup_session)
socket=${TMUX%%,*}
# TMUX unset: tmux refuses to open a session from inside another without it
exec env -u TMUX tmux -S "$socket" new-session -A -s "_scratch-$session" \; set-option status off
