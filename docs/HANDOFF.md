# Handoff from Claude Code

Condensed history of the Claude Code sessions that built this repo (2026-10-21 to 2026-10-24), for whoever picks it up next. How the code works is in [../README.md](../README.md); this file covers why things are the way they are and what is still open.

## The project in one paragraph

HTML slide decks for the NUSU (Nile University Student Union) backend course, one deck per session, plus a menu (`index.html`) and an in-browser editor (`decks/kit.js`) that saves edits straight into the deck files through `serve.py`. The owner presents from a laptop to a projector, using the keyboard only, and edits the slides visually in edit mode rather than in code.

## Decisions (and why)

Branding and look
- The decks use NUSU branding and its palette (#000000 #0F3056 #0F548D #018BCE), deepened into a dark projector stage. Contrast must pass WCAG AA; the owner asked for darker backgrounds whenever contrast was weak.
- No background grid. The owner wants a lot of motion, including ambient movement on a slide after it has appeared (the drifting aurora, typing code, drawn diagrams, rows lighting up, floating cards).
- Highlighted query results use a dark green (`#0a371f`, chosen for contrast), not the table's panel colour.
- The menu is deliberately **not** NUSU-branded. It uses its own grey/black/green/white scheme (Schibsted Grotesk), and the editor UI (`kit.css`) shares that scheme.
- Desktop and projector only. There is no mobile layout.
- No sparkle or "AI magic" icons anywhere.

Architecture
- **Fixed 1920x1080 stage.** Every slide is built at 1920x1080 and scaled to fit the window. It replaced an earlier layout that stretched with the window, which caused overflow at some sizes, `vw`-based positions that shifted between screens, and edit-mode coordinate bugs. Codex did the migration from Claude's brief; Claude then widened the content to 1580px and enlarged the type (h1 132, h2 84, body 28, code 22).
- **`serve.py` from day one.** Opening decks as `file://` caused save dialogs, cached-CSS confusion and broken previews. With the server running, autosave PUTs the whole page back into the deck file. Ctrl+S saves into the current file and never opens a dialog.
- **The edit model is whole-slide snapshots** with 200-step undo/redo, mirrored to localStorage under a key that includes the deck version. An earlier model stored per-element deltas, which broke as soon as slides could be added or reordered.
- **Shared files:** `nusu.css` (theme and blocks), `deck.js` (navigation and stage), `kit.js`/`kit.css` (editor). Deck-specific tweaks live in each deck's own `<style>`.
- **Back always leads to the menu.** Opened from the menu, plain history does that. Opened any other way, one guard history entry is added once. An earlier version added an entry on every load, and quick Back/Forward then landed on stale copies and froze the deck.
- **Fonts are self-hosted** in `decks/fonts/`, so the decks work offline at a venue with no internet.
- **Looping animations run only on the shown slide.** CSS loops are scoped to `.is-active`, and `show()` pauses SVG SMIL animations on hidden slides. Measured performance was already smooth, at about 14ms per frame; this change only stops wasted work.

Editor features the owner asked for, all built
- Present (P, full screen) and edit (E) modes, plus M to return to the menu.
- Select by click, Shift-click or box-drag. Move with snapping guides that also show pixel gaps and snap to equal spacing (Ctrl moves freely). Corner handles scale, side handles set the width. Double-click edits text. Delete removes the selection.
- Text boxes (T), duplicate (Ctrl+D), undo and redo.
- Slide overview (O), and a slide strip along the bottom in edit mode for reordering (drag), duplicating and deleting slides. Strip drag-and-drop was fixed by excluding `.kit-strip` from the editor's pointerdown handler.
- Play animations (A), which replays the current slide's entrance once, because edit mode freezes animations.
- An autosave status icon (saved, saving, error).
- The owner asked to keep editing to moving things and editing text. Bigger changes are made in code on request.

Content decisions
- **GitHub & Databases** (18 slides): Git commands are grouped as Start (init, clone, .gitignore), Save (status, diff, add, commit, log), Branch and stash, and Sync (fetch, pull, rebase, push). Then merge conflicts, then GitHub (fork, clone, push, PR, issues, pull), then "before databases" (CSV files), SQL CRUD, GROUP BY, relations with keys, SQL vs NoSQL, and working together. JOIN was removed at the owner's request.
- **APIs & ASP.NET Core** (13 slides): uses Scalar, not Swagger or OpenAPI. It gives an overview of API types (GraphQL, gRPC) first, then REST, then REST in depth.
- **Slide motion in github-databases.html:** the owner rejected a flashy "light beam" wipe as too much. The current style is subtle: a quiet fade between slides, headings that "surface" (clip-rise while their tracking settles), panels that "unfold", and blocks that "settle". Reuse it if the other decks get polished.


## What changed, in order

1. The first deck (GitHub & Databases, 8 slides) was built as one browser page with keyboard navigation, then given NUSU branding, a darker palette, more motion and a green highlight for query results.
2. The menu and the present/edit toolkit were built and then grown feature by feature (selection, resize, guides, overview, strip, add/duplicate, play animations).
3. Three more decks were built on the same system: APIs & ASP.NET Core, OOP & Interfaces, EF Core & Clean Architecture.
4. Autosave, the in-place Ctrl+S save and `serve.py` were added.
5. Back/Forward freezing was fixed by rewriting the history guard.
6. The decks moved to the fixed 1920x1080 stage, and git was initialised.
7. GitHub & Databases grew to 18 slides (Git commands, conflicts, forks and PRs, before-databases, SQL, relations), and JOIN was removed.
8. The entrance choreography was redone, a full visual check found no bugs, and README.md and AGENTS.md were written.
9. The first commit was pushed to the new private repo.
10. Fonts were self-hosted and hidden-slide loops stopped, in commit `b3b3a40`.

## Open items

- User update (2026-10-29): replaced Grouping & Sorting with Aggregate Functions (COUNT, SUM, AVG, MIN, MAX); removed Working Together and the former slide 25 SQL follow-along. First deck now has 27 slides, with challenge/submission/recap/thank-you numbered 24–27. Recap reflects aggregate functions.

- User update (2026-10-29): challenge slide states the member criteria as the task question and requires one row containing the count 67. Removed solution hints and record-list instructions. Pairs show and explain their query; the first verified correct query wins, followed by PR submission.

- User correction (2026-10-29): the database kit must contain only one table, public.users. Keep only schema/seed SQL plus brief instructions. Pair access, private practice schemas, follow-along SQL, separate task files, password templates and instructor scripts were removed. Pairs are an activity format, not database accounts. Deck references to private practice tables were removed; shared-data demos use rollback.

- Added 2026-10-28: first deck now has 29 slides, including WHERE/AND/OR before the paired 67-row challenge and an animated NUSU thank-you closer. PostgreSQL assets in workshop/postgresql target a hosted, dedicated database. Shared challenge data is read-only; each pair has private CRUD tables. Exact 67-record answer and validator stay instructor-only. Hosted import is still a user setup step.

- Workshop flow (2026-10-28): teach Git/GitHub through a live follow-along, with no early PR assignment. Slide 15 is a catch-up checkpoint, then a break. Database examples are also instructor-led; the only independent task is the final SQL submission through a PR.

- Command preference (2026-10-28): keep Git examples straightforward, with plain init/log/stash, separate branch creation and checkout, and explicit push/pull destinations. Avoid extra flag variants. Stash and rebase remain requested topics.

- Added 2026-10-28: a Technical Committee / Session 00 opener precedes the topic title, recreated as editable HTML text and the existing inline NUSU SVG. It uses the deck’s aurora, staggered entrances and a gentle mark drift that stops in edit mode.

- Resolved 2026-10-28: the first deck is now 26 slides, teaching local Git before GitHub. Merge precedes conflicts; stash and rebase remain. Guided PR practice precedes the break; database practice ends with SQL submissions through PRs. Labels and menu counts match the new order.
- Resolved 2026-10-28: sync commands no longer wrap; rebase has its own comparison slide. SQL/NoSQL, .gitignore, file-storage limitations and configured CI explanations were corrected. Query rows keep readable contrast throughout animation.
- A period right after an inline `code` chip looks detached. That is the chip padding in shared `nusu.css`; fixing it there affects all decks.
- The other three decks still use the shared entrance (rise plus blur) and the shared slide transition, not the newer choreography from github-databases.
- Ideas from the "start again" review that were not built: one automated check script that loads every deck at a few sizes and fails on overflow, wide code, missing fonts or console errors (the README has a manual console version); and reveal.js as a possible presenting base (rejected for now, because a custom editor on top of it is harder).
- `.claude/launch.json` (a server config for Claude's browser preview) is untracked on purpose. Do not commit it.

## Not part of this repo

One of the Claude sessions stored under this project actually worked on a different repo: **localspotify** (`D:\Side Projects\localspotify`), a Flutter music app with a Python downloader. Nothing from that session belongs here.
