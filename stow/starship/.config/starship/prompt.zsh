# Inside a container the container name replaces the hostname: starship.toml
# hides $hostname whenever this variable is set (to anything, even empty).
# Both variables are recomputed in every new shell and never trusted from the
# parent environment, so they describe this machine even after ssh, inside a
# container, or in a tmux pane whose server started somewhere else.
if [[ -e /.dockerenv || -e /run/.containerenv || -e /run/host/container-manager \
      || -n ${container:-} ]]; then
  export DOTFILES_IN_CONTAINER=1
else
  unset DOTFILES_IN_CONTAINER
fi

# OS version for the prompt, read once here instead of on every prompt.
unset DOTFILES_OS_VERSION
() {
  local line
  [[ -r /etc/os-release ]] || return
  for line in "${(@f)$(</etc/os-release)}"; do
    if [[ $line == VERSION_ID=* ]]; then
      line=${line#VERSION_ID=}
      line=${line//[\"\']/}
      [[ -n $line ]] && export DOTFILES_OS_VERSION=$line
      return
    fi
  done
}

# Render with the current terminal width on every prompt expansion, including
# resizes. No generated configs, width thresholds, or right-hand prompt.
_dotfiles_starship_prompt() {
  local keymap=$1 region=$2 editor_state=$3
  local rendered first_line probe profile
  local -i available_width=${COLUMNS:-80}
  (( available_width > 0 )) || available_width=80
  # Prompt-length tests otherwise count the column after wrapping, rather than
  # the full line. This is local to the prompt's command-substitution process.
  local COLUMNS=1000000
  local -a args
  args=(
    --terminal-width="$available_width"
    --keymap="$keymap"
    --status="${STARSHIP_CMD_STATUS:-0}"
    --pipestatus="${STARSHIP_PIPE_STATUS[*]:-}"
    --cmd-duration="${STARSHIP_DURATION:-}"
    --jobs="${STARSHIP_JOBS_COUNT:-0}"
  )

  # The symbol and the command being typed share the line: the prompt may use
  # the width minus room kept free for input (two thirds of the width, or
  # DOTFILES_PROMPT_INPUT_ROOM columns). When no profile fits, only the
  # symbol is shown.
  local -i input_room=${DOTFILES_PROMPT_INPUT_ROOM:-$(( available_width * 2 / 3 ))}
  local -i prompt_width=$(( available_width - input_room ))
  (( prompt_width > 0 )) || prompt_width=1
  local fitted=
  for profile in full no_git no_os directory; do
    if [[ $profile == full ]]; then
      rendered=$(command starship prompt "${args[@]}")
    else
      rendered=$(command starship prompt "${args[@]}" --profile="$profile")
    fi
    first_line=${rendered%%$'\n'*}
    # Starship emits zsh's nonprinting delimiters. Prompt expansion therefore
    # measures terminal cells, not ANSI bytes (including wide Unicode paths).
    probe="${first_line} ❯ %${prompt_width}(l.overflows.fits)"
    if [[ ${(%)probe} == *fits ]]; then
      fitted=1
      break
    fi
  done
  (( fitted )) || rendered=

  local symbol='❯' colour='#9ece6a'
  if (( region )); then
    symbol='❮' colour='#bb9af7'
  elif [[ $editor_state == *overwrite* ]]; then
    symbol='❮' colour='#737aa2'
  elif [[ $keymap == vicmd ]]; then
    symbol='❮' colour='#e0af68'
  fi
  if (( ${STARSHIP_CMD_STATUS:-0} != 0 )); then
    colour='#f7768e'
  fi
  # Starship's format has no $character: append the symbol on the same line.
  [[ -n $rendered ]] && print -rn -- "$rendered "
  print -rn -- "%B%F{$colour}$symbol%f%b "
}

# Expands inside Starship's existing promptsubst context. Pass ZLE parameters
# explicitly because they are not all available inside command substitutions.
PROMPT='$(_dotfiles_starship_prompt "${KEYMAP:-viins}" "${REGION_ACTIVE:-0}" "${ZLE_STATE:-}")'
RPROMPT=''

# Visual selection and overwrite do not necessarily change KEYMAP, so the
# regular Starship keymap-select hook alone is insufficient.
_dotfiles_starship_mode_redraw() {
  local mode="${KEYMAP:-viins}:${REGION_ACTIVE:-0}:${ZLE_STATE:-}"
  if [[ $mode != ${_DOTFILES_STARSHIP_MODE:-} ]]; then
    typeset -g _DOTFILES_STARSHIP_MODE=$mode
    zle reset-prompt
  fi
}
autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw _dotfiles_starship_mode_redraw

TRAPWINCH() {
  if zle; then
    zle reset-prompt
  fi
  return 0
}
