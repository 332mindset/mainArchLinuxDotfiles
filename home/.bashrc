#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

export PATH="$HOME/.local/bin:$PATH"

# Alacritty: Arch Linux startup logo and Catppuccin prompt.
if [[ -n ${ALACRITTY_WINDOW_ID:-} || $TERM == alacritty ]] && [[ -r ~/.config/alacritty/prompt.bash ]]; then
    source ~/.config/alacritty/prompt.bash
fi
