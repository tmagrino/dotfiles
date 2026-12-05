#!/usr/bin/env bash
# Antigravity PostToolUse hook: auto-format edited Lua, Bash, and TOML files
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.local/go/bin:$HOME/go/bin:$PATH"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

payload=$(cat)
path=$(printf '%s' "$payload" | jq -r '.toolCall.args.Path // ""' 2>/dev/null || true)

if [ -n "$path" ] && [ -f "$path" ]; then
	case "$path" in
	"$REPO_ROOT"/*.lua)
		command -v stylua >/dev/null 2>&1 && stylua "$path" >/dev/null 2>&1 || true
		;;
	"$REPO_ROOT"/*.sh | "$REPO_ROOT"/.githooks/*)
		command -v shfmt >/dev/null 2>&1 && shfmt -w "$path" >/dev/null 2>&1 || true
		;;
	"$REPO_ROOT"/*.toml)
		command -v taplo >/dev/null 2>&1 && taplo fmt "$path" >/dev/null 2>&1 || true
		;;
	esac
fi

printf '{}\n'
