#!/usr/bin/env bash
# Installs this repo's agents, skills and hooks into ~/.claude (user scope).
# Safe to re-run: existing files are kept unless you pass --force; settings.json is backed up first.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${CLAUDE_DIR:-$HOME/.claude}"
FORCE=0; [[ "${1:-}" == "--force" ]] && FORCE=1

command -v node >/dev/null || { echo "node is required for the hooks"; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required to merge settings.json"; exit 1; }
NODE="$(command -v node)"

copy() { # copy <src> <dst>
  if [[ -e "$2" && $FORCE -eq 0 ]]; then echo "  keep   $2 (exists; use --force to overwrite)"; return; fi
  if [[ -e "$2" ]]; then
    local bak="$DEST/backups/install-$(date +%s)/$(basename "$(dirname "$2")")"
    mkdir -p "$bak"; mv "$2" "$bak/"; echo "  backup $bak/$(basename "$2")"
  fi
  mkdir -p "$(dirname "$2")"; cp -R "$1" "$2"; echo "  copied $2"
}

echo "== agents"; for f in "$HERE"/agents/*.md; do copy "$f" "$DEST/agents/$(basename "$f")"; done
echo "== skills"; for d in "$HERE"/skills/*/; do copy "${d%/}" "$DEST/skills/$(basename "$d")"; done
echo "== hooks";  for f in "$HERE"/hooks/*.js; do copy "$f" "$DEST/hooks/$(basename "$f")"; done

echo "== wiring hook into $DEST/settings.json"
[[ -f "$DEST/settings.json" ]] && cp "$DEST/settings.json" "$DEST/settings.json.bak-$(date +%s)"
python3 -I - "$DEST" "$NODE" <<'PY'
import json, os, sys
dest, node = sys.argv[1], sys.argv[2]
p = os.path.join(dest, "settings.json")
d = json.load(open(p)) if os.path.exists(p) else {}
pre = d.setdefault("hooks", {}).setdefault("PreToolUse", [])
def cmd(f): return f"{node} {os.path.join(dest, 'hooks', f)}"
for matcher, f in (("Write|Edit|Bash", "guardrails.js"),):
    if any(h.get("command") == cmd(f) for e in pre for h in e.get("hooks", [])):
        print("  already wired:", f); continue
    pre.append({"matcher": matcher, "hooks": [{"type": "command", "command": cmd(f)}]}); print("  wired:", f)
json.dump(d, open(p, "w"), indent=2)
PY

echo; echo "Done. Restart Claude Code. For plugins run: plugins/install-plugins.sh"
echo "Optional: merge rules/example-CLAUDE.md into ~/.claude/CLAUDE.md (not done automatically)."
