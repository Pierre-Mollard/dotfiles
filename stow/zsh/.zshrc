# 	Interactive behavior: aliases, functions, completions, key bindings, prompt, plugins

# History settings
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

setopt INC_APPEND_HISTORY        # Write to $HISTFILE immediately upon execution
unsetopt SHARE_HISTORY           # Keep Up/Down arrow local to the active pane
setopt EXTENDED_HISTORY          # Record timestamps (:start_time:elapsed;cmd)

setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first when trimming
setopt HIST_IGNORE_DUPS          # Don't record an entry if it matches the previous one
setopt HIST_IGNORE_ALL_DUPS      # Remove older duplicates when adding a new entry
setopt HIST_IGNORE_SPACE         # Don't save commands starting with a space (for secrets)
setopt HIST_FIND_NO_DUPS         # Do not display duplicates during search
setopt HIST_REDUCE_BLANKS        # Strip redundant whitespace

# Keep unknown commands (e.g. test keystrokes) out of history.
autoload -Uz add-zsh-hook
_history_command_exists() {
  local auto_cd_enabled=$options[autocd]
  emulate -L zsh
  setopt extended_glob no_nomatch
  local -a words
  local word cmd
  local assignment='^[A-Za-z_][A-Za-z0-9_]*='
  words=("${(@z)1}")

  for word in "${words[@]}"; do
    # Skip leading assignments, as in FOO=bar git status.
    [[ $word =~ $assignment ]] && continue
    # Don't evaluate expansions or try to validate subshells/comments.
    [[ $word == *'$'* || $word == *'`'* || $word == '(' || $word == '#'* ]] && return 0
    # Don't parse redirections, as in >out cmd or 2>err cmd.
    [[ $word == [0-9]#[\<\>]* ]] && return 0
    cmd=${(Q)word}
    # whence and -d don't expand a leading ~ (~/bin/tool, ~/projects).
    [[ $word == '~'* ]] && cmd=${~word}
    whence -- "$cmd" >/dev/null 2>&1 && return 0
    # AUTO_CD allows a directory name instead of a command.
    if [[ $auto_cd_enabled == on ]]; then
      [[ -d $cmd ]] && return 0
      local dir
      for dir in "${cdpath[@]}"; do
        [[ -d $dir/$cmd ]] && return 0
      done
    fi
    return 1
  done
  return 0
}
add-zsh-hook zshaddhistory _history_command_exists

# Better directory navigation (type '..' instead of 'cd ..')
setopt AUTO_CD
# No annoying beeps
setopt NO_BEEP

# Partial line unfinished (when receiving data without \n ending yet moving to another line)
# '%' char by default, here colored '⏎' with zsh escape sequence
export PROMPT_EOL_MARK='%F{8}⏎%f'

# LS_COLORS with vivid
if command -v vivid >/dev/null 2>&1; then
  export LS_COLORS="$(vivid generate tokyonight-night)"
fi


# Use one fixed palette; no generated per-prompt configuration.
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

# Bind Up/Down arrows to search history matching the current typed prefix
## Load and register the prefix-search widgets
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

## Bind Up Arrow (covers normal escape, application mode, and terminfo lookup)
[[ -n "${terminfo[kcuu1]}" ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search

## Bind Down Arrow
[[ -n "${terminfo[kcud1]}" ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search

# Edit-command-line : Ctrl-X Ctrl-E (or 'V' in vi normal mode) to enter commands with $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
bindkey -M vicmd 'V' edit-command-line

# Tab completion with interactive tab selection
zmodload zsh/complist
autoload -Uz compinit && compinit
## Enable interactive arrow-key selection in completion menus
zstyle ':completion:*' menu select
## Colorize completion lists matching file types
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
## Case-insensitive tab completion (matching lowercase to uppercase)
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char

# Force 'source' and '.' to complete normal files/directories only (othersize very long/lag on WSL)
compdef _files source .

# Vi motions
export ZVM_CURSOR_STYLE_ENABLED=false
bindkey -v
# Esc switches to Normal mode at once (50ms instead of 0.4s). Only keys that are
# both bound alone and start a longer binding wait for this, like Esc and arrows.
# Not lower: a paste arriving in pieces (ssh) gets cut at any gap longer than this
KEYTIMEOUT=5

# Bracketed paste: a paste arrives wrapped in \e[200~ ... \e[201~. If its start
# comes split (WSL/conpty, ssh), the 50ms above runs out after the Esc, which
# switches to Normal mode and then reads "[200~" and the text as vi commands.
# Catch that leftover in Normal mode: go back to Insert where the cursor was
# (Esc moved it one left, hence vi-add-next) and paste as usual
_vicmd-bracketed-paste() {
  zle vi-add-next
  zle bracketed-paste
}
zle -N _vicmd-bracketed-paste
bindkey -M vicmd '[200~' _vicmd-bracketed-paste
# Same for the end: after a 50ms gap inside a paste, zsh stops waiting for
# \e[201~ and reads it as keys. Esc goes to Normal mode on the last character and
# ~ swaps its case ("hello" becomes "hellO"). Swallow it and stay in Insert mode
_vicmd-paste-end() { zle vi-add-next }
_viins-paste-end() { : }
zle -N _vicmd-paste-end
zle -N _viins-paste-end
bindkey -M vicmd '[201~' _vicmd-paste-end
bindkey -M viins '^[[201~' _viins-paste-end

# Avoid typing lag
ZSH_AUTOSUGGEST_USE_ASYNC=1
# Check history first, fall back to completion
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# Do not suggest history commands for relative directory navigation
ZSH_AUTOSUGGEST_HISTORY_IGNORE="(cd *|cd ..*)"
# Change autosuggestion ghost text color to match Tokyo Night's dark comment gray
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#565f89"

# Source plugins depending on your OS package manager paths
if [ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    # Arch Linux paths
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    # Ubuntu/Debian/Fedora paths
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
elif [ -f "$HOME/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    # Red Hat and unsupported distros: cloned by scripts/install_external.sh
    source "$HOME/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
    source "$HOME/.local/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Clear suggestion when navigating history. Must come after sourcing
ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(up-line-or-beginning-search down-line-or-beginning-search)

# Use Ctrl+Space to accept the ghost text suggestion (doesn't conflict with Right Arrow)
bindkey '^F' autosuggest-accept

# Restore standard Emacs shortcuts for history navigation in Insert mode
bindkey '^P' up-line-or-beginning-search
bindkey '^N' down-line-or-beginning-search
bindkey '^R' history-incremental-search-backward # Ctrl+R to search history
bindkey '^A' beginning-of-line                   # Ctrl+A to go to start of line
bindkey '^E' end-of-line                         # Ctrl+E to go to end of line
bindkey '^W' backward-kill-word                  # Ctrl+W to delete previous

# Readline (bash) editing keys that vi Insert mode lacks. bash reads these
# from /etc/inputrc, zsh doesn't. emacs-*-word stops at word ends like bash
for keymap in viins vicmd; do
  bindkey -M $keymap '^[[1;5D' emacs-backward-word # Ctrl+Left
  bindkey -M $keymap '^[[1;5C' emacs-forward-word  # Ctrl+Right
  bindkey -M $keymap '^[[1;3D' emacs-backward-word # Alt+Left
  bindkey -M $keymap '^[[1;3C' emacs-forward-word  # Alt+Right
  bindkey -M $keymap '^[[H' beginning-of-line      # Home
  bindkey -M $keymap '^[OH' beginning-of-line
  bindkey -M $keymap '^[[1~' beginning-of-line     # Home inside tmux
  bindkey -M $keymap '^[[F' end-of-line            # End
  bindkey -M $keymap '^[OF' end-of-line
  bindkey -M $keymap '^[[4~' end-of-line           # End inside tmux
  bindkey -M $keymap '^[[3;5~' kill-word           # Ctrl+Delete
done
bindkey '^?' backward-delete-char # Backspace past where Insert mode started
bindkey '^H' backward-delete-char
bindkey '^U' backward-kill-line   # Ctrl+U delete to start of line
bindkey '^K' kill-line            # Ctrl+K delete to end of line
bindkey '^Y' yank                 # Ctrl+Y paste what Ctrl+U/K/W deleted
bindkey '^[b' emacs-backward-word # Alt+B
bindkey '^[f' emacs-forward-word  # Alt+F
bindkey '^[d' kill-word           # Alt+D delete next word
bindkey '^[.' insert-last-word    # Alt+. last argument of previous command
# Word motions stop at '/' like bash (zsh's default treats a path as one word)
WORDCHARS=${WORDCHARS//\/}

# Programs installed for this user, like fzf just below. Ubuntu already adds this
# folder in ~/.profile, Fedora and Red Hat don't.
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

# fzf: Ctrl+R fuzzy history, Ctrl+T insert a file path, Alt+C cd into a folder.
# After the bindings above so it replaces their Ctrl+R. fzf 0.48+ has --zsh,
# older ones (Debian/Ubuntu package) ship the same script as a file
if command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  elif [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
  fi
  # Tokyo Night colours (from folke/tokyonight's fzf extra). bg:-1 keeps the
  # terminal background, so it follows tmux's transparent mode (prefix + a).
  # Same arrows as the shell prompt: ❯ for the prompt and the current line,
  # ❱ for multi-select marks.
  # Arrow, marks and spinner use the tmux theme accent (orange in Tokyo Night),
  # read when the shell starts: a theme picked with prefix + T shows in new shells
  fzf_accent="#ff9e64"
  [[ -n $TMUX ]] && fzf_accent=$(tmux show-option -gqv @pmo_accent_primary 2>/dev/null)
  [[ -n $fzf_accent ]] || fzf_accent="#ff9e64"
  # Current-line bar: 15% of the accent mixed into the background (#1a1b26),
  # #3c2f2f for the Tokyo Night orange. Non-hex accents keep the selection blue.
  fzf_selected="#283457"
  if [[ $fzf_accent =~ '^#[0-9a-fA-F]{6}$' ]]; then
    fzf_selected=$(printf '#%02x%02x%02x' \
      $(( (0x1a * 85 + 0x${fzf_accent[2,3]} * 15 + 50) / 100 )) \
      $(( (0x1b * 85 + 0x${fzf_accent[4,5]} * 15 + 50) / 100 )) \
      $(( (0x26 * 85 + 0x${fzf_accent[6,7]} * 15 + 50) / 100 )))
  fi
  export FZF_DEFAULT_OPTS="--prompt='❯ ' --pointer='❯' --marker='❱' \
--color=bg+:$fzf_selected,bg:-1,gutter:-1,fg:#c0caf5 \
--color=hl:#2ac3de,hl+:#2ac3de,query:#c0caf5:regular,prompt:#2ac3de \
--color=pointer:$fzf_accent,marker:$fzf_accent,spinner:$fzf_accent,info:#545c7e \
--color=border:#27a1b9,scrollbar:#27a1b9,header:#ff9e64,separator:#ff9e64"
  unset fzf_accent fzf_selected
  # fd lists files faster and skips .gitignore'd ones
  if command -v fd >/dev/null 2>&1; then
    export FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
  fi
fi

# Modern CLI replacements with automatic fallbacks. Here and not in .zprofile, so
# non-login shells (`refresh`) get them too. No rg for grep: its flags differ (-E, -r...)
unalias ls grep cat cp 2>/dev/null

ls() {
  if command -v lsd >/dev/null 2>&1; then
    command lsd --color=auto "$@"
  else
    command ls --color=auto "$@"
  fi
}

cat() {
  if command -v bat >/dev/null 2>&1; then
    command bat --color=auto --paging=never "$@"
  else
    command cat "$@"
  fi
}

cp() {
  if command -v xcp >/dev/null 2>&1; then
    command xcp "$@"
  else
    command cp "$@"
  fi
}

grep() { command grep --color=auto "$@" }

alias refresh="exec zsh"
if command -v lsd >/dev/null 2>&1; then
  alias ll='lsd -la'
  alias la='lsd -a'
  alias l='lsd'
else
  alias ll='ls -alF'
  alias la='ls -A'
  alias l='ls -CF'
fi
alias gg="~/projects/dotfiles/scripts/tmux_basic_session.sh"
alias help_hyprland="~/projects/dotfiles/scripts/help_hyprland.zh"

export PATH="$PATH:/opt/nvim-linux-x86_64/bin"

# nvim when installed (after the PATH line above that may add it), else vim
if command -v nvim >/dev/null 2>&1; then
  export VISUAL=nvim
else
  export VISUAL=vim
fi
export EDITOR="$VISUAL"
export GIT_EDITOR="$VISUAL"

# Source keys (not in dotfile conf)
[[ -f ~/.zkeys ]] && source ~/.zkeys

# Init once per shell: re-running it (e.g. `refresh`) makes Starship wrap its own
# zle-keymap-select widget, which then recurses until FUNCNEST on the next Esc.
if (( ! ${+functions[starship_zle-keymap-select]} )); then
  eval "$(starship init zsh)"
fi
source "$HOME/.config/starship/prompt.zsh"

# opencode
export PATH=/home/pierre/.opencode/bin:$PATH
# Homebrew only where it is installed (not in containers or on Arch)
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
fi
export PATH="$HOME/.cargo/bin:$PATH"
