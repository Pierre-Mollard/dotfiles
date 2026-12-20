#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DOTFILES_DIR="$PROJECT_DIR/stow"
TARGET_DIR="${HOME}"

stow --dir="$DOTFILES_DIR" --target="$TARGET_DIR" git tmux vim nvim nvim-lite zellij starship docker zsh vivid lsd bat opencode claude ghostty

# bat only sees themes in ~/.config/bat/themes after rebuilding its cache
if command -v bat >/dev/null 2>&1; then
  bat cache --build >/dev/null
fi

# NOTE: only ssh config copy because of secrets...
mkdir -p "$TARGET_DIR/.ssh"
# Keep a config that was already there (a regular file, not our link)
ssh_config="$TARGET_DIR/.ssh/config"
if [ -f "$ssh_config" ] && [ ! -L "$ssh_config" ]; then
  backup="$ssh_config.bak.$(date +%Y%m%d%H%M%S)"
  mv "$ssh_config" "$backup"
  echo "Existing ssh config saved to $backup"
fi
ln -sf "$DOTFILES_DIR/ssh/config" "$ssh_config"

# NOTE: bash file are meant to be cherry-pick by hand based on local configuration

# clone tokyonight in the nvim-lite cache
mkdir -p ~/.local/share/nvim-lite/site/pack/colors/start/tokyonight.nvim
dir="$HOME/.local/share/nvim-lite/site/pack/colors/start/tokyonight.nvim/"
if [ -d $dir ] && [ -z "$(ls -A "$dir")" ]; then
  git clone https://github.com/folke/tokyonight.nvim "$dir"
fi

# PTUScript syntax for Vim (vim/ folder of tree-sitter-ptuscript, loaded by .vimrc).
# Only when there is no local checkout in ~/projects; Neovim installs its parser by itself.
ptu_dir="$HOME/.local/share/tree-sitter-ptuscript"
if [ ! -d "$HOME/projects/tree-sitter-ptuscript" ]; then
  if [ -d "$ptu_dir/.git" ]; then
    git -C "$ptu_dir" pull --ff-only
  else
    git clone --depth 1 https://github.com/Pierre-Mollard/tree-sitter-ptuscript "$ptu_dir"
  fi
fi
