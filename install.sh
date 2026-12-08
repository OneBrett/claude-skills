#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"

claude plugin marketplace add cursor/plugins || true
claude plugin install pstack@cursor-plugins || true

mkdir -p ~/.claude/skills ~/.claude/rules
ln -sfn "$repo/CLAUDE.md" ~/.claude/CLAUDE.md
for s in "$repo"/skills/*/; do ln -sfn "${s%/}" ~/.claude/skills/"$(basename "$s")"; done
for r in "$repo"/rules/*.md; do ln -sfn "$r" ~/.claude/rules/"$(basename "$r")"; done
echo "Linked CLAUDE.md, skills, and rules into ~/.claude"
