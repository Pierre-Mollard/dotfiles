#!/bin/sh
# Print the fzf current-line background for an accent colour: 15% of the accent
# mixed into the Tokyo Night background #1a1b26 (the orange #ff9e64 gives #3c2f2f).
# Same mix as FZF_DEFAULT_OPTS in ~/.zshrc. Accents that are not #rrggbb (e.g. a
# tmux colour number) get the Tokyo Night selection blue #283457.
# Usage: fzf-selected-bg.sh '#ff9e64'

accent=$1
case $accent in
  \#[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]) ;;
  *) echo '#283457'; exit 0 ;;
esac

mix() { # background channel, accent channel (both hex digits)
  echo $(( (0x$1 * 85 + 0x$2 * 15 + 50) / 100 ))
}
r=$(printf '%s' "$accent" | cut -c2-3)
g=$(printf '%s' "$accent" | cut -c4-5)
b=$(printf '%s' "$accent" | cut -c6-7)
printf '#%02x%02x%02x\n' "$(mix 1a "$r")" "$(mix 1b "$g")" "$(mix 26 "$b")"
