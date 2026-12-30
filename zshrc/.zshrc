[ -f ~/.profile ] && source ~/.profile

# omarchy-aftertouch: current Omarchy feature layer (sourced FIRST so personal
# settings below override Omarchy defaults, and duplicates below stay disabled)
source "$HOME/omarchy-aftertouch/zsh/omarchy.zsh"

# --- Prompt --- (loaded by omarchy-zsh/shell/inits)
# eval "$(starship init zsh)"

# --- mise --- (loaded by omarchy-zsh/shell/inits)
# if command -v mise &> /dev/null; then
#   # export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$HOME/.local/share/omarchy/bin:$PATH"
#   eval "$(mise activate zsh)"
# fi

# --- fzf and zoxide integration --- (loaded by omarchy-zsh/shell/inits)
# if command -v fzf >/dev/null 2>&1; then
#   eval "$(fzf --zsh)"
# fi
#
# if command -v zoxide >/dev/null 2>&1; then
#   eval "$(zoxide init --cmd cd zsh)"
# fi

# --- Zinit Plugin Manager ---
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# --- Completion --- (loaded by omarchy-zsh/shell/zoptions)
# autoload -Uz compinit
# compinit -d ~/.zcompdump-$HOST

# --- Plugins via zinit ---
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions
zinit light Aloxaf/fzf-tab
# Stop Omarchy's precmd hook from resetting Tab away from fzf-tab on every prompt
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _omarchy-bind-tab-completion 2>/dev/null
# zsh-syntax-highlighting is loaded by omarchy-zsh/shell/zoptions
# zinit light zsh-users/zsh-syntax-highlighting

# --- History --- (HISTFILE kept as ~/.zsh_history from omarchy-zsh/shell/zoptions)
# HISTFILE=~/.histfile
HISTSIZE=32768
SAVEHIST=$HISTSIZE
HISTDUP=erase

# History behavior options
setopt APPEND_HISTORY           # append to the history file, don’t overwrite it
setopt INC_APPEND_HISTORY       # write commands to history file immediately
setopt SHARE_HISTORY            # share command history across all sessions
setopt HIST_IGNORE_ALL_DUPS     # ignore duplicate commands in history
setopt HIST_IGNORE_SPACE        # don't record commands that start with a space
setopt HIST_SAVE_NO_DUPS        # don't write duplicate entries to the history file
setopt HIST_FIND_NO_DUPS        # do not display duplicates during history search
setopt HIST_REDUCE_BLANKS       # remove extra spaces from commands

# --- Zsh Options ---
setopt autocd extendedglob nomatch

# Use Emacs-style keybindings
bindkey -e

# --- Completion styling ---
# Kept: richer matcher-list than Omarchy's default
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
# Same as omarchy-zsh/shell/zoptions
# zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
# Required by fzf-tab so Zsh's native menu select doesn't clash with it
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color "$realpath"'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color "$realpath"'
zstyle ':completion:*' mark-symlinked-directories yes
# Same as omarchy-zsh/shell/zoptions (`off`)
# zstyle ':completion:*' match-hidden-files false
zstyle -e ':completion:*:(ssh|scp|sftp|rsh|rsync):hosts' hosts 'reply=(${=${${(f)"$(cat {/etc/ssh_,~/.ssh/known_}hosts(|2)(N) /dev/null)"}%%[# ]*}//,/ })'


# --- Aliases ---
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --color=always --group-directories-first --icons=auto'
  alias ll='ls -lh'
  alias la='ls -lah'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

alias ff="fzf --preview 'bat --style=numbers --color=always {}'"

# Same as Omarchy's default/bash/aliases (Omarchy's also returns exit code 1 on error)
# if command -v zoxide &> /dev/null; then
#   alias cd="zd"
#   zd() {
#     if [ $# -eq 0 ]; then
#       builtin cd ~ && return
#     elif [ -d "$1" ]; then
#       builtin cd "$1"
#     else
#       z "$@" && printf "\U000F17A9 " && pwd || echo "Error: Directory not found"
#     fi
#   }
# fi

new_tmux () {
  session_dir=$(zoxide query --list | fzf)
  session_name=$(basename "$session_dir")

  if tmux has-session -t $session_name 2>/dev/null; then
    if [ -n "$TMUX" ]; then
      tmux switch-client -t "$session_name"
    else
      tmux attach -t "$session_name"
    fi
    notification="tmux attached to $session_name"
  else
    if [ -n "$TMUX" ]; then
      tmux new-session -d -c "$session_dir" -s "$session_name" && tmux switch-client -t "$session_name"
      notification="new tmux session INSIDE TMUX: $session_name"
    else
      tmux new-session -c "$session_dir" -s "$session_name"
      notification="new tmux session: $session_name"
    fi
  fi

  if [ -s "$session_name" ]; then
    notify-send "$notification"
  fi
}

alias tm=new_tmux

yank_path() {
  local target="${1:-.}"
  local abs

  abs=$(realpath "$target") || {
    echo "Error: '$target' does not exist." >&2
    return 1
  }

  printf "%s" "$abs" | wl-copy
}

alias yp=yank_path

# Open file/URL in default app (background) — same as Omarchy's (subshell avoids job spam)
# open() {
#   xdg-open "$@" >/dev/null 2>&1 &
# }

# --- Common navigation ---
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# --- Tools ---
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -c=auto'
alias df='df -h'
alias du='du -h'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias vim='nvim'
alias c='clear'
# Same as Omarchy's default/bash/aliases (uses `command nvim`)
# n() { if [ "$#" -eq 0 ]; then nvim .; else nvim "$@"; fi; } # Open Neovim n current dir or specific file

# --- Git ---
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

# --- Keybindings ---
# Let fzf's key-bindings.zsh (loaded via omarchy.zsh) own ^R for fuzzy history search
# bindkey '^R' history-incremental-search-backward
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region

# --- Environment Variables ---
export EDITOR="nvim"
export VISUAL="$EDITOR"
export SUDO_EDITOR="$EDITOR"
export BAT_THEME=ansi
export PAGER="less"

# --- Doom Emacs ---
export PATH="$HOME/.config/emacs/bin:$PATH"

# --- Golang ---
export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"
export PATH="$GOBIN:$PATH"

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

. "$HOME/.local/share/../bin/env"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Update terminal window/tab title to the running command (mirrors Omarchy bash PS0)
if [[ -o interactive && ${TERM:-} != "dumb" && ${TERM:-} != "linux" ]]; then
  autoload -Uz add-zsh-hook
  _omarchy_set_title() {
    local cmd="${1%%[[:space:]]*}"
    [[ -n $cmd ]] && printf '\033]2;%s\007' "${cmd##*/}"
  }
  add-zsh-hook preexec _omarchy_set_title
fi

# omarchy-aftertouch: moved to the top of this file so personal settings win
# source "/home/exploiter/omarchy-aftertouch/zsh/omarchy.zsh"

# opencode (installed via pacman at /usr/bin/opencode)
# export PATH=/home/exploiter/.opencode/bin:$PATH
