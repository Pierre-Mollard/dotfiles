#!/bin/sh
#
# Links the configs of this repo into the home folder with stow. It can be run
# again at any time, for example after a "git pull": it adds the new links,
# removes the ones whose file is gone, and leaves the others alone.
#
#   1. bash scripts/install_external.sh   programs
#   2. bash scripts/install.sh            links to the configs (this script)

# Stop at the first error, and on a variable that isn't set
set -eu

# bat is installed here by cargo. It is not in PATH yet on a new machine.
export PATH="$HOME/.cargo/bin:$PATH"

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DOTFILES_DIR="$PROJECT_DIR/stow"
TARGET_DIR="${HOME}"

PACKAGES="git tmux vim nvim nvim-lite zellij starship docker zsh vivid lsd bat opencode claude ghostty"
# Files in the way of stow are moved here, with the same path as in HOME
BACKUP_DIR="$TARGET_DIR/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

# Before moving anything
if ! command -v stow >/dev/null 2>&1; then
  echo "stow is not installed, run scripts/install_external.sh first" >&2
  exit 1
fi

# backup_target <path relative to HOME>
backup_target() {
  mkdir -p "$(dirname -- "$BACKUP_DIR/$1")"
  mv -- "$TARGET_DIR/$1" "$BACKUP_DIR/$1"
  echo "Backup: ~/$1 -> $BACKUP_DIR/$1"
}

# Put everything back if stow (or a backup) fails
restore_backup() {
  [ -d "$BACKUP_DIR" ] || return 0
  echo "Install failed, restoring files from $BACKUP_DIR" >&2
  find "$BACKUP_DIR" ! -type d | while IFS= read -r saved; do
    original="$TARGET_DIR/${saved#"$BACKUP_DIR/"}"
    if [ -e "$original" ] || [ -L "$original" ]; then
      echo "Not restored, already exists: $original" >&2
      continue
    fi
    mkdir -p "$(dirname -- "$original")"
    mv -- "$saved" "$original"
  done
}

# backup_conflicts <package>: move away what stow would refuse to replace.
# Links that already point into this repo are left alone, and never followed.
backup_conflicts() {
  package_dir="$DOTFILES_DIR/$1"
  stow_real=$(realpath -- "$DOTFILES_DIR")
  # The excluded names are ignored by stow, so they would not be replaced
  find "$package_dir" \( -type f -o -type l \) \
    ! -name .stow-local-ignore ! -name .gitignore ! -name '*~' |
    while IFS= read -r src; do
      # Check each level of the path: .config, .config/bat, .config/bat/config
      rest="${src#"$package_dir/"}"
      path=""
      while [ -n "$rest" ]; do
        path="${path:+$path/}${rest%%/*}"
        case "$rest" in
        */*) rest="${rest#*/}" ;;
        *) rest="" ;;
        esac
        target="$TARGET_DIR/$path"

        if [ -L "$target" ]; then
          # stow only accepts its own links, which are relative
          case "$(readlink -- "$target")" in
          /*) ;;
          *)
            resolved=$(realpath -m -- "$target")
            case "$resolved" in
            "$stow_real"/*)
              if [ -n "$rest" ] || [ "$resolved" = "$(realpath -- "$src")" ]; then
                break
              fi
              ;;
            esac
            ;;
          esac
          # A linked ~/.config or ~/.claude also holds files that are not ours
          if [ -n "$rest" ] && [ -d "$target" ] && [ "$path" = "${path%%/*}" ]; then
            echo "$target is a link to another directory, move it by hand first" >&2
            exit 1
          fi
          backup_target "$path"
          break
        elif [ ! -e "$target" ]; then
          break
        elif [ -d "$target" ] && [ -n "$rest" ]; then
          continue
        else
          backup_target "$path"
          break
        fi
      done
    done
}

# clone_or_update <url> <folder>
clone_or_update() {
  if [ -d "$2/.git" ]; then
    # Being offline is not a reason to stop: the current copy still works
    if ! git -C "$2" pull --ff-only; then
      echo "Could not update $2, keeping the current version" >&2
    fi
  else
    git clone --depth 1 "$1" "$2"
  fi
}

trap restore_backup EXIT
for package in $PACKAGES; do
  backup_conflicts "$package"
done
# --restow also removes links to files that are no longer in this repo
# shellcheck disable=SC2086 # one argument per package
stow --restow --dir="$DOTFILES_DIR" --target="$TARGET_DIR" $PACKAGES
trap - EXIT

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

# Tokyo Night for nvim-lite, which loads it as a plain Vim package
clone_or_update https://github.com/folke/tokyonight.nvim \
  "$HOME/.local/share/nvim-lite/site/pack/colors/start/tokyonight.nvim"

# PTUScript syntax for Vim (vim/ folder of tree-sitter-ptuscript, loaded by .vimrc).
# Only when there is no local checkout in ~/projects; Neovim installs its parser by itself.
if [ ! -d "$HOME/projects/tree-sitter-ptuscript" ]; then
  clone_or_update https://github.com/Pierre-Mollard/tree-sitter-ptuscript \
    "$HOME/.local/share/tree-sitter-ptuscript"
fi
