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

# pstack marks its skills model-disabled, so agents never see them. Wrap the ones in
# pstack-model-skills.txt; rerun this script after a pstack update to repoint them.
wrapped=()
while read -r s; do
  case "$s" in ''|'#'*) ;; *) wrapped+=("$s") ;; esac
done <"$repo/pstack-model-skills.txt"
pstack="$(python3 -c 'import json,sys
d=json.load(open(sys.argv[1])); print(d["plugins"]["pstack@cursor-plugins"][0]["installPath"])' \
  "$target/plugins/installed_plugins.json" 2>/dev/null || true)"
for d in "$target"/skills/pstack-*/; do
  if [ -f "$d.generated-by-claude-skills" ]; then rm -rf "$d"; fi
done
if [ -n "$pstack" ] && [ -d "$pstack/skills" ]; then
  for s in "${wrapped[@]}"; do
    src="$pstack/skills/$s/SKILL.md"
    [ -f "$src" ] || { echo "pstack has no $s skill; skipped" >&2; continue; }
    dir="$target/skills/pstack-$s"
    mkdir -p "$dir" && touch "$dir/.generated-by-claude-skills"
    cat >"$dir/SKILL.md" <<EOF
---
name: pstack-$s
$(grep -m1 '^description:' "$src")
---

Read \`$src\` in full and follow it. It is the pstack \`$s\` skill.
Map its Cursor names with \`$pstack/docs/harness/claude-code.md\` if you have not read that file in this session.
If the path is missing, pstack was updated: read the newest \`$target/plugins/cache/cursor-plugins/pstack/*/skills/$s/SKILL.md\`.
EOF
  done
  echo "Wrapped ${#wrapped[@]} pstack skills as pstack-<name>."
else
  echo "pstack install path not found; skipped the skill wrappers." >&2
fi

echo "Linked CLAUDE.md, skills, and rules into $target. Start a new Claude Code session."
