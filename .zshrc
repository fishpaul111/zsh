# Check for core programs
if ! command -v nvim >/dev/null 2>&1; then
  echo "nvim not found on PATH."
fi
if ! command -v fzf >/dev/null 2>&1; then
  echo "fzf not found on PATH."
fi
if ! command -v tmux >/dev/null 2>&1; then
  echo "tmux not found on PATH."
fi
if ! command -v delta >/dev/null 2>&1; then
  echo "delta not found on PATH."
fi

export EDITOR="nvim"
export PATH
# export DISPLAY=:0 # useful for some scripts

# Aliases
alias \
  \
  configzsh="\$EDITOR \$ZDOTDIR/.zshrc" \
  reloadzsh="source \$ZDOTDIR/.zshrc" \
  configtmux='$EDITOR "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"' \
  reloadtmux='tmux source-file "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"' \
  c="clear" \
  l="ls -lh --color=auto --group-directories-first" \
  ls="ls -h --color=auto --group-directories-first" \
  la="ls -lah --color=auto --group-directories-first" \
  grep="grep --color=auto" \
  cat="batcat"

# Load ZSH modules
zmodload zsh/complist
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zcompdump-$ZSH_VERSION"
autoload -U colors && colors
autoload -Uz edit-command-line && zle -N edit-command-line && bindkey "^X^E" edit-command-line

# Completion options
zstyle ":completion:*" menu select                             # tab opens cmp menu
zstyle ":completion:*" special-dirs true                       # force . and .. to show in cmp menu
zstyle ":completion:*" list-colors ${(s.:.)LS_COLORS} ma=0\;33 # colorize cmp menu
# zstyle ":completion:*" file-list true # more detailed list
zstyle ":completion:*" squeeze-slashes false # explicit disable to allow /*/ expansion

# Main options
setopt append_history inc_append_history share_history # better history
# on exit, history appends rather than overwrites; history is appended as soon as cmds executed; history shared across sessions
setopt auto_menu menu_complete    # autocmp first menu match
setopt autocd                     # type a dir to cd
setopt auto_param_slash           # when a dir is completed, add a / instead of a trailing space
setopt no_case_glob no_case_match # make cmp case insensitive
setopt globdots                   # include dotfiles
setopt extended_glob              # match ~ # ^
setopt interactive_comments       # allow comments in shell
unsetopt prompt_sp                # don't autoclean blanklines
stty stop undef                   # disable accidental ctrl s

# History options
HISTSIZE=1000000
SAVEHIST=1000000
HISTFILE="$XDG_CACHE_HOME/zsh_history" # move histfile to cache
HISTCONTROL=ignoreboth                 # consecutive duplicates & commands starting with space are not saved

# Set up FZF
if (($+commands[fzf])); then
  # Set up fzf history widget
  source <(fzf --zsh)
  bindkey "^J" history-search-forward
  bindkey "^K" history-search-backward
  bindkey "^R" fzf-history-widget
  bindkey "^P" fzf-file-widget

  if [[ -r "${XDG_DATA_HOME:-$HOME/.local/share}/fzf-git.sh/fzf-git.sh" ]]; then
    if (($+commands[delta])); then
      export FZF_GIT_PAGER="delta --paging=never"
    else
      export FZF_GIT_PAGER=cat
    fi
    # Set up fzf git hash widget
    source "${XDG_DATA_HOME:-$HOME/.local/share}/fzf-git.sh/fzf-git.sh"
    for fzf_git_keymap in emacs vicmd viins; do
      bindkey -M "$fzf_git_keymap" "^gc" fzf-git-hashes-widget
      bindkey -M "$fzf_git_keymap" "^g^c" fzf-git-hashes-widget
    done
    unset fzf_git_keymap
  fi
fi

# Use Debian/Ubuntu's batcat executable in fzf previews.
export FZF_CTRL_T_OPTS='--preview "batcat --style=numbers --color=always --line-range :500 {}"'
_fzf_comprun() {
  local command=$1
  shift
  case "$command" in
  cd) fzf --preview "ls -la --color=always {}" "$@" ;;
  export | unset | ssh) fzf "$@" ;;
  *) fzf --preview "batcat --style=numbers --color=always --line-range :500 {}" "$@" ;;
  esac
}

# Set up autosuggestions
if [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
else
  echo "zsh-autosuggestions not found. Install it with: sudo apt install zsh-autosuggestions"
fi

# Set up syntax highlighting
if [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
else
  echo "zsh-syntax-highlighting not found. Install it with: sudo apt install zsh-syntax-highlighting"
fi

# Set up prompt
setopt PROMPT_SUBST
git_prompt() {
  [[ -e .git ]] || return # only when .git exists in *current* dir
  local branch dirty
  branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
  git diff --quiet --ignore-submodules HEAD 2>/dev/null
  dirty=$([[ $? -eq 0 ]] && echo "" || echo "*")
  print -r -- "  ${branch//\%/%%}${dirty}"
}
NEWLINE=$'\n'
PROMPT="${NEWLINE}%B%F{cyan}(%/)%F{green}\$(git_prompt)%f ${NEWLINE}%F{cyan}>%f%b "
RPROMPT=$'%{\e[1A%} %F{8}[%*]%f%{\e[1B%}'
