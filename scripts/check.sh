#!/usr/bin/env bash
# Validation suite for Tom's dotfiles (static lints + sandboxed smoke tests)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.local/go/bin:$HOME/go/bin:$PATH"

FAST=0
STRICT=0
if [ "${CI:-}" = "true" ] || [ "${CI:-}" = "1" ]; then
	STRICT=1
fi

for arg in "$@"; do
	case "$arg" in
	--fast) FAST=1 ;;
	--strict) STRICT=1 ;;
	-h | --help)
		echo "Usage: $0 [--fast] [--strict]"
		exit 0
		;;
	*)
		echo "Unknown option: $arg" >&2
		exit 2
		;;
	esac
done

PASS_COUNT=0
SKIP_COUNT=0
FAIL_COUNT=0

log_pass() {
	printf '  [PASS] %s\n' "$1"
	PASS_COUNT=$((PASS_COUNT + 1))
}

log_skip() {
	printf '  [SKIP] %s (%s)\n' "$1" "$2"
	SKIP_COUNT=$((SKIP_COUNT + 1))
}

log_fail() {
	printf '  [FAIL] %s\n' "$1" >&2
	FAIL_COUNT=$((FAIL_COUNT + 1))
}

has_tool() {
	local tool="$1"
	local label="$2"
	if command -v "$tool" >/dev/null 2>&1; then
		return 0
	fi
	if [ "$STRICT" -eq 1 ]; then
		log_fail "$label (required tool '$tool' not found in strict/CI mode)"
	else
		log_skip "$label" "'$tool' not installed"
	fi
	return 1
}

# Collect all bash scripts in the repository
collect_bash_files() {
	local files=("$REPO_ROOT/bash_settings.sh" "$REPO_ROOT/bash_colors.sh")
	local f
	for f in "$REPO_ROOT"/scripts/*.sh "$REPO_ROOT"/.agents/hooks/*.sh "$REPO_ROOT"/.githooks/*; do
		[ -f "$f" ] && files+=("$f")
	done
	printf '%s\n' "${files[@]}"
}

echo "==> Running static & hygiene checks..."

# 1. Broken symlinks
broken_links=$(find "$REPO_ROOT" -maxdepth 4 \( -path "$REPO_ROOT/.git" -o -path "$REPO_ROOT/.jj" \) -prune -o -type l ! -exec test -e {} \; -print)
if [ -n "$broken_links" ]; then
	echo "$broken_links" >&2
	log_fail "Broken symlinks detected"
else
	log_pass "No broken symlinks"
fi

# 2. Hardcoded /home/<user> paths in config files
hardcoded=$(grep -rnE '/home/[a-zA-Z0-9._-]+' "$REPO_ROOT" \
	--exclude-dir=.git --exclude-dir=.jj --exclude=README.md --exclude=check.sh --exclude='*.spl' --exclude='*.sug' || true)
if [ -n "$hardcoded" ]; then
	echo "$hardcoded" >&2
	log_fail "Hardcoded /home/<user> paths found"
else
	log_pass "No hardcoded /home/<user> paths"
fi

mapfile -t BASH_FILES < <(collect_bash_files)

# 3. Bash syntax check
if bash -n "${BASH_FILES[@]}"; then
	log_pass "Bash syntax (bash -n)"
else
	log_fail "Bash syntax (bash -n)"
fi

# 4. Zsh syntax check
if has_tool zsh "Zsh syntax (zsh -n)"; then
	if zsh -n "$REPO_ROOT/zshrc" "$REPO_ROOT/agnoster-bluewres.zsh-theme"; then
		log_pass "Zsh syntax (zsh -n)"
	else
		log_fail "Zsh syntax (zsh -n)"
	fi
fi

# 5. ShellCheck
if has_tool shellcheck "ShellCheck"; then
	if (cd "$REPO_ROOT" && shellcheck -x -s bash "${BASH_FILES[@]}"); then
		log_pass "ShellCheck"
	else
		log_fail "ShellCheck"
	fi
fi

# 6. shfmt
if has_tool shfmt "shfmt formatting"; then
	if shfmt -d "${BASH_FILES[@]}"; then
		log_pass "shfmt formatting"
	else
		log_fail "shfmt formatting (run 'jj fix' or 'shfmt -w')"
	fi
fi

# 7. StyLua
if has_tool stylua "StyLua formatting"; then
	if (cd "$REPO_ROOT" && stylua --check nvim/); then
		log_pass "StyLua formatting"
	else
		log_fail "StyLua formatting (run 'jj fix' or 'stylua nvim/')"
	fi
fi

# 8. Taplo (TOML format + lint)
if has_tool taplo "Taplo TOML check"; then
	if (cd "$REPO_ROOT" && taplo fmt --check jj/config.toml .stylua.toml && taplo check jj/config.toml .stylua.toml); then
		log_pass "Taplo TOML format & lint"
	else
		log_fail "Taplo TOML format & lint (run 'jj fix' or 'taplo fmt')"
	fi
fi

# 9. Jujutsu config schema check
if has_tool jj "Jujutsu config schema"; then
	if JJ_CONFIG="$REPO_ROOT/jj/config.toml" jj --no-pager config list --user >/dev/null; then
		log_pass "Jujutsu config schema"
	else
		log_fail "Jujutsu config schema"
	fi
fi

# 10. Makefile dry-run syntax check
if make -C "$REPO_ROOT" -n install >/dev/null && make -C "$REPO_ROOT" -n clean >/dev/null; then
	log_pass "Makefile dry-run syntax"
else
	log_fail "Makefile dry-run syntax"
fi

if [ "$FAST" -eq 0 ]; then
	echo "==> Running sandboxed integration smoke tests..."

	# 11. Makefile install + idempotency + clean in isolated HOME
	TMPHOME=$(mktemp -d)
	trap 'rm -rf "$TMPHOME"' EXIT
	mkdir -p "$TMPHOME/.oh-my-zsh" "$TMPHOME/.tmux"
	touch "$TMPHOME/.tmux/.tmux.conf" "$TMPHOME/.bashrc"

	if HOME="$TMPHOME" make -C "$REPO_ROOT" install >/dev/null &&
		HOME="$TMPHOME" make -C "$REPO_ROOT" install >/dev/null; then
		missing_links=0
		for target in \
			"$TMPHOME/.zshrc" \
			"$TMPHOME/.oh-my-zsh/custom/themes/agnoster-bluewres.zsh-theme" \
			"$TMPHOME/.vimrc" \
			"$TMPHOME/.vim" \
			"$TMPHOME/.config/nvim" \
			"$TMPHOME/.config/jj/config.toml" \
			"$TMPHOME/.screenrc" \
			"$TMPHOME/.tmux.conf" \
			"$TMPHOME/.tmux.conf.local"; do
			if [ ! -e "$target" ]; then
				echo "Missing or broken symlink after make install: $target" >&2
				missing_links=1
			fi
		done
		if [ "$missing_links" -eq 0 ] && HOME="$TMPHOME" make -C "$REPO_ROOT" clean >/dev/null; then
			leftover=0
			for target in "$TMPHOME/.zshrc" "$TMPHOME/.vimrc" "$TMPHOME/.config/nvim" "$TMPHOME/.config/jj/config.toml"; do
				[ -L "$target" ] && leftover=1
			done
			if [ "$leftover" -eq 0 ]; then
				log_pass "Makefile install, idempotency, and clean"
			else
				log_fail "Makefile clean left managed symlinks behind"
			fi
		else
			log_fail "Makefile install symlink verification"
		fi
	else
		log_fail "Makefile install execution"
	fi

	# 12. Neovim Lua & headless smoke test
	if has_tool nvim "Neovim smoke test"; then
		# Offline validation: verify all Lua config & plugin spec modules parse and return valid tables
		if nvim --headless --clean -u NONE \
			-c "lua vim.opt.rtp:prepend('$REPO_ROOT/nvim'); vim.g.mapleader='-'; vim.g.maplocalleader='_'; require('config.options'); require('config.keymaps'); require('config.autocmds'); for _, f in ipairs(vim.fn.glob('$REPO_ROOT/nvim/lua/plugins/*.lua', false, true)) do local spec = assert(loadfile(f))(); assert(type(spec) == 'table', f) end" \
			+qa; then
			log_pass "Neovim offline Lua config & plugin specs"
		else
			log_fail "Neovim offline Lua config & plugin specs"
		fi

		# Full startup test when lazy.nvim is already installed locally (or forced in CI)
		if [ -d "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/lazy.nvim" ] || [ "${NVIM_FULL_TEST:-0}" = "1" ]; then
			NVIM_TMP_CFG=$(mktemp -d)
			ln -s "$REPO_ROOT/nvim" "$NVIM_TMP_CFG/nvim"
			if XDG_CONFIG_HOME="$NVIM_TMP_CFG" nvim --headless \
				-c "lua assert(vim.g.mapleader == '-', 'mapleader mismatch'); assert(vim.g.colors_name == 'tokyonight-night', 'colorscheme=' .. tostring(vim.g.colors_name)); assert(vim.v.errmsg == '', vim.v.errmsg)" \
				+qa; then
				log_pass "Neovim full headless startup"
			else
				log_fail "Neovim full headless startup"
			fi
			rm -rf "$NVIM_TMP_CFG"
		fi
	fi

	# 13. Plain Vim fallback smoke test
	if has_tool vim "Vim fallback smoke test"; then
		if vim -Nu "$REPO_ROOT/vimrc" -es -c 'q!'; then
			log_pass "Vim fallback startup"
		else
			log_fail "Vim fallback startup"
		fi
	fi

	# 14. Tmux config smoke test
	if has_tool tmux "Tmux config smoke test"; then
		TMUX_SOCK="dotfiles-test-$$"
		TMUX_CFG="$HOME/.tmux/.tmux.conf"
		if [ ! -f "$TMUX_CFG" ]; then
			TMUX_CFG="$REPO_ROOT/tmux.conf.local"
		fi
		if tmux -L "$TMUX_SOCK" -f "$TMUX_CFG" start-server \; new-session -d -s verify \; kill-server; then
			log_pass "Tmux config load"
		else
			tmux -L "$TMUX_SOCK" kill-server 2>/dev/null || true
			log_fail "Tmux config load"
		fi
	fi

	# 15. Bash startup & prompt helper smoke test
	if bash -c "set -euo pipefail; DOTFILES_DIR='$REPO_ROOT' source '$REPO_ROOT/bash_settings.sh'; cd /tmp && [ \"\$(parse_vcs)\" = '[-]' ]"; then
		log_pass "Bash settings & parse_vcs smoke test"
	else
		log_fail "Bash settings & parse_vcs smoke test"
	fi

	# 16. Zsh theme & prompt_jj smoke test
	if has_tool zsh "Zsh theme smoke test"; then
		if zsh -fc "set -e; source '$REPO_ROOT/agnoster-bluewres.zsh-theme'; cd /tmp; prompt_jj && exit 1 || true"; then
			log_pass "Zsh theme & prompt_jj smoke test"
		else
			log_fail "Zsh theme & prompt_jj smoke test"
		fi
	fi
fi

echo "==> Summary: ${PASS_COUNT} passed, ${SKIP_COUNT} skipped, ${FAIL_COUNT} failed"
[ "$FAIL_COUNT" -eq 0 ]
