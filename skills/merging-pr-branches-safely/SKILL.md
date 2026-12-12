---
name: merging-pr-branches-safely
description: Use when asked to merge a GitHub PR or branch into another branch via git CLI (not the GitHub UI) - checking out a target branch, running git merge, and needing to confirm no other branch's work was silently dropped.
---

# Merging PR Branches Safely

## Overview

`git merge` on a clean three-way history either merges cleanly (both sides'
changes are combined, nothing lost) or stops with explicit conflict markers.
There is no silent middle ground - if you see "Merge made by the 'ort'
strategy" with no conflict output, nothing was dropped. The risk is not the
merge itself; it's skipping the verification that confirms this, or resolving
a real conflict by blindly picking one side.

## When to Use

- User asks to "merge PR #N", "merge <branch> into <branch>", or "resolve
  conflicts and merge" via git CLI (as opposed to clicking Merge on GitHub)
- Symptoms this applies to: "merge the pr", "checkout staging and merge",
  "fix any conflicts"

## Procedure

1. **Identify the PR's branches and check GitHub's own conflict signal**
   (don't assume - ask GitHub):
   ```bash
   gh pr view <N> --repo <owner>/<repo> \
     --json headRefName,baseRefName,state,url,mergeable,mergeStateStatus
   ```
   `mergeable: "CONFLICTING"` tells you upfront to expect conflicts locally;
   `"UNKNOWN"` means GitHub hasn't computed it yet (recheck after a moment) -
   either way this is a heads-up, not a substitute for the local merge and
   verification below.

2. **Fetch both branches explicitly** (plain `git fetch origin` alone can
   leave remote-tracking refs stale for branches you haven't checked out
   recently):
   ```bash
   git fetch origin <base> <head>
   git rev-parse <base> origin/<base>   # confirm local == remote before touching anything
   ```

3. **Check out the base branch**, confirm it's up to date with origin, and
   check `git status` for uncommitted local changes. If a modified file also
   differs between the two branches being merged, the merge will surface it
   as a conflict on a dirty file - check with
   `git diff <base> <head> -- <file>` and decide whether to commit/stash it
   first. An uncommitted change to a file the merge never touches is safe to
   leave as-is.

4. **Merge:**
   ```bash
   git merge <head-branch> --no-edit
   ```
   This fast-forwards if possible, otherwise creates a merge commit - the
   normal default. If the team's convention is to always keep a merge commit
   (so the branch's history is visible even when a fast-forward was
   possible), use `--no-ff` instead; check for that convention (recent merge
   commits in `git log --oneline --merges`) rather than guessing.

5. **Verify - do not trust "no conflicts" from the summary line alone:**
   ```bash
   git status                                    # no "Unmerged paths"
   grep -rl '^<<<<<<<\|^=======$\|^>>>>>>>' --include=*.<ext> .  # no stray markers
   ```
   Then run the project's linter/build **and its test suite** on the files
   the merge touched (the merge output lists them) - lint only catches
   syntax/style issues, not behavioral breakage introduced by combining two
   histories. A clean merge, a clean lint pass, and a passing test suite are
   your evidence, not an assumption.

6. **If real conflicts occur:** open each conflicted file, resolve by
   combining both sides' intent, not by discarding one side wholesale
   (`--ours`/`--theirs` on a whole file is almost always wrong for anything
   but generated/lockfiles). Resolving is not complete until you `git add
   <file>` each resolved file and `git commit` (no message needed - git
   pre-fills the merge commit message) to close out the merge. Re-run the
   verification in step 5 after committing.

7. **Report status, don't push automatically:** state how many commits ahead
   of origin the base branch now is, and stop - pushing is a separate,
   explicit ask (see git-push caution in your own operating instructions).

## Common Mistakes

| Mistake | Why it's wrong |
|---|---|
| Assuming a stale local branch ref matches origin | `git fetch origin <branch>` (no refspec colon) updates `FETCH_HEAD`, not necessarily what you compare against later - re-run `rev-parse` to confirm before reasoning about ahead/behind |
| Trusting "Merge made by 'ort' strategy" with no follow-up check | Still grep for conflict markers, lint, and run tests on the touched files - don't skip step 5 |
| Checking lint but not the test suite after merging | Lint catches syntax/style, not behavior - two histories can combine cleanly yet still break at runtime |
| Resolving a conflict by taking one side entirely | Silently drops the other branch's work; the user will notice missing changes later. Merge intent, don't pick a winner |
| Editing conflicted files but forgetting `git add` + `git commit` | The merge stays open (`git status` shows "All conflicts fixed but you are still merging") until you commit - it isn't done until you do |
| Ignoring `mergeable: "CONFLICTING"` from `gh pr view` and being surprised locally | GitHub already told you to expect conflicts - use it as a heads-up before you even fetch |
| Pushing right after a successful merge | Merging and publishing are different levels of risk/reversibility - report and wait unless told to push |
| Getting past a failing hook or check with `--no-verify`, `gh pr merge --admin` or `continue-on-error` | The failure is still there, now on the base branch. Fix the cause |
