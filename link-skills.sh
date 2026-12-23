#!/usr/bin/env bash
# link-skills.sh – share the skills and global rules with agents other than Claude Code.
#
# Codex, Antigravity and Gemini CLI read ~/.agents/skills; Claude Code reads ~/.claude/skills.
# This links each skill in claude/skills/ into ~/.agents/skills, and the shared rules to
# ~/.codex/AGENTS.md. Called by install.sh and install-skills.sh. Safe to re-run.
#
# Left out: gstack (built per agent; use its own `./setup --host codex`) and synced/ (claude.ai skills).

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
SRC="$DOTFILES_DIR/claude/skills"
DST="$HOME/.agents/skills"

mkdir -p "$DST"

# Drop links to skills that have been removed from this repo. Only broken links into $SRC are touched.
for link in "$DST"/*; do
  if [ -L "$link" ] && [ ! -e "$link" ]; then
    case "$(readlink "$link")" in "$SRC"/*) rm "$link"; echo "  · removed stale link $link" ;; esac
  fi
done

linked=0
for skill in "$SRC"/*/; do
  name="$(basename "$skill")"
  case "$name" in gstack*|_gstack*|synced) continue ;; esac
  [ -f "$SRC/$name/SKILL.md" ] || continue
  if [ -L "$DST/$name" ]; then
    :
  elif [ -e "$DST/$name" ]; then
    echo "  ⚠ $DST/$name exists and is not a link; left alone"
    continue
  else
    ln -s "$SRC/$name" "$DST/$name"
  fi
  linked=$((linked + 1))
done
echo "  ✓ $linked skills linked in $DST"

# Codex reads global rules from ~/.codex/AGENTS.md.
if [ -d "$HOME/.codex" ]; then
  if [ -L "$HOME/.codex/AGENTS.md" ]; then
    echo "  ✓ ~/.codex/AGENTS.md already linked"
  elif [ -e "$HOME/.codex/AGENTS.md" ]; then
    echo "  ⚠ ~/.codex/AGENTS.md exists and is not a link; left alone"
  else
    ln -s "$DOTFILES_DIR/agents-shared/AGENTS.md" "$HOME/.codex/AGENTS.md"
    echo "  ✓ linked ~/.codex/AGENTS.md"
  fi
fi
