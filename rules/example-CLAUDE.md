# Example global CLAUDE.md (~/.claude/CLAUDE.md)

Three working rules that have paid for themselves. Copy what you like; each carries its reason so you can judge it for your own team.

## No direct DOM manipulation in frontend code

Never write direct DOM manipulation in frameworked frontend code.

Prohibited: `document.getElementById` / `querySelector` / `createElement` to build or mutate UI, `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `appendChild` / `removeChild` / `replaceChild`, direct `element.style.*` writes, `classList` changes on nodes the framework owns, and `document.write`.

Instead: drive the UI through the framework (state and props, refs for imperative handles the framework gives you, CSS classes bound to state, portals for out-of-tree rendering).

**Why:** React/Vue/Svelte own the DOM. Mutating nodes underneath them desynchronises the virtual DOM from the real one, giving bugs that appear only in production builds or after a re-render (stale UI, lost event handlers, hydration mismatches, leaks). `innerHTML` with any interpolated value is also an XSS sink.

**Legitimate exceptions:** canvas/WebGL contexts and library roots reached via a ref; off-screen elements never attached to the document (an image-resizing canvas, a detached `<a>` for downloads); browser APIs with no framework equivalent (`document.title`, window/document listeners inside an effect with cleanup, `IntersectionObserver`, focus management via a ref).

**If you find existing direct DOM manipulation while working elsewhere:** surface it immediately (file, line, the call, what could break) and ask before changing it. Do not silently rewrite it as a drive-by.

## Never delete branches without approval

Never delete a git branch, local or remote, without asking first and getting an explicit yes. That includes `git branch -d/-D`, `git push origin --delete`, and `gh pr merge --delete-branch`.

**Why:** a repo's docs may say "delete branches after merge" as routine cleanup, but a standing tidy-up instruction is not standing permission to delete on autopilot. Recovery means digging through the reflog or hoping a teammate has a copy; asking costs nothing.

**One standing exception you might grant:** after a PR is merged, delete that PR's local branch and its worktree without asking. Remote branches and anything unmerged still need a yes.

**How to apply:** when a repo's convention calls for deleting a merged branch, ask each time. If the user says "just do it from now on for this repo", that is their call to make explicitly.

## Always branch from the default branch

Never commit directly to `main`. For every change, however small: `git switch main && git pull`, create a short-lived branch (`feat/...`, `fix/...`, `docs/...`, `chore/...`), commit there, `git push -u`, and open a pull request. Merge only when the user says so or does it themselves. Deploy only from the default branch after the merge.

**Why:** a review point between work in progress and what servers pull, and a history where each change is one reviewable unit.

**How to apply:** "commit and push" means commit to the current branch, push it, and open or update the PR, not push to `main`. If you find yourself on `main` with uncommitted work, move it to a branch first. Merge with a merge commit or rebase; squash only when it cannot be avoided.

## Validate before every commit and pull request

Before any `git commit` or `gh pr create`, check the change in this order:

1. **Product manager agent**: does the change do what was asked, nothing more, and repeat nothing the codebase already has?
2. **CTO agent**: review the diff for correctness, security and validation.

Fix every blocker first. Commit or open the PR only when both pass, and report both verdicts. If the diff changes afterwards, run both again.

**Why:** the author is the worst judge of their own change. One check asks "is this the right thing", the other "is it built right", and both are cheaper before a commit than after a merge.

**How to apply:** give each agent the request and the diff (or branch), not your own summary. If an agent cannot run, say so and ask before committing.
