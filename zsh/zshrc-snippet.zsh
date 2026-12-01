# =================================
# TERMINAL KEYBINDINGS
# =================================
bindkey '^U' kill-whole-line
bindkey '^C' send-break
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line

# Esc: Xóa toàn bộ dòng đang nhập
export KEYTIMEOUT=5
bindkey '^[' kill-whole-line

# =================================
# TERMINAL COLORS & PROMPT (CLAUDE)
# =================================
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
setopt COMBINING_CHARS

export CLICOLOR=1
export LSCOLORS="ExGxBxDxCxEgEdxbxgxcxd"
alias ls='ls -G'
alias grep='grep --color=auto'

autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' %F{magenta}(%b)%f'
setopt PROMPT_SUBST

PROMPT='%F{#D97757}%n%f %F{blue}%~%f${vcs_info_msg_0_} %F{#D97757}❯%f '

# =================================
# AUTO ENGLISH LAYOUT IN TERMINAL
# =================================
_ime_enter() {
  [[ -x "$HOME/.local/bin/ime-ctrl" ]] && "$HOME/.local/bin/ime-ctrl" enter >/dev/null 2>&1 &!
}
_ime_leave() {
  [[ -x "$HOME/.local/bin/ime-ctrl" ]] && "$HOME/.local/bin/ime-ctrl" leave >/dev/null 2>&1 &!
}
_ime_lock() {
  [[ -x "$HOME/.local/bin/ime-ctrl" ]] && "$HOME/.local/bin/ime-ctrl" lock >/dev/null 2>&1 &!
}

_enable_focus_reporting() { print -n '\e[?1004h' }
_disable_focus_reporting() { print -n '\e[?1004l' }

autoload -Uz add-zsh-hook
add-zsh-hook precmd _enable_focus_reporting
add-zsh-hook preexec _disable_focus_reporting
add-zsh-hook zshexit _ime_leave

zle -N _ime_enter
zle -N _ime_leave
zle -N zle-line-init _ime_enter
zle -N zle-line-pre-redraw _ime_lock
bindkey '\e[I' _ime_enter
bindkey '\e[O' _ime_leave
