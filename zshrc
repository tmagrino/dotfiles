# Tom Magrino's Zsh configuration

# Path to Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme
ZSH_THEME="agnoster-bluewres"

# Use case-sensitive completion
CASE_SENSITIVE="true"

# Command execution timestamp in history output
HIST_STAMPS="mm/dd/yyyy"

# Plugins
plugins=(git tmux screen virtualenv mosh docker)

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# Locale (needed for UTF-8, Powerline glyphs, and Mosh)
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# Shared shell settings, PATH, EDITOR, aliases
export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
if [ -f "$DOTFILES_DIR/bash_settings.sh" ]; then
  source "$DOTFILES_DIR/bash_settings.sh"
fi

# Toolchains
[ -f "$HOME/.local/bin/env" ] && source "$HOME/.local/bin/env"
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

# fzf shell integration (Ctrl-R history, Ctrl-T files, Alt-C cd)
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

alias fabps='jps -m | grep Node | sed "s/^\([^ ]* \)\([^ ]* \)*\([^ ]*\)$/\1 \3/"'
