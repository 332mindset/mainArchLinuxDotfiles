# Kitty interactive sessions. Keep the system login shell unchanged.
[[ -o interactive ]] || return
typeset -U path PATH
path=("$HOME/.local/bin" $path)
alias ls='ls --color=auto'
alias grep='grep --color=auto'
HISTFILE=${ARCH_TEST_HISTORY:-$HOME/.zsh_history}
HISTSIZE=30000
SAVEHIST=20000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
bindkey -e
bindkey '^[[A' up-line-or-history
bindkey '^[[B' down-line-or-history
bindkey '^[[C' forward-char
bindkey '^[OC' forward-char

# Use the existing Catppuccin theme without installing a shell framework.
setopt PROMPT_SUBST
git_prompt_info() {
    local branch dirty=''
    branch=$(command git symbolic-ref -q --short HEAD 2>/dev/null || command git rev-parse --short HEAD 2>/dev/null) || return 0
    [[ -n $(command git --no-optional-locks status --porcelain 2>/dev/null) ]] && dirty=$ZSH_THEME_GIT_PROMPT_DIRTY
    print -nr -- "${ZSH_THEME_GIT_PROMPT_PREFIX}${branch//\%/%%}${dirty}${ZSH_THEME_GIT_PROMPT_SUFFIX}"
}
source "$HOME/.config/zsh/catppuccin.zsh-theme"

# Completion before widget wrappers.
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors 'di=1;34' 'ln=36' 'ex=32'
autoload -Uz compinit
compinit -i -d "$HOME/.cache/zcompdump-$ZSH_VERSION"
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="--height=45% --layout=reverse --border=rounded --color=bg:-1,fg:#e2e2e2,hl:#89b4fa,fg+:#ffffff,bg+:#353535,hl+:#cba6f7,pointer:#cba6f7,prompt:#89b4fa"
    source <(fzf --zsh)
    for _ft in /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh "$HOME/.local/share/zsh/fzf-tab/fzf-tab.plugin.zsh"; do
        [[ -r $_ft ]] || continue
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:*' use-fzf-default-opts yes
        source "$_ft"
        break
    done
    unset _ft
fi

ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

if [[ -t 1 && -z $ZSH_EXECUTION_STRING && -n $KITTY_WINDOW_ID && $KITTY_WINDOW_ID != $_FETCH_WINDOW ]] && (( $+commands[fastfetch] )); then
    export _FETCH_WINDOW=$KITTY_WINDOW_ID
    if (( COLUMNS >= 60 )); then
        fastfetch
    elif (( COLUMNS >= 46 )); then
        fastfetch --logo-width 14 --logo-height 10 --logo-padding-left 0 --logo-padding-right 1
    else
        fastfetch --logo-type none
    fi
fi

typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=green'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=green'
ZSH_HIGHLIGHT_STYLES[alias]='fg=green'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[path]='fg=blue,underline'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[default]='fg=white'
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
