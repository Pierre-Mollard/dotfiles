#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DOTFILES_DIR="$PROJECT_DIR/stow"
TARGET_DIR="${HOME}"

stow --dir="$DOTFILES_DIR" --target="$TARGET_DIR" git tmux vim nvim zellij starship docker zsh vivid opencode claude ghostty

# NOTE: only ssh config copy because of secrets...
mkdir -p $TARGET_DIR/.ssh
ln -sf $DOTFILES_DIR/ssh/config $TARGET_DIR/.ssh/config

# NOTE: bash file are meant to be cherry-pick by hand based on local configuration

# clone tokyonight in the nvim-lite cache
mkdir -p ~/.local/share/nvim-lite/site/pack/colors/start/tokyonight.nvim
dir="$HOME/.local/share/nvim-lite/site/pack/colors/start/tokyonight.nvim/"
if [ -d $dir ] && [ -z "$(ls -A "$dir")" ]; then
  git clone https://github.com/folke/tokyonight.nvim "$dir"
fi

# tmux session save/restore plugins, loaded by .tmux.conf when present
for plugin in tmux-resurrect tmux-continuum; do
  dir="$HOME/.local/share/tmux/plugins/$plugin"
  if [ ! -d "$dir" ]; then
    git clone --depth 1 "https://github.com/tmux-plugins/$plugin" "$dir"
  fi
done
