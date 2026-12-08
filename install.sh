#!/usr/bin/env bash
# Links this repo's CLAUDE.md, skills, and rules into ~/.claude. Safe to run again.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
target="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

command -v claude >/dev/null || { echo "Install Claude Code first: https://claude.com/claude-code" >&2; exit 1; }

claude plugin marketplace add cursor/plugins >/dev/null 2>&1 || true
claude plugin install pstack@cursor-plugins >/dev/null 2>&1 || true

# Keep a user's own file instead of overwriting it.
link() {
  local src="$1" dest="$2"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
    echo "Backed up $dest"
  fi
  ln -sfn "$src" "$dest"
}

mkdir -p "$target/skills" "$target/rules"
link "$repo/CLAUDE.md" "$target/CLAUDE.md"
for s in "$repo"/skills/*/; do link "${s%/}" "$target/skills/$(basename "$s")"; done
for r in "$repo"/rules/*.md; do link "$r" "$target/rules/$(basename "$r")"; done
echo "Linked CLAUDE.md, skills, and rules into $target. Start a new Claude Code session."
