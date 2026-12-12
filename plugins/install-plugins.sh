#!/usr/bin/env bash
# Usage: install-plugins.sh [tier ...]      (default: core)   tiers: see plugins/tiers/*.txt
# Registers the awesome-claude-code-toolkit marketplace, patches its manifests for the current plugin
# format, and installs the chosen tiers at user scope. Read docs/overlap-analysis.md first.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; MP="claude-code-toolkit"
tiers=("$@"); [[ ${#tiers[@]} -eq 0 ]] && tiers=(core)
for t in "${tiers[@]}"; do [[ -f "$HERE/tiers/$t.txt" ]] || { echo "unknown tier: $t (have: $(ls "$HERE/tiers" | sed 's/\.txt//' | tr '\n' ' '))"; exit 1; }; done

claude plugin marketplace add rohitg00/awesome-claude-code-toolkit --scope user || true
python3 -I "$HERE/patch-toolkit-manifests.py"

ok=0; bad=()
for t in "${tiers[@]}"; do
  while read -r p; do
    [[ -z "$p" ]] && continue
    if claude plugin install "$p@$MP" --scope user >/dev/null 2>&1; then ok=$((ok+1)); else bad+=("$p"); fi
  done < "$HERE/tiers/$t.txt"
done
echo "tiers=${tiers[*]} installed=$ok failed=${bad[*]:-none}"
