# Overlap analysis: keeping one of each

Installing a large plugin collection on top of existing skills produces many tools that do the same job. This is how the overlap was resolved, so you can apply the same reasoning to your own setup. It was judged from names and descriptions, not by reading every plugin's contents, so treat it as a starting point.

## Principles
1. **Built-in beats plugin.** If Claude Code already has `/code-review`, `/simplify`, `/security-review` or plan mode, skip plugins that re-implement them.
2. **A maintained skill you already have beats a new plugin** for the same workflow.
3. **Between two plugins, keep the broader one** (covers both cases) and drop the narrower.
4. **Drop anything that fights your own conventions.** A git-flow plugin with develop/release branches conflicts with a branch-from-main + PR workflow; an auto-pushing commit plugin conflicts with "never push unasked".
5. **Always-loaded rules cost context every session.** Delete rules that duplicate an on-demand skill.

## Removed because an existing skill or built-in is better
| Area | Dropped | Kept instead |
|---|---|---|
| Review and security | code-guardian, code-review-assistant, pr-reviewer, double-check, security-guidance | code-review-and-quality, doubt-driven-development, security-and-hardening |
| Planning and thinking | plan, feature-dev, explore, discuss, ultrathink | planning-and-task-breakdown, spec-driven-development, built-in Explore |
| Git and release | git-flow, smart-commit, commit-commands, changelog-gen, changelog-writer, product-shipper | git-workflow-and-versioning, shipping-and-launch, release-manager |
| Docs | readme-generator, codebase-documenter, api-reference, adr-writer | documentation-and-adrs, doc-forge |
| Accessibility | a11y-audit, accessibility-checker | accessibility-engineering |
| Performance and ops | optimize, performance-monitor, api-benchmarker, devops-automator, monitoring-setup | performance-optimization, observability-and-instrumentation, ci-cd-and-automation |
| Frontend and design | ui-designer, frontend-developer, responsive-designer, web-dev, vision-specialist | frontend-ui-engineering, frontend-design, ui-ux-pro-max |
| Code quality | refactor-engine, complexity-reducer | code-simplification, `/simplify` |

## Removed because a sibling plugin is broader
api-architect -> openapi-expert; migration-generator -> migrate-tool; query-optimizer -> database-optimizer; seed-generator -> test-data-generator; env-sync -> env-manager; prompt-optimizer -> ai-prompt-lab; unit-test-generator -> test-writer; rapid-prototyper -> project-scaffold; backend-architect -> code-architect; bug-detective -> debug-session.

## Rules removed (duplicated by skills)
accessibility, api-design, code-review, documentation, monitoring, performance, security, testing. Kept: agents, coding-style, database, dependency-management, error-handling, git-workflow (edited to prefer merge commits or rebase over squash), naming.

## Hooks
The toolkit ships 20 hook scripts and a `hooks.json`, but Claude Code ignores `~/.claude/hooks.json`; hooks only run when wired into `settings.json`. Also, the toolkit's scripts read their input from `argv`, while Claude Code sends hook input as JSON on **stdin**, so wired as-is they do nothing. `hooks/guardrails.js` is a stdin-based rewrite of two of them. Not wired on purpose: an auto-approver for Bash (weakens permission checks) and anything that rewrites commit messages, auto-fixes lint or auto-runs tests in every repo.
