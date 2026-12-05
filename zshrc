# Tom Magrino's Zsh configuration

# Ensure user toolchains are on PATH before Oh My Zsh plugins check for binaries (e.g. jj)
[ -f "$HOME/.local/bin/env" ] && source "$HOME/.local/bin/env"
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"
[ -d "$HOME/.local/go/bin" ] && export PATH="$HOME/.local/go/bin:$HOME/go/bin:$PATH"

# Path to Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme
ZSH_THEME="agnoster-bluewres"

# Use case-sensitive completion
CASE_SENSITIVE="true"

# Command execution timestamp in history output
HIST_STAMPS="mm/dd/yyyy"

# Keep prompt fast and avoid noisy working-copy snapshots on every prompt render
zstyle ':omz:plugins:jj' ignore-working-copy yes
# Keep async git prompt working when wrapped with jj-first fallback
zstyle ':omz:alpha:lib:git' async-prompt force

# Plugins
plugins=(git jj tmux screen virtualenv mosh docker)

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

# Node.js via nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

# fzf shell integration (Ctrl-R history, Ctrl-T files, Alt-C cd)
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

alias fabps='jps -m | grep Node | sed "s/^\([^ ]* \)\([^ ]* \)*\([^ ]*\)$/\1 \3/"'
