"""Workaround for awesome-claude-code-toolkit manifests (checked Dec 2026).

The Claude Code CLI requires plugin source and component paths to start with "./", but the toolkit's
marketplace.json and per-plugin plugin.json omit it, so `claude plugin install` fails with
'Invalid string: must start with "./"'. This rewrites the LOCAL cached copy only. A marketplace
refresh re-clones the repo and undoes it; re-run this script then. Already-installed plugins are unaffected.
"""
import glob, json, os, re

root = os.path.expanduser("~/.claude/plugins/marketplaces/claude-code-toolkit")

mp = os.path.join(root, ".claude-plugin", "marketplace.json")
text = open(mp).read()
open(mp, "w").write(re.sub(r'"source": "plugins/', '"source": "./plugins/', text))

patched = 0
for f in glob.glob(os.path.join(root, "plugins", "*", ".claude-plugin", "plugin.json")):
    d = json.load(open(f)); changed = False
    for k in ("commands", "agents", "skills"):
        if isinstance(d.get(k), list):
            v = [x if not isinstance(x, str) or x.startswith("./") else "./" + x for x in d[k]]
            if v != d[k]:
                d[k], changed = v, True
    if changed:
        json.dump(d, open(f, "w"), indent=2); patched += 1
print(f"patched marketplace.json and {patched} plugin manifests")
