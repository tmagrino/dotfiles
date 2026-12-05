#!/usr/bin/env bash
# Antigravity PreToolUse hook: gate git/jj pushes on scripts/check.sh
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.local/go/bin:$HOME/go/bin:$PATH"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

payload=$(cat)
cmd=$(printf '%s' "$payload" | jq -r '.toolCall.args.CommandLine // ""' 2>/dev/null || true)

if grep -qE '(^|[;&|[:space:]])(git[[:space:]]+push|jj[[:space:]]+git[[:space:]]+push)([[:space:]]|$)' <<<"$cmd"; then
	if output=$("$REPO_ROOT/scripts/check.sh" 2>&1); then
		printf '{"decision":"allow"}\n'
	else
		reason=$(printf 'Dotfiles validation failed before push:\n%s' "$output")
		jq -n --arg reason "$reason" '{decision: "deny", reason: $reason}'
	fi
else
	printf '{"decision":"allow"}\n'
fi
