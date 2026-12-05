# Generic "Host Independent" Shell Settings (sourced by both Bash and Zsh)

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

if [ -f "$DOTFILES_DIR/bash_colors.sh" ]; then
	# shellcheck source=bash_colors.sh
	source "$DOTFILES_DIR/bash_colors.sh"
fi

# Helper to add directories to PATH without duplicates
_path_prepend() {
	[ -d "$1" ] || return 0
	case ":$PATH:" in
	*":$1:"*) ;;
	*) export PATH="$1:$PATH" ;;
	esac
}

# Git/JJ/SVN info helpers for Bash prompt
parse_jj_status() {
	command -v jj >/dev/null 2>&1 || return 1
	local info change_id bookmarks conflict divergent is_empty flags=""
	info=$(jj --no-pager --ignore-working-copy log --no-graph -r @ -T 'change_id.shortest(4) ++ "|" ++ bookmarks.join(",") ++ "|" ++ if(conflict, "1", "0") ++ "|" ++ if(divergent, "1", "0") ++ "|" ++ if(empty, "1", "0")' 2>/dev/null) || return 1
	[ -n "$info" ] || return 1
	IFS='|' read -r change_id bookmarks conflict divergent is_empty <<<"$info"
	[ "$is_empty" = "0" ] && flags="*"
	[ "$conflict" = "1" ] && flags="${flags}!"
	[ "$divergent" = "1" ] && flags="${flags}?"
	if [ -n "$bookmarks" ]; then
		echo "[jj:${change_id}(${bookmarks})${flags}]"
	else
		echo "[jj:${change_id}${flags}]"
	fi
}

parse_git_branch() {
	local DIRTY="" STATUS branch
	STATUS=$(git status --porcelain 2>/dev/null) || return
	printf '%s\n' "$STATUS" | grep -q -e '^.M' && DIRTY="*"
	printf '%s\n' "$STATUS" | grep -q -e '^[MDA]' && DIRTY="${DIRTY}+"
	branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
	[ -n "$branch" ] && echo "[$branch$DIRTY]"
}

parse_svn_revision() {
	command -v svn >/dev/null 2>&1 || return
	local DIRTY="" REV
	REV=$(svn info 2>/dev/null | sed -n 's/^Revision: //p')
	[ -n "$REV" ] || return
	svn st 2>/dev/null | grep -q -e '^ \?[M?] ' && DIRTY='*'
	echo "[r$REV$DIRTY]"
}

parse_vcs() {
	local STATUS
	STATUS="$(parse_jj_status || true)"
	if [ -n "$STATUS" ]; then
		echo "$STATUS"
		return
	fi
	STATUS="$(parse_git_branch || true)$(parse_svn_revision || true)"
	if [ -n "$STATUS" ]; then
		echo "$STATUS"
	else
		echo "[-]"
	fi
}

# Path additions (deduplicated)
_path_prepend "$HOME/bin"
_path_prepend "$HOME/.local/bin"
_path_prepend "$HOME/.local/go/bin"
_path_prepend "$HOME/go/bin"
_path_prepend "$HOME/.cargo/bin"

# Preferred editor
export EDITOR="vim"
if command -v nvim >/dev/null 2>&1; then
	alias vim="nvim"
	export EDITOR="nvim"
fi
export VISUAL="$EDITOR"
export PAGER="less"

# Stop here for non-interactive shells
case "$-" in
*i*) ;;
*) return ;;
esac

# Bash-specific interactive settings
if [ -n "${BASH_VERSION:-}" ]; then
	# Make bash check the window size after each command
	shopt -s checkwinsize

	# Bash Prompt
	# shellcheck disable=SC2034
	PS1_ES=0
	PROMPT_COMMAND='PS1_ES=$?'
	PS1_TIME="\[$Cyan\][\@]\[$Color_Off\]"
	PS1_USER="\[$Red\]\u\[$Color_Off\]"
	PS1_HOST="\[$Blue\]\h\[$Color_Off\]"
	PS1_CWD="\[$Green\]\w\[$Color_Off\]"
	PS1_VCS="\[$Purple\]\$(parse_vcs)"
	# shellcheck disable=SC2016
	PS1_END_COLOR='$(if [[ $PS1_ES -eq 0 ]]; then echo -ne "\[$Green\]"; else echo -ne "\[$Red\]"; fi)'
	PS1_END="$PS1_END_COLOR\$\[$Color_Off\]"
	PS1="$PS1_TIME $PS1_USER@$PS1_HOST:$PS1_CWD $PS1_VCS$PS1_END "

	# Enable fzf keybindings/completion if available
	if command -v fzf >/dev/null 2>&1; then
		eval "$(fzf --bash 2>/dev/null)" || true
	fi
fi

# Useful Aliases
alias ls='ls --color=auto'
alias emacs='emacs -nw'
alias info='info --vi-keys'
alias pdb='python3 -m pdb'
alias pdb3='python3 -m pdb'
alias rm='rm -I'
alias getlast='fc -nl $((HISTCMD - 1))'
