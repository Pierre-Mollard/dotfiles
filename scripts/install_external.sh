#!/usr/bin/env bash
#
# Installs the programs these dotfiles use, or updates them when they are
# already there. It can be run again at any time.
#
#   1. bash scripts/install_external.sh   programs (this script)
#   2. bash scripts/install.sh            links to the configs
#
# Works on Debian/Ubuntu, Fedora, Red Hat 9 and 10, Arch, and on distros based on
# them (Mint, Rocky, AlmaLinux, Manjaro...).
# On any other distro it says what to install by hand, then does the rest.
#
# Not handled here:
#   - AI tools: see setup_ai.sh
#   - Arch desktop programs (Ghostty, Waybar...): see install_arch.sh
#
# ---------------------------------------------------------------------------
# Note: git with a special ssh key name
# ---------------------------------------------------------------------------
# To load the key one time:
#   eval "$(ssh-agent -s)"
#   ssh-add ~/.ssh/github
#
# To set it up for good, in ~/.ssh/config:
#   Host github.com
#   HostName github.com
#   User git
#   IdentityFile ~/.ssh/github
#   IdentitiesOnly yes
#   AddKeysToAgent yes
# ---------------------------------------------------------------------------

# Stop at the first error, on a variable that isn't set, and when a command
# fails inside a pipe
set -euo pipefail

# Programs installed by cargo and fzf go in these folders. They are not in PATH
# yet on a new machine, and this script uses some of them (rustup, cargo, bat).
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

print_step() {
  echo
  echo "==> $1"
}

# clone_or_update <url> <folder>
clone_or_update() {
  if [ -d "$2/.git" ]; then
    git -C "$2" pull --ff-only
  else
    git clone --depth 1 "$1" "$2"
  fi
}

# get_latest_release <owner/repo>
# Asks GitHub for the latest stable release of a project, and sets:
#   RELEASE          its full description, as JSON
#   RELEASE_VERSION  its version, without the "v" in front
get_latest_release() {
  RELEASE=$(curl --fail --silent --show-error --location \
    "https://api.github.com/repos/$1/releases/latest")
  RELEASE_VERSION=$(echo "$RELEASE" | jq --raw-output '.tag_name | ltrimstr("v")')
}

# download_release_file <file name> <folder>
# Downloads a .tar.gz of the release found by get_latest_release, checks that it
# is intact, and extracts it in the folder.
download_release_file() {
  file_info=$(echo "$RELEASE" | jq --arg name "$1" '.assets[] | select(.name == $name)')
  if [ -z "$file_info" ]; then
    echo "$1 is not in the release $RELEASE_VERSION, was it renamed?" >&2
    exit 1
  fi
  url=$(echo "$file_info" | jq --raw-output '.browser_download_url')
  checksum=$(echo "$file_info" | jq --raw-output '.digest | ltrimstr("sha256:")')

  curl --fail --silent --show-error --location --output "$2/$1" "$url"
  echo "$checksum  $2/$1" | sha256sum --check
  tar --extract --gzip --file "$2/$1" --directory "$2"
}

# Set RELEASE_ARCHITECTURE to the processor name used in the release files
detect_release_architecture() {
  case "$(uname --machine)" in
  x86_64) RELEASE_ARCHITECTURE="x86_64" ;;
  aarch64) RELEASE_ARCHITECTURE="arm64" ;;
  *)
    echo "No official Neovim and tmux programs for this processor" >&2
    exit 1
    ;;
  esac
}

# Set DISTRO to the family of this distro: debian, fedora, redhat, arch or unknown
detect_distro() {
  DISTRO="unknown"

  # Every recent distro describes itself in this file
  if [ ! -r /etc/os-release ]; then
    return
  fi

  # ID is the distro itself (ubuntu). ID_LIKE lists the ones it is based on
  # (debian), and is missing when it isn't based on another one.
  # shellcheck source=/dev/null
  distro_id=$(. /etc/os-release && echo "${ID:-}")
  # shellcheck source=/dev/null
  distro_parents=$(. /etc/os-release && echo "${ID_LIKE:-}")

  # The closest parent is listed first. Rocky for example has "rhel centos fedora",
  # so it is found as Red Hat before Fedora.
  for name in $distro_id $distro_parents; do
    case "$name" in
    debian | ubuntu)
      DISTRO="debian"
      return
      ;;
    fedora)
      DISTRO="fedora"
      return
      ;;
    rhel | centos)
      DISTRO="redhat"
      return
      ;;
    arch)
      DISTRO="arch"
      return
      ;;
    esac
  done
}

# ---------------------------------------------------------------------------
# System packages, one function per distro
#
# The C tools (compiler, cmake, clang) are there to build the cargo programs.
# ---------------------------------------------------------------------------

# One broken repository, for example an old PPA, makes "update" fail even when all
# the others are fine. So only warn: if something needed is really missing, the
# "install" that comes after will fail and stop the script.
update_apt_lists() {
  if ! sudo apt-get update; then
    echo "A repository could not be read (see the error above), continuing without it." >&2
    echo "If you don't need it anymore, remove its file in /etc/apt/sources.list.d" >&2
  fi
}

install_packages_debian() {
  update_apt_lists

  # "install" also updates the packages that are already installed
  sudo apt-get install --yes \
    zsh zsh-autosuggestions zsh-syntax-highlighting \
    stow git curl jq ca-certificates \
    build-essential cmake pkg-config clang
}

# Packages that have the same name on Fedora and Red Hat
DNF_PACKAGES=(
  zsh stow git gh jq
  gcc gcc-c++ make cmake pkgconf-pkg-config clang
  tar           # used by the fzf installer
  /usr/bin/curl # the package that has this file: curl, or curl-minimal on Red Hat
)

# install_with_dnf <package>...
install_with_dnf() {
  # "install" skips what is already installed, even when it is out of date,
  # so "upgrade" is needed for a machine that ran this script before
  sudo dnf install --assumeyes "$@"
  sudo dnf upgrade --assumeyes "$@"
}

install_packages_fedora() {
  install_with_dnf "${DNF_PACKAGES[@]}" zsh-autosuggestions zsh-syntax-highlighting
}

# Red Hat, Rocky, AlmaLinux, CentOS Stream
install_packages_redhat() {
  # stow and gh are not in Red Hat's own repositories. They are in EPEL, the
  # extra packages maintained by Fedora for Red Hat.
  if ! rpm --query epel-release; then
    redhat_version=$(rpm --eval '%{rhel}') # 9 or 10
    sudo dnf install --assumeyes \
      "https://dl.fedoraproject.org/pub/epel/epel-release-latest-$redhat_version.noarch.rpm"
  fi

  install_with_dnf "${DNF_PACKAGES[@]}"

  # Not packaged for Red Hat 10, so git is used on every version
  install_zsh_plugins_from_git
}

# Arch always has recent versions, so everything comes from pacman there:
# nothing to build with cargo.
install_packages_arch() {
  # Arch doesn't support updating only some packages, so this updates the whole
  # system. pacman shows the list and asks before doing it.
  sudo pacman --sync --refresh --sysupgrade --needed \
    zsh zsh-autosuggestions zsh-syntax-highlighting \
    stow git curl github-cli tmux neovim \
    fzf bat git-delta difftastic tree-sitter-cli vivid lsd starship ripgrep fd

  # An older version of this script used cargo on Arch too. Those copies come
  # first in PATH and would never be updated again, so point them out.
  for program in tmux nvim fzf bat delta difft tree-sitter vivid lsd starship rg fd; do
    program_path=$(command -v "$program")
    case "$program_path" in
    "$HOME"/*)
      echo "Old copy used instead of the pacman one, remove it: $program_path"
      ;;
    esac
  done
}

# For the distros that don't have packages for them. .zshrc loads this folder when
# it doesn't find the system ones.
install_zsh_plugins_from_git() {
  plugins_dir="$HOME/.local/share/zsh/plugins"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions.git \
    "$plugins_dir/zsh-autosuggestions"
  clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting.git \
    "$plugins_dir/zsh-syntax-highlighting"
}

# Other distros: check that the needed programs are there, and list them if not
install_packages_unknown() {
  missing=""
  for program in zsh stow git curl jq cc cmake clang gh; do
    if ! command -v "$program" >/dev/null 2>&1; then
      missing="$missing $program"
    fi
  done

  if [ -n "$missing" ]; then
    echo "This distro isn't supported, install these with its package manager:" >&2
    echo " $missing" >&2
    echo "Then run this script again." >&2
    exit 1
  fi

  install_zsh_plugins_from_git
}

# ---------------------------------------------------------------------------
# GitHub CLI (gh): used by the commit count in the tmux status bar
# ---------------------------------------------------------------------------

# Only for Debian/Ubuntu. Their own gh package is too old: GitHub says versions
# 2.45 and 2.46 are broken. So this adds GitHub's apt repository, as described in
# https://github.com/cli/cli/blob/trunk/docs/install_linux.md
install_github_cli_debian() {
  # Already installed with Homebrew: update that one, to not have two copies
  if command -v brew >/dev/null 2>&1; then
    if brew list gh >/dev/null 2>&1; then
      brew upgrade gh
      return
    fi
  fi

  key_url="https://cli.github.com/packages/githubcli-archive-keyring.gpg"
  key_file="/etc/apt/keyrings/githubcli-archive-keyring.gpg"
  repo_file="/etc/apt/sources.list.d/github-cli.list"
  architecture=$(dpkg --print-architecture)

  # Key that signs the packages. Downloaded every time, because GitHub renews it.
  downloaded_key=$(mktemp)
  curl --fail --silent --show-error --location --output "$downloaded_key" "$key_url"
  sudo mkdir --parents /etc/apt/keyrings
  sudo install --mode=644 "$downloaded_key" "$key_file"
  rm "$downloaded_key"

  # Address of the repository
  echo "deb [arch=$architecture signed-by=$key_file] https://cli.github.com/packages stable main" |
    sudo tee "$repo_file" >/dev/null

  # Read the new repository, then install or update gh
  update_apt_lists
  sudo apt-get install --yes gh
}

# ---------------------------------------------------------------------------
# Rust, and the programs built with cargo
# ---------------------------------------------------------------------------

install_rust() {
  if ! command -v rustup >/dev/null 2>&1; then
    # Official installer. PATH is already set in the zsh config, so it doesn't
    # need to edit any shell file.
    curl --proto '=https' --tlsv1.2 --fail --silent --show-error https://sh.rustup.rs |
      sh -s -- -y --no-modify-path
  fi

  # Installs the stable version, or updates it
  rustup toolchain install stable \
    --component rust-analyzer,rust-src,rustfmt,clippy
}

# cargo rather than the system packages: Debian and Ubuntu have old versions, or
# don't have them at all, and this works the same on any distro.
install_cargo_programs() {
  programs=(
    bat             # cat with colours, also holds the theme used by delta
    git-delta       # git pager
    difftastic      # structural diff (git dft)
    tree-sitter-cli # nvim-treesitter needs 0.26.1 or newer to build parsers
    vivid           # LS_COLORS theme
    lsd             # ls replacement (ls, l, ll, la)
    starship        # prompt
    ripgrep         # rg: search in files, used by Neovim
    fd-find         # fd: find files, used by Neovim
  )

  # cargo only builds the ones that are missing or have a newer version.
  # A first run builds them all, which can take 10 to 30 minutes.
  # +stable: ignore any other Rust version set as default on this machine
  cargo +stable install --locked "${programs[@]}"
}

# ---------------------------------------------------------------------------
# fzf (fuzzy finder)
# ---------------------------------------------------------------------------

# Official install in the home folder: Ubuntu's fzf is too old for "fzf --zsh",
# and it isn't a cargo program (it is written in Go).
install_fzf() {
  fzf_dir="$HOME/.fzf"
  clone_or_update https://github.com/junegunn/fzf.git "$fzf_dir"

  # --bin: only download the program, don't edit the shell configs
  "$fzf_dir/install" --bin

  # ~/.local/bin comes before /usr/bin in PATH, so this one is used first
  mkdir --parents "$HOME/.local/bin"
  ln --symbolic --force "$fzf_dir/bin/fzf" "$HOME/.local/bin/fzf"
}

# ---------------------------------------------------------------------------
# Neovim and tmux
#
# Official programs from GitHub, because most distros have old versions.
# ---------------------------------------------------------------------------

# Installed as described in
# https://github.com/neovim/neovim/blob/master/INSTALL.md
install_neovim() {
  nvim_name="nvim-linux-$RELEASE_ARCHITECTURE"
  nvim_dir="/opt/$nvim_name"

  get_latest_release neovim/neovim

  # The first line of "nvim --version" is for example "NVIM v0.13.0"
  if [ -x "$nvim_dir/bin/nvim" ]; then
    installed_version=$("$nvim_dir/bin/nvim" --version | sed --quiet 1p)
    if [ "$installed_version" = "NVIM v$RELEASE_VERSION" ]; then
      echo "Already the latest version: $RELEASE_VERSION"
      return
    fi
  fi

  # Only replace the old version once the new one is downloaded and checked
  temp_dir=$(mktemp --directory)
  download_release_file "$nvim_name.tar.gz" "$temp_dir"
  sudo rm --recursive --force "$nvim_dir"
  sudo cp --recursive "$temp_dir/$nvim_name" /opt/
  rm --recursive "$temp_dir"

  # /usr/local/bin comes before /usr/bin in PATH, so this one is used before the
  # distro's own nvim
  sudo ln --symbolic --force "$nvim_dir/bin/nvim" /usr/local/bin/nvim
  echo "Installed Neovim $RELEASE_VERSION, restart it where it is open"
}

# One program without dependencies, built by the tmux project:
# https://github.com/tmux/tmux-builds
install_tmux() {
  # Already installed with Homebrew: update that one, to not have two copies
  if command -v brew >/dev/null 2>&1; then
    if brew list tmux >/dev/null 2>&1; then
      brew upgrade tmux
      return
    fi
  fi

  get_latest_release tmux/tmux-builds

  # "tmux -V" is for example "tmux 3.8a"
  if [ -x /usr/local/bin/tmux ]; then
    if [ "$(/usr/local/bin/tmux -V)" = "tmux $RELEASE_VERSION" ]; then
      echo "Already the latest version: $RELEASE_VERSION"
      return
    fi
  fi

  temp_dir=$(mktemp --directory)
  download_release_file "tmux-$RELEASE_VERSION-linux-$RELEASE_ARCHITECTURE.tar.gz" "$temp_dir"
  sudo install --mode=755 "$temp_dir/tmux" /usr/local/bin/tmux
  rm --recursive "$temp_dir"

  echo "Installed tmux $RELEASE_VERSION. A tmux that is already running keeps the"
  echo "old version until all its sessions are closed."
}

# ---------------------------------------------------------------------------
# Final setup
# ---------------------------------------------------------------------------

# bat only knows the Tokyo Night theme once it is in its cache, and the cache has
# to be built again after each bat update
build_bat_cache() {
  if [ -d "$HOME/.config/bat/themes" ]; then
    bat cache --build
  else
    echo "bat config not linked yet, install.sh will do it"
  fi
}

# Use zsh as the login shell
set_login_shell() {
  user_name=$(id --user --name)
  # 7th field of the user's line in /etc/passwd
  current_shell=$(getent passwd "$user_name" | cut --delimiter=: --fields=7)

  # Only compare the name, zsh can be in /bin or in /usr/bin
  if [ "$(basename "$current_shell")" = "zsh" ]; then
    echo "Already zsh"
    return
  fi

  # Take the path from the list of allowed login shells
  zsh_path=$(grep --max-count=1 '/zsh$' /etc/shells)

  # usermod rather than chsh, which is not installed on every distro.
  # Not worth stopping the script if it fails.
  if ! sudo usermod --shell "$zsh_path" "$user_name"; then
    echo "Could not change the login shell to $zsh_path, do it by hand" >&2
    return
  fi
  echo "Changed to $zsh_path, used from your next login"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

# As root, everything would be installed in root's home folder
if [ "$(id --user)" -eq 0 ]; then
  echo "Run this script as your regular user, it uses sudo when needed" >&2
  exit 1
fi

detect_distro
print_step "Distro family: $DISTRO"

print_step "System packages"
case "$DISTRO" in
debian) install_packages_debian ;;
fedora) install_packages_fedora ;;
redhat) install_packages_redhat ;;
arch) install_packages_arch ;;
unknown) install_packages_unknown ;;
esac

if [ "$DISTRO" = "debian" ]; then
  print_step "GitHub CLI"
  install_github_cli_debian
fi

# Arch already got all of these from pacman
if [ "$DISTRO" != "arch" ]; then
  print_step "Rust"
  install_rust

  print_step "Programs built with cargo"
  install_cargo_programs

  print_step "fzf"
  install_fzf

  detect_release_architecture

  print_step "Neovim"
  install_neovim

  print_step "tmux"
  install_tmux
fi

print_step "bat theme"
build_bat_cache

print_step "Login shell"
set_login_shell

print_step "Programs are installed and up to date"
echo "Next: bash scripts/install.sh"

if ! gh auth status >/dev/null 2>&1; then
  echo "gh is not logged in, the tmux commit count needs it."
  echo "See the setup notes in stow/tmux/.config/tmux/bin/github-commits.sh"
fi
