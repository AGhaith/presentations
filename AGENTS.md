# Agent notes

Read [README.md](README.md) before any change. It explains how decks, the editor and autosave work. [docs/HANDOFF.md](docs/HANDOFF.md) records past decisions, their reasons, and the open items.

Top rules:

1. Run with `python3 serve.py` (http://127.0.0.1:8765). There is no build step and no dependencies; do not add any.
2. `decks/nusu.css`, `deck.js`, `kit.js` and `kit.css` are shared by all 4 decks. Put deck-specific styles and scripts inside the deck's own HTML. If you must change a shared file, check every deck.
3. After hand-editing a deck, bump `<meta name="deck-version">`. If slides were added, removed or reordered, also update the `slides:` count in `decks/list.js`, `#tot` and the `aria-label="Slide N: ..."` numbers.
4. Close any open deck tab before editing a deck file. With `serve.py` running, the editor autosaves the whole DOM over the file.
5. Never leave runtime attributes, classes or nodes in the DOM; the save writes them into the file. Use CSS keyed off `.is-active`, or the Web Animations API.
6. Author slides in 1920x1080 stage pixels, not `vw`/`vh`. Desktop and projector only.
7. Keep each file's line endings: `deck.js` and `kit.js` are CRLF, everything else is LF.
8. Design rules: NUSU tokens and fonts only, WCAG AA contrast, no sparkle or "AI" icons, loops stop in `.kit-edit`, and respect `prefers-reduced-motion`.
9. A change is not done until the README's verify script reports `ok,0` for every slide and you have screenshot-checked the changed slides.
10. Commit only when asked.
