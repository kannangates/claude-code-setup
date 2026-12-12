---
name: prd-html-generator
description: "Generate a Product Requirements Document as a polished, shareable single-file HTML page. Reads the current conversation's requirements, explores the real repo so every engineering claim cites a verified file path, and renders the PRD in a themeable house style (pills, badges, callouts, metric cards, flow diagrams). Use when asked to write, draft or generate a PRD, spec or feature proposal and the result should be a shareable page rather than plain markdown."
---

# /prd-html-generator

Turn the current conversation's feature/bug discussion into a PRD delivered as a single self-contained HTML file. Content comes from this session plus the actual repo; the visual style is a theme you can swap.

## 1. Establish the topic
Take the topic from `$ARGUMENTS` if given, otherwise infer it from the conversation. If it is genuinely ambiguous, ask one question before continuing. Do not invent a topic.

## 2. Ground the PRD in the real repo - never hallucinate paths or behaviour
This is the most important step. A PRD that cites wrong file paths or invented behaviour is worse than none.

- If a code knowledge graph exists (for example `graphify-out/graph.json`), query it for the relevant files, call sites and data flow first.
- Otherwise use an Explore subagent, or `grep`/`find` directly when the scope is small.
- Every claim in the "Engineering notes" section must cite a real repo-relative path and be checked against the file's actual content. If you cannot verify a claim, mark it **Unverified** or omit it. Never write a verified-looking checkmark you did not earn.

## 3. Pick the theme
Look for a project theme at `.claude/prd-theme.css` (a `:root` block of the variables below). If none exists, use this neutral default:

```css
:root {
  --accent: #4f46e5;       /* headings, links, note border */
  --accent-dark: #312e81;  /* header gradient end, h2 */
  --ink: #1f2430;
  --muted: #5f6877;
  --bg: #f7f7fb;
  --card: #ffffff;
  --line: #e4e4ec;
  --good: #147a4d;  --good-bg: #e9f6ef;
  --warn: #9a6700;  --warn-bg: #fff4dc;
  --bad:  #b3261e;  --bad-bg:  #fdecea;
  --blue: #1558b0;  --blue-bg: #eaf2ff;
}
```

Components to build (adapt, do not paste a stylesheet blindly):
- **Sticky nav**: translucent white, `backdrop-filter: blur(8px)`, anchor links to each section.
- **Header**: gradient `--accent` -> `--accent-dark`, white text, one-paragraph lead, a row of small status pills (approval status, scope, platform, date).
- **Badges**: `.p0` (bad), `.p1` (warn), `.p2` (blue), `.ok` (good) for priority tables.
- **Notes**: left-bordered callout for recommendations, decisions and audit summaries.
- **Metric cards**: bordered card with a large number and a muted caption, in a 3-column grid.
- **Grids**: 2- and 3-column, collapsing to one column under about 820px.
- **Tables**: small uppercase headers on a faint tint; row helpers `.before` (bad-bg), `.after` (good-bg), `.risk` (warn-bg).
- **Typography**: system font stack, 16px base, 1.55 line-height.

## 4. Section rhythm (omit sections that do not apply)
1. **Executive summary**: problem framing, a 3-card stat grid, a recommendation note.
2. **Current problems**: Problem / Current effect / Business impact.
3. **Proposed experience**: side-by-side scenario cards plus a happy-path step table.
4. **Requirements**: Priority badge / Requirement / Acceptance criteria, plus a Non-goals list.
5. **Success metrics**: target cards plus a tracked-events table.
6. **Engineering notes / implementation plan**: Area / verified file path / implication. Each row backed by a real lookup from step 2.
7. **Decision**: approver and date, only once a decision has actually been made.

## Writing rules
- For each decision, name at least one option considered and why it lost.
- Give numbers with both ends (from X to Y) and say how each is known (measured, read in code, assumed).
- Mark guesses as guesses. No hype words and no invented experience.
- In the requirements, cover every state a screen can enter: first run, empty, filtered to nothing, loading, failure, stale data.

## 5. Diagrams
For multi-step flows or state machines, prefer hand-built inline SVG (boxes, `<marker>` arrowheads, labels in the theme palette) over a diagramming library: it adds almost no weight and works under strict CSPs. Reach for a full diagram runtime only for genuinely complex diagrams the user asks for.

## 6. Output
Write the HTML to a file (for example `docs/prd/<slug>.html`) and, if a page-publishing tool is available in the session, publish it and return the link. Generate directly unless requirements are ambiguous; this skill exists to skip re-explaining the format every time.

## What this skill does not do
- It does not override general design-craft guidance available in the session; that still applies.
- It does not fabricate engineering evidence.
