---
name: ui-patterns
description: Reference for interaction and motion patterns, layout principles and search box or command palette rules. Use when designing or reviewing feedback animations, sheets, toasts, page or hero layouts, visual balance, forms, checkout steps, delete flows, carousels, dialogs, or any search box, autocomplete or command palette.
---

# UI patterns

Suggestions, not requirements. The app's design system wins. A missing flourish is at most a nit; missing feedback (the user cannot tell what happened) is a real problem.

## Rules for all motion
- Motion shows cause and effect. Keep it short and never make the user wait for it.
- Respect `prefers-reduced-motion`.
- Every drag gesture also has a single tap or click alternative and a keyboard one.
- Show success only after it is confirmed, never on the tap (payments above all).

## Interaction patterns
| Element | Pattern |
|---|---|
| Bottom sheet | follows the finger, springs to a snap point with slight overshoot; page dims |
| Tooltip | grows from its arrow, so its source is clear; opens on focus too, closes on Escape, stays while hovered |
| Typing indicator | three dots rise in a wave, then the bubble opens into the message |
| Toasts | new one slides up, older ones stack behind it; announced to screen readers; one with Undo stays long enough and is reachable by keyboard |
| File drop | file lifts when grabbed, drop zone glows on hover, file settles in; also offer a file picker |
| Pay button | after confirmed payment, becomes a check; celebration is optional and brief |
| Copy button | icon becomes a check, label says "Copied", width adjusts to fit |
| Text field | a real `<label>` styled as a placeholder floats up and stays; focus line grows from the centre |
| Checkout steps | check draws in, line fills to the next step, next dot pulses once |
| Map pin | drops, bounces, squashes on impact, ripple marks the spot |
| Delete | row shrinks into the bin and the list closes the gap; offer undo |
| Photo viewer | drag down shrinks the photo, release returns it to its thumbnail; also a close button |

## Layout principles
- **Closure (peek):** when a row scrolls, let part of the next card show (about a quarter to a third), so the cut edge says there is more.
- **Figure and ground:** dim what is behind a dialog or focused panel.
- **Banner blindness:** do not style important messages like ads; put them in the content flow, near what they concern.
- **Less typing:** fill in what you already know; for addresses, ask for the postcode and offer matches.
- **Connected steps:** join the steps of a flow with a line so they read as one path with a clear next step.
- **Choice overload:** show fewer options up front, with a way to see the rest. The effect varies by context, so do not remove options users came for.

## Visual balance
Loosely after Rudolf Arnheim, *Art and Visual Perception* (1954). The numbers are rules of thumb, not his; judge by eye.
- Weight grows with size, contrast with the background, saturation and distance from the centre. Balance weight, not the number of elements.
- A small bright element can balance a grey block several times its size, so the accent colour works as a counterweight.
- It acts like a lever: twice as far from the centre needs about half the weight.
- Split the screen down the middle: if one half carries more than about 60% of the high-contrast mass, check whether it looks tipped.
- In posters, heroes and landing sections, a little more weight low down looks grounded rather than top-heavy.

In app screens, left-aligned content and side navigation are normal and not a fault. Never add decoration only to balance a layout, or weaken the main action's emphasis for symmetry.

## Search box and command palette
1. **The input is the loudest thing** on screen: large box and text (for a full palette, about 68px high with 26px text, result details near 14px), written in `rem`.
2. **Group results by what they do** (actions, pages, recents) with headers and an icon per kind.
3. **Highlight the typed letters** in every result.
4. **Lift the panel** with a soft shadow and **select the first result**, so Enter opens it. Do not preselect a destructive action.
5. **Show shortcuts where people click:** on the row, and arrows, Enter and Escape in the footer. Do not take over browser or system shortcuts such as Cmd/Ctrl+N (Cmd/Ctrl+K is the accepted exception; skip it while the user is in an editor that uses it).
6. **Motion:** Cmd/Ctrl+K opens in about 150ms, results filter as you type (debounce remote calls), arrows move the selection, Enter shows a spinner if opening takes time.

Also needed: a visible way to open it without the keyboard, an empty-results state, and combobox semantics so screen readers announce the selection.
