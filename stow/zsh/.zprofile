# Login environment: PATH, environment variables, shell-independent session setup

# Add default SSH key (adjust path if needed)
ssh-add ~/.ssh/github >/dev/null 2>&1

# Load standard profile for environment variables (Flutter, C paths, etc.)
[[ -f ~/.profile ]] && source ~/.profile

# For arch linux with hyprland
if [[ -z "$WAYLAND_DISPLAY" && "$(tty)" == "/dev/tty1" ]]; then
       exec start-hyprland
fi
