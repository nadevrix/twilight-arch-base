# ~/.bashrc — Twilight Arch Base
[[ $- != *i* ]] && return

# mise (si está instalado)
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate bash)"
fi

export EDITOR=nvim
export PATH="$HOME/.local/bin:$HOME/.local/go/bin:$PATH"
export CMAKE_PREFIX_PATH="$HOME/.local${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
export PKG_CONFIG_PATH="$HOME/.local/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

# Aliases modernos con fallback seguro
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -lah --icons --git --group-directories-first'
    alias lt='eza --tree --level=2 --icons --group-directories-first'
else
    alias ls='ls --color=auto'
    alias ll='ls -lah --color=auto'
fi

if command -v bat >/dev/null 2>&1; then
    alias cat='bat --style=plain --paging=never'
fi

alias grep='grep --color=auto'
alias gs='git status -sb'
alias gl='git log --oneline -15'
alias gd='git diff'
alias v='nvim'

# Prompt (Starship si existe; fallback PS1 sobrio)
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    __git_branch() { git branch --show-current 2>/dev/null | sed 's/.*/ (&)/'; }
    PS1='\[\e[1;37m\]\w\[\e[0;34m\]$(__git_branch)\[\e[0m\] \[\e[1;34m\]❯\[\e[0m\] '
fi

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
