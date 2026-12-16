#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc



# Start the desktop only after an interactive local login on the first VT.
if [[ $- == *i* && -z ${SSH_CONNECTION:-} && -z ${DISPLAY:-} && -z ${WAYLAND_DISPLAY:-} &&
      -z ${HYPRLAND_INSTANCE_SIGNATURE:-} && $(tty) == /dev/tty1 && -x /usr/bin/start-hyprland ]]; then
    exec /usr/bin/start-hyprland
fi
