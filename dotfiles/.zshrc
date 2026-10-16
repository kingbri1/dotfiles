# Set umask to secure for compinit
OLD_UMASK=$(umask)
umask 022

eval "$($HOME/.local/bin/mise activate zsh)" # added by https://mise.run/zsh

# Antidote
source $HOME/.antidote/antidote.zsh

# Completion
autoload -Uz compinit && compinit

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# Aliases
alias ls='ls --color'
zedit() {
    local target="${1:-$PWD}"
    local cwd

    if [[ -d "$target" ]]; then
        target="$(cd "$target" && pwd)"
        cwd="$target"
    else
        local dir="${target:h}"
        local file="${target:t}"

        dir="$(cd "$dir" && pwd)" || return 1
        target="$dir/$file"
        cwd="$dir"
    fi

    ZELLIJ_EDITOR_TARGET="$target" \
    ZELLIJ_EDITOR_CWD="$cwd" \
    zellij --layout editor
}

# Shell integrations
eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"

# Starship
eval "$(starship init zsh)"

# Load antidote
antidote load

# Transient prompt config
TRANSIENT_PROMPT_TRANSIENT_PROMPT='$(starship module character)'

# Keybindings
bindkey '^f' autosuggest-accept

# Auto-start zellij only in SSH shells
if [[ -o interactive ]] \
    && [[ -n "$SSH_TTY" ]] \
    && [[ -z "$ZELLIJ" ]] \
    && [[ -z "$NO_ZELLIJ" ]] \
    && command -v zellij >/dev/null 2>&1; then
    zellij
fi

umask $OLD_UMASK
unset OLD_UMASK
