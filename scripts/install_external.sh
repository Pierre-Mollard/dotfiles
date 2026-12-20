#!/usr/bin/env bash
sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting
chsh -s $(which zsh)

# Git special key name for ssh
#
# To reload one time
## eval "$(ssh-agent -s)"
## ssh-add ~/.ssh/github
#
# To setup ssh for a new key name
# In ~/.ssh/config
## Host github.com
## HostName github.com
## User git
## IdentityFile ~/.ssh/github
## IdentitiesOnly yes
## AddKeysToAgent yes

set -euo pipefail

echo "==> Detecting distribution package manager..."

if command -v apt-get >/dev/null 2>&1; then
  echo "==> Detected Debian/Ubuntu. Installing packages via APT..."
  sudo apt-get update -y
  sudo apt-get install -y zsh-autosuggestions zsh-syntax-highlighting

elif command -v pacman >/dev/null 2>&1; then
  echo "==> Detected Arch Linux. Installing packages via pacman..."
  sudo pacman -Sy --noconfirm zsh-autosuggestions zsh-syntax-highlighting

elif command -v dnf >/dev/null 2>&1; then
  echo "==> Detected Fedora/RHEL. Installing packages via dnf..."
  sudo dnf install -y zsh-autosuggestions zsh-syntax-highlighting

else
  echo "==> No supported system package manager found. Falling back to Git clone..."
  ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.local/share/zsh/plugins}"
  mkdir -p "$ZSH_CUSTOM_DIR"

  if [ ! -d "$ZSH_CUSTOM_DIR/zsh-autosuggestions" ]; then
    echo "==> Cloning zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM_DIR/zsh-autosuggestions"
  else
    echo "==> zsh-autosuggestions already cloned. Pulling latest..."
    git -C "$ZSH_CUSTOM_DIR/zsh-autosuggestions" pull
  fi

  if [ ! -d "$ZSH_CUSTOM_DIR/zsh-syntax-highlighting" ]; then
    echo "==> Cloning zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM_DIR/zsh-syntax-highlighting"
  else
    echo "==> zsh-syntax-highlighting already cloned. Pulling latest..."
    git -C "$ZSH_CUSTOM_DIR/zsh-syntax-highlighting" pull
  fi
fi

## Rust components
rustup component add rust-analyzer rust-src rustfmt clippy

## Diff tools: delta (git pager) and difftastic (git dft); bat holds the theme delta uses.
## cargo rather than apt: apt has an old delta and no difftastic, and this works on any distro.
cargo install --locked bat git-delta difftastic

## Tree-sitter CLI: nvim-treesitter (main) needs >= 0.26.1 to build parsers, apt's is too old
cargo install --locked tree-sitter-cli

## LS_COLORS theme (cargo: no sudo, any distro, and a vivid with the tokyonight themes)
cargo install --locked vivid

## ls replacement (ls, l, ll, la in .zshrc/.zprofile), colors from LS_COLORS + stow package lsd
cargo install --locked lsd

## Prompt (starship.toml + prompt.zsh in stow package starship)
cargo install --locked starship

## Fuzzy finder: official user-mode install, not apt (Ubuntu's fzf is too old for `fzf --zsh`).
## Not a cargo crate (Go). The binary is linked into ~/.local/bin, ahead of /usr/bin in PATH.
if [ -d "$HOME/.fzf" ]; then
  git -C "$HOME/.fzf" pull --ff-only
else
  git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
fi
"$HOME/.fzf/install" --bin
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/.fzf/bin/fzf" "$HOME/.local/bin/fzf"

echo "==> Installation complete!"
