# Third-party attributions

## awesome-claude-code-toolkit (Apache-2.0)
https://github.com/rohitg00/awesome-claude-code-toolkit - copyright its authors. Licence text: `docs/claude-code-toolkit-LICENSE.txt`.

- `hooks/guardrails.js` (secret check): the secret-detection regex patterns are taken from the toolkit's `secret-scanner.js`; the input handling, blocking logic and output are rewritten for Claude Code's stdin hook protocol.
- `hooks/guardrails.js` (push check): the idea and warnings are adapted from the toolkit's `pre-push-check.js`; rewritten to use stdin and the `permissionDecision: "ask"` output.
- `plugins/tiers/*.txt` name plugins from that collection. No plugin code is copied into this repo; `install-plugins.sh` installs them from the original repository.

## raphaelsalaja/skills (MIT)
https://github.com/raphaelsalaja/skills - several review and writing checks (scope accounting, no weakened checks, state and limit invariants, decision write-ups) were informed by its `scope`, `verify`, `invariants`, `stress`, `prose` and `ship` skills. Rewritten here; no files copied.

## EliaAlberti/ux-audit-skill (MIT)
https://github.com/EliaAlberti/ux-audit-skill - several `agents/ui-reviewer.md` checks (goal-anchored severity, journey walk, rule citations, dark patterns, strengths, screenshot input) were informed by it. Rewritten here; no files copied.

## Checks informed by other design skills
Several `agents/ui-reviewer.md` checks were informed by `impeccable`, `accessibility-engineering`, `frontend-ui-engineering`, `frontend-design` (Anthropic) and the `design-review` agent in `ui-ux-pro-max`. Rewritten here; no files copied.

## Skills by others
Authored by others and not redistributed here. Install from the original repositories and check each licence.

### addyosmani/agent-skills

https://github.com/addyosmani/agent-skills

- `accessibility-engineering`
- `api-and-interface-design`
- `browser-testing-with-devtools`
- `ci-cd-and-automation`
- `code-review-and-quality`
- `code-simplification`
- `constraint-driven-development`
- `context-engineering`
- `debugging-and-error-recovery`
- `deprecation-and-migration`
- `documentation-and-adrs`
- `doubt-driven-development`
- `frontend-ui-engineering`
- `git-workflow-and-versioning`
- `idea-refine`
- `incremental-implementation`
- `interview-me`
- `observability-and-instrumentation`
- `performance-optimization`
- `planning-and-task-breakdown`
- `security-and-hardening`
- `shipping-and-launch`
- `source-driven-development`
- `spec-driven-development`
- `test-driven-development`
- `using-agent-skills`

### microsoft/playwright-cli

https://github.com/microsoft/playwright-cli

- `playwright-cli`

### pbakaus/impeccable

https://github.com/pbakaus/impeccable

- `impeccable`

### vercel-labs/agent-skills

https://github.com/vercel-labs/agent-skills

- `vercel-react-best-practices`
- `web-design-guidelines`

### vercel-labs/skills

https://github.com/vercel-labs/skills

- `find-skills`

### woocommerce/woocommerce

https://github.com/woocommerce/woocommerce

- `woocommerce-backend-dev`
- `woocommerce-code-review`

### wordpress/agent-skills

https://github.com/wordpress/agent-skills

- `blueprint`
- `wordpress-router`
- `wp-block-development`
- `wp-block-themes`
- `wp-env`
- `wp-interactivity-api`
- `wp-patterns`
- `wp-performance`
- `wp-playground`
- `wp-plugin-development`
- `wp-rest-api`
- `wp-wpcli-and-ops`
- `wpds`
