# Catppuccin Mocha, adapted from the original zsh theme.
_arch_prompt() {
    local status=$? branch changes
    local reset='\[\e[0m\]' blue='\[\e[38;2;137;180;250m\]'
    local mauve='\[\e[38;2;203;166;247m\]' red='\[\e[38;2;243;139;168m\]'
    local peach='\[\e[38;2;250;179;135m\]' dim='\[\e[38;2;108;112;134m\]'
    local arrow=$mauve
    PS1="\n${blue} \[\e[1m\]\w${reset}"
    if branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null); then
        _arch_branch=$branch
        PS1+="  ${mauve} "'${_arch_branch}'
        changes=$(git --no-optional-locks status --porcelain --untracked-files=normal 2>/dev/null)
        [[ -z $changes ]] || PS1+=" ${peach}●"
    fi
    if (( status != 0 )); then
        PS1+="  ${red}✘ ${status}"
        arrow=$red
    fi
    PS1+="  ${dim}\A${reset}\n${arrow}❯${reset} "
    return "$status"
}
if [[ " ${PROMPT_COMMAND[*]-} " != *' _arch_prompt '* ]]; then
    PROMPT_COMMAND=(_arch_prompt "${PROMPT_COMMAND[@]}")
fi
if [[ -t 1 && -z ${BASH_EXECUTION_STRING:-} && ${_ARCH_BANNER_WINDOW:-} != "${ALACRITTY_WINDOW_ID:-$$}" ]] && command -v fastfetch >/dev/null; then
    export _ARCH_BANNER_WINDOW="${ALACRITTY_WINDOW_ID:-$$}"
    if (( COLUMNS >= 62 )); then
        fastfetch --logo-type file --logo "$HOME/.config/fastfetch/arch.txt" --logo-color-1 "#89b4fa"
    else
        fastfetch --logo-type file --logo "$HOME/.config/fastfetch/arch.txt" --structure none --logo-padding-left 0
    fi
fi
