
## Dotfiles

Select the bash init rc files from the different files in `Dotfiles` (avoid duplication with current bashrc you the new env).

If copied then sourced in the main bashrc, then add a dot '.' before the filename for consistency.

Careful, some bashrc like omarchy source the main configuration themselves.

## Install or update a machine

From the root of this repo, as your regular user:

```bash
bash scripts/install_external.sh   # programs
bash scripts/install.sh            # links to the configs
```

Both can be run again at any time: run them after a `git pull` to update a machine.
`install_external.sh` detects Debian/Ubuntu, Fedora, Red Hat 9 and 10, and Arch (and
distros based on them, like Mint, Rocky or Manjaro).

- The first run builds the Rust programs, which can take 10 to 30 minutes
- Neovim and tmux are the latest official releases from GitHub (from pacman on Arch).
  Close Neovim before an update. A running tmux keeps its old version until all its
  sessions are closed
- If tmux (or `gh`, on Debian/Ubuntu) was installed with Homebrew, that copy is updated
- On Arch it updates the whole system, pacman asks before doing it
- On Red Hat it turns on EPEL, the extra repository that has stow and gh
- `install.sh` moves files that are in the way to `~/.dotfiles-backup/`
- The commit count in the tmux bar needs a GitHub token, see the notes in
  `stow/tmux/.config/tmux/bin/github-commits.sh`

## File tree

This is how the dotfiles are mapped from this repo to the new environmemt:

stow/
├── bash/
│   └── dot-bashrc           # → ~/.bashrc
├── git/
│   └── dot-gitconfig        # → ~/.gitconfig
├── vim/
│   └── dot-vimrc            # → ~/.vimrc
├── nvim/
│   └── dot-config/
│       └── nvim/            # → ~/.config/nvim/
└── tmux/
    └── dot-config/
        └── tmux/            # → ~/.config/tmux/

Using stow, all the package inside this directory will be symlink to HOME (~/).
All dot-name will be converted to .name by stow using the --dotefiles argument.
(not working so keeping .config)

## Pi agent

The `pi` Stow package links `~/.pi/agent/settings.json` and the Tokyo Night
Night theme in `~/.pi/agent/themes/tokyonight-night.json`. Pi writes
machine-local state into settings, so Git tracks `settings.example.json`
with the shared defaults instead. Credentials, the model store, sessions,
and the Pi installation stay outside the package.

Extensions in `~/.pi/agent/extensions/` are loaded globally. Run `/reload`
after installing or editing them:

- **Attention bell:** emits BEL when Pi finishes a run or opens a blocking
  extension prompt. Your terminal or multiplexer controls the alert.
- **Tab status:** shows ready, working, or waiting for input in the terminal
  title, where supported.
- **Compact footer:** shows the Git branch, model, thinking level, and context
  usage. Use `/compact-footer` to toggle back to Pi's default footer.
- **Shell confirmation:** asks before common destructive Bash tool calls
  such as `rm -rf`, `git reset --hard`, and `git push --force`. Matching calls
  are blocked if confirmation isn't available. This is a heuristic guardrail,
  not a sandbox; it doesn't cover manually typed shell commands.
- **Model presets:** `/fast` selects `openai/gpt-5.4-mini` with low thinking;
  `/deep` selects `openai/gpt-6.2-sol` with high thinking. These commands
  change the current session, not the global defaults.
- **Repository diff:** `/diff` opens a read-only picker for staged, unstaged,
  and untracked changes. Use arrows or Page Up/Down to scroll, Left/Right to
  pan, Escape to return to the file list, and `q` to close the preview.
- **Prompt panel:** adds an OpenCode-inspired accent rail, a labeled prompt
  border, and command hints while preserving Pi's editor keybindings.

From the repo root, on a fresh setup with no existing Pi settings:

```bash
pi_config=stow/pi/.pi/agent
cp -n "$pi_config/settings.example.json" "$pi_config/settings.json"
stow --no-folding -d stow -t "$HOME" pi
```

If Pi already has a regular `~/.pi/agent/settings.json`, back it up outside
this repo and copy it to `stow/pi/.pi/agent/settings.json` instead of using
the template. Move the original out of the way before running Stow, then
verify the linked file matches your backup.

## Ghostty on Arch Linux

From the root of this repo:

```bash
sudo pacman -S --needed ghostty xdg-terminal-exec ttf-jetbrains-mono-nerd stow
stow -d stow -t "$HOME" ghostty
```

This links `~/.config/ghostty/config` and makes Ghostty the preferred terminal
for XDG-aware launchers through `~/.config/xdg-terminals.list`. Verify the
selection with `xdg-terminal-exec --print-id`. Applications with their own
terminal preference may need to be configured separately.

For the full Arch setup (Ghostty, CLI utilities, C and Rust tooling, and
LazyVim dependencies), run `bash scripts/install_arch.sh` as your regular user.
The script installs `clangd` and `rust-analyzer` system-wide; LazyVim's Mason
installs the other configured language servers when you open Neovim. Cargo
installs `xcp` in `~/.cargo/bin` by default, so add that directory to your
shell's `PATH` if it isn't already there.

## Hyprland on Arch Linux

The optional `hyprland` Stow package uses the Lua config format in Hyprland
0.57. It auto-detects monitors and starts Waybar with workspaces, time,
network status, battery, and hostname. No launcher or file manager is required.
Install the bar and its font with `sudo pacman -S --needed waybar ttf-jetbrains-mono-nerd`
if you didn't run the Arch setup script. Back up and move any conflicting files under
`~/.config/hypr/` or `~/.config/waybar/`, then run from the repo root:

```bash
stow -d stow -t "$HOME" hyprland
```

`Super+Q` opens Ghostty, `Super+C` closes the active window, and `Super+M`
exits Hyprland. Use `Super+1` through `Super+0` to switch workspaces, or add
`Shift` to move the active window to that workspace. If you're already in
Hyprland, run `waybar` to preview the bar without logging out.

## Keys Handling

To generate keys for Github :

```bash
ssh-keygen -t ed25519 -C "pierre.mollard@proton.me"
```

- Choose a name (prompted with ssh)
- Move the keys in home/.ssh
- Use the script `scripts/git_add_user.sh` to add credentials to .gitconfig (or copy the config first from `dotfiles`)
- Important: add the public key to github profile
- source the `bashrc_perso` that load the private key into the ssh agent

## Help update this repo

If you clone this repo with HTTPS, use the script `scripts/git_repo_ssh.sh` to reset the remote to SSH so you can use the SSH keys.

## List of all deps recommended for a WSL or any Linux env

gperf python3 python3-pip python3-venv cmake ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0
stow

## Windows Terminal setup

Background color with tokyonight : #1a1b26 (same as WezTerm)
Configuration source: <https://github.com/jiyometrik/tokyonight-windows-terminal/tree/master>

## WezTerm on Windows

Config: `configurations/wezterm.lua`.

No installer or admin rights needed: download the portable zip from
<https://wezterm.org/install/windows.html>, unzip it anywhere in your user folder and run `wezterm-gui.exe`.
It does not update itself (or use `scoop install wezterm` from the `extras` bucket, also user mode).

Config lookup: <https://wezterm.org/config/files.html>. Use `%USERPROFILE%\.wezterm.lua` or point
`WEZTERM_CONFIG_FILE` at it. A `wezterm.lua` next to the exe also works ("thumb drive mode"),
but upstream only recommends that when running from a USB stick.

## Docker

if running lazyvim through a container but not tmux, docker need access to the tmux socket:

```bash
docker run -it \
  -v /tmp/tmux-$(id -u):/tmp/tmux-$(id -u) \
  -e TMUX=$TMUX \
  -e TMUX_PANE=$TMUX_PANE \
  your-dev-image
```

Pane navigation (C-h/j/k/l) from a container shell works without this. The socket is only needed
so nvim inside the container can hand over to tmux when it reaches its edge split.
It also needs a `tmux` binary in the image. `TMUX_PANE` changes with every pane, so with
`docker exec` pass it again each time: `docker exec -it -e TMUX -e TMUX_PANE <container> bash`

## PTUScript in Vim on another machine (without these dotfiles)

The Vim plugin of [tree-sitter-ptuscript](https://github.com/Pierre-Mollard/tree-sitter-ptuscript)
is three files. Copying them into `~/.vim` is the strict minimum, and works with any Vim
(also Vim 7.4 on RHEL 7, which has no packages):

```sh
for d in ftdetect ftplugin syntax; do
  mkdir -p ~/.vim/$d
  curl -fsSLo ~/.vim/$d/ptuscript.vim \
    https://raw.githubusercontent.com/Pierre-Mollard/tree-sitter-ptuscript/main/vim/$d/ptuscript.vim
done
```

and in `~/.vimrc` (often already on through the system vimrc; `filetype plugin on` gives `--` comments):

```vim
syntax on
filetype plugin on
```

Optional, the same Tokyo Night colors as Neovim (only applied with a tokyonight colorscheme):

```sh
mkdir -p ~/.vim/after/syntax
curl -fsSLo ~/.vim/after/syntax/ptuscript.vim \
  https://raw.githubusercontent.com/Pierre-Mollard/dotfiles/main/stow/vim/.vim/after/syntax/ptuscript.vim
```

## Git diff tools

`git diff`, `git log -p`, `git show` and `git add -p` go through **delta** (syntax highlighting, line numbers,
`n` / `N` to jump between files). Without delta installed, git falls back to `less`.

**difftastic** compares code by its syntax instead of line by line, so moved, re-indented or re-wrapped code
shows only what really changed. It is used on demand through these aliases (stow package `git`):

| Alias | Difftastic version of | Shows | Examples |
|---|---|---|---|
| `git dft` | `git diff` | uncommitted changes, or the difference between two points | `git dft`, `git dft --staged`, `git dft main` |
| `git dlog` | `git log -p` | the history, each commit with its diff | `git dlog -3`, `git dlog -- path/to/file` |
| `git dshow` | `git show` | one commit and its diff (last commit by default) | `git dshow`, `git dshow a1b2c3d` |

`git log` and `git show` only use an external diff tool with `--ext-diff`, which is why `dlog` and `dshow` add it.
Difftastic output is for reading only: it cannot be applied as a patch.

## Colors

Target theme everywhere: Tokyo Night (night), background `#1a1b26`.

| Tool | Where (stow package or file) | How the colors are set | Tokyo Night? |
|---|---|---|---|
| WezTerm | `configurations/wezterm.lua` (not stowed) | Built-in "Tokyo Night" scheme, `TERMINAL_BG` for the tab bar | yes |
| Windows Terminal | `configurations/windows-terminal.json` (not stowed, copy to Windows) | "Tokyo Night Custom" scheme on the Ubuntu profile | yes |
| Ghostty | `ghostty` | `theme = TokyoNight Night` | yes |
| tmux | `tmux` | `@flavor 'tokyonight-night'` loads `themes/tokyonight-night_tmux.conf`; `prefix + T` picks another | yes |
| Starship | `starship` | `palette = "tokyo-night-cyan"` in `starship.toml`; prompt symbol colors in `prompt.zsh` | yes |
| zsh | `zsh` | Autosuggestion grey, fzf `--color` in `FZF_DEFAULT_OPTS`, completion menu from `LS_COLORS` | yes |
| fzf (Ctrl-R, Ctrl-T, Alt-C, tmux pickers) | `zsh` + `tmux` | `FZF_DEFAULT_OPTS` in `.zshrc`: folke's Tokyo Night colors, pointer/marker in the tmux theme accent, `❯` prompt and pointer like the shell prompt; the tmux pickers (`project-picker.sh`, `prefix + T`) set the same symbols | yes |
| `LS_COLORS` (ls, lsd, fd, tree, zsh completion) | `vivid` + `zsh` | `vivid generate tokyonight-night` in `.zshrc`, theme in `.config/vivid/themes/` | yes |
| lsd | `lsd` | File types from `LS_COLORS`; dates, sizes, permissions from `.config/lsd/colors.yaml` (`theme: custom`) | yes |
| bat (`cat`) | `bat` | `--theme="tokyonight_night"` in `.config/bat/config`, theme in `.config/bat/themes/`; needs `bat cache --build` (done by `install.sh`) | yes |
| delta (git diff/log/show pager) | `git` | `[delta]` in `.gitconfig`: `syntax-theme = tokyonight_night` from bat's cache, added/removed line colors from folke/tokyonight.nvim `extras/delta`; falls back to `less` without delta | yes |
| difftastic (`git dft`, `dlog`, `dshow`) | `git` | No config: uses the terminal's ANSI colors, so the terminal's Tokyo Night palette | yes |
| Neovim (LazyVim) | `nvim` | `tokyonight = true` in `lua/plugins/themes.lua` | yes |
| Neovim lite | `nvim-lite` | `colorscheme tokyonight` in `after/plugin/tokyonight.lua` | yes |
| Vim | `vim` | `colorscheme tokyonight-night`, vendored in `.vim/colors/` from folke/tokyonight.nvim | yes |
| Zellij | `zellij` | `theme "tokyonight_night"` in `config.kdl`, theme in `.config/zellij/themes/` (from folke/tokyonight.nvim) | yes |
| Claude Code | `claude` | `"theme": "custom:tokyonight"`, theme in `.claude/themes/`; status line palette in `statusline.py` | yes |
| opencode | `opencode` | `tokyonight-custom` theme in `.config/opencode/themes/` | yes |
| pi | `pi` | `"theme": "tokyonight-night"` in `.pi/agent/settings.json` | yes |
| Waybar (Hyprland) | `hyprland` | Tokyo Night hex colors in `waybar/style.css` | yes |

Agents, Neovim and Vim draw their own colors: they ignore `LS_COLORS`, and tmux only passes colors through.

## License

MIT, see [LICENSE](LICENSE). Third-party files (the LazyVim starter in `stow/nvim`, color themes)
remain under their original licenses.

This is my personal config, shared as is. Feel free to copy or fork it, but I don't accept pull requests.
