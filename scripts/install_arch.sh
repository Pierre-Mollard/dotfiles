#!/usr/bin/env bash

set -e

sudo pacman -S --needed \
  ghostty xdg-terminal-exec waybar hyprlauncher ttf-jetbrains-mono-nerd stow lsd vivid fzf \
  base-devel cmake ninja gdb \
  clang rust rust-analyzer \
  neovim git github-cli ripgrep fd tree-sitter-cli \
  bat git-delta difftastic starship \
  curl unzip nodejs npm

# base-devel includes GCC, Make and pkgconf; rust includes Cargo and rustfmt.
# git-delta is the git pager, difftastic the on-demand structural diff (git dft);
# bat provides the tokyonight_night theme delta uses (install.sh builds its cache).
# github-cli (gh) is used by the commit count in the tmux status bar.
# clang provides clangd. LazyVim's Mason installs the Lua, Bash, CMake,
# JSON and Markdown servers when Neovim starts.

# xcp is not in the official Arch repos. Install it for the current user.
cargo install --locked xcp
