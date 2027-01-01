# claude-code-setup

A portable Claude Code setup: reusable agents, skills, safety hooks, working rules, and a curated, de-duplicated plugin list. Everything here is general-purpose; nothing is tied to one company or codebase.

## What's inside

| Path | What it is |
|---|---|
| `agents/cto.md` | Skeptical reviewer with two modes: audit a PRD against the real code and data, or review a PR **and re-run its validation** (do the new tests fail on the old code? what claims are unverified?) before giving a merge verdict. Read-only by design. |
| `agents/product-manager.md` | Turns a request into a grounded PRD: problem, testable requirements, edge cases, open questions. Runs an overlap check against the existing code first, then hands off to `cto`. |
| `agents/ui-reviewer.md` | Reviews a running app or frontend change at phone and desktop widths: states, accessibility, consistency, copy. Uses the `frontend-design` plugin and other design skills if installed. Also reviews screenshots, audits design tokens and CSS units, and checks a list of house rules. Judges findings against the user's goal; ideas adapted from [ux-audit-skill](https://github.com/EliaAlberti/ux-audit-skill) (MIT). Does not edit code. |
| `skills/ui-patterns/` | Interaction and motion patterns, layout principles, and rules for search boxes and command palettes. Used by `ui-reviewer`. |
| `skills/prd-html-generator/` | Turns a conversation into a shareable single-file HTML PRD. Every engineering claim must cite a verified file path. Themeable via `.claude/prd-theme.css`. |
| `skills/architecture-audit/` | Phased audit of one or two codebases: discovery, diagrams, gap analysis, target architecture, strangler-fig migration roadmap. |
| `skills/merging-pr-branches-safely/` | Merge a PR or branch via the git CLI and prove no other branch's work was silently dropped. |
| `hooks/guardrails.js` | PreToolUse hook: blocks writes that contain keys, tokens, private keys or credentialed database URLs, and asks before force pushes or pushes that mention `main`/`master`. |
| `rules/example-CLAUDE.md` | Three global rules with their reasons: no direct DOM manipulation, never delete branches unasked, always branch from main and open a PR. |
| `plugins/` | Installer for a curated, tiered plugin list, plus a fix for a manifest-format bug in a popular plugin collection. |
| `docs/overlap-analysis.md` | How overlapping plugins, skills, rules and hooks were resolved, and the principles to repeat it. |
| `THIRD_PARTY.md` | Attributions, plus links to skills written by others (not redistributed). |

## Install

```bash
git clone https://github.com/kannangates/claude-code-setup.git && cd claude-code-setup
./install.sh            # agents, skills, hooks -> ~/.claude (existing files kept; --force to overwrite)
./plugins/install-plugins.sh   # optional: core tier only
./plugins/install-plugins.sh core cloud   # or pick tiers
```

`install.sh` backs up `~/.claude/settings.json` before wiring the hook, and is safe to re-run. It needs `node` and `python3`. Restart Claude Code afterwards. Everything installs at user scope, so it applies to whichever account you sign in with on that machine.

| Tier | For |
|---|---|
| `core` (20) | debugging, tests, dependencies, docs, OpenAPI, database, Docker, CI, releases, PRs |
| `cloud` (9) | AWS, Azure, GCP, Terraform, Kubernetes, deployment |
| `mobile` (5) | Android, iOS, Flutter, React Native, desktop |
| `data-ml` (8) | prompts, embeddings, experiments, RAG, MCP, n8n, Python |
| `quality` (22) | API/load/visual testing, profiling, accessibility, cleanup, compliance |
| `misc` (12) | analytics, content, project management, sales |

Rules are not applied automatically; merge `rules/example-CLAUDE.md` into your own `~/.claude/CLAUDE.md` selectively.

## Things worth knowing

- **Hooks read stdin.** Claude Code sends hook input as JSON on stdin and only runs hooks wired into `settings.json`. Scripts that read `argv` or rely on a `hooks.json` file silently do nothing.
- **Pre-write secret scanning must look at the incoming content**, not the file on disk (which is the old version, or missing).
- **More plugins is not better.** Every plugin adds agents and commands to every session. See `docs/overlap-analysis.md`.
- **Check before you pipe to bash.** Read an installer before running it; several popular ones also overwrite global rules and hooks.

## Connectors and MCP servers

Claude.ai connectors (Drive, Docs, Sheets, Calendar, Gmail, design tools, store admin, analytics) are tied to **your account**, not to files in `~/.claude`. They cannot be exported or shared as config, and their IDs and tokens are private, so none are included here.

What you can share is the approach:

- **Prefer a dedicated connector over browser automation.** API-backed tools are faster and more precise. Fall back to a browser tool only when no connector exists for the site.
- **Read-only first.** For anything touching production data (databases, ad accounts, stores) connect a read-only credential and let the agent ask for writes explicitly.
- **Keep credentials out of the repo.** Use each tool's own OAuth flow; never commit tokens, `.mcp.json` with secrets, or `settings.local.json`.
- **Project-level MCP config** belongs in the project's `.mcp.json` with `${ENV_VAR}` placeholders, never literal keys.
- **Re-authorise per machine.** Connectors follow your account across devices; plugins, skills and hooks (this repo) follow the machine, so run `install.sh` on each.

## Credits and licence

Original material is MIT licensed (see `LICENSE`). The hook patterns and plugin list build on [awesome-claude-code-toolkit](https://github.com/rohitg00/awesome-claude-code-toolkit) (Apache-2.0); see `THIRD_PARTY.md`. Third-party skills are credited there and are not included.

## Author

[Kanna Perumal C](https://www.linkedin.com/in/kannaperumal)
