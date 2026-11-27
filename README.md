# Presentations

HTML slide decks for the NUSU (Nile University Student Union) workshop series, plus an in-browser editor that saves straight back into each deck file. No build step, no framework, no dependencies beyond Python 3 and a modern Chromium browser. Fonts are self-hosted, so everything works offline.

## Run it

```bash
python3 serve.py
```

Opens http://127.0.0.1:8765/ (the deck menu). On Windows, `start.bat` does the same. If the port is already taken, `serve.py` assumes an earlier copy is running and just opens the browser.

Opening the HTML files directly (`file://`) also works for presenting, but the editor can then only save through the browser's file picker or a download.

## Share a presentation

Open a deck through `python3 serve.py`, then click **Export HTML** in the floating toolbar or the edit sidebar. Send the downloaded `*-presentation.html` file; the recipient opens it directly in a browser, without a server or internet connection.

Export includes the current slides (including edits), embedded styles, fonts, images and slide scripts. The editor and autosave script is removed. Arrow keys, Home/End and animations still work; **F** or **P** toggles full screen. Export does not replace the editable source file.

Keep the local server running until the download finishes. If export fails, open the deck through `start.bat` and try again. A shareable web link requires hosting the exported file separately.

## Files

```
index.html            Deck menu. Reads decks/list.js and shows a live 1920x1080 preview of each deck.
serve.py              Local server (127.0.0.1 only). Serves files with no-store caching and accepts
                      PUT for existing decks/*.html only, written atomically (tmp file + os.replace).
start.bat             Windows launcher for serve.py.
decks/
  list.js             window.DECKS: one entry per deck (file, title, session, about, slides, date).
  deck.js             Shared navigation: stage scaling, show(n), keyboard nav, fitCode().
  kit.js              Shared present/edit toolkit (editor, overview, slide strip, autosave).
  kit.css             Styles for the toolkit UI only (everything prefixed .kit-).
  nusu.css            Shared NUSU theme: tokens, slide layout, every reusable block and animation.
  nusu-logo.svg       Logo used by .logo-lockup.
  fonts/              Self-hosted woff2 (latin + latin-ext) and fonts.css: Anton, Poppins, JetBrains Mono
                      (decks), Schibsted Grotesk (menu and editor UI). Loaded by every deck, index.html and kit.css.
  git-github.html           Week 1 · Session 1, 16 slides
  databases.html            Week 1 · Session 2, 18 slides
  apis-aspnet.html          Week 1 · Session 3, 13 slides
  oop-interfaces.html       Week 2 · Session 1, 8 slides
  efcore-architecture.html  Week 2 · Session 2, 8 slides
```

## How a deck works

### The stage

Every slide is authored at a fixed **1920x1080** size inside `<div class="stage">`. `fitStage()` in `deck.js` scales the stage to the window (or, in edit mode, to the area left free by the editor, via `window.stageArea()` set in `kit.js`). Author everything in stage pixels (`nusu.css` uses `28px` body text, `84px` h2, `132px` h1); never use `vw`/`vh` for slide content.

### Page skeleton (keep this exact order)

```html
<head>
  <meta name="deck-version" content="N">          <!-- bump on every source change, see below -->
  <link rel="stylesheet" href="fonts/fonts.css"> <!-- never link Google Fonts: decks must work offline -->
  <link rel="stylesheet" href="nusu.css">
  <link rel="stylesheet" href="kit.css">
  <script src="kit.js" defer></script>
  <style> /* deck-local styles only */ </style>
</head>
<body>
<div class="aurora" id="aurora" aria-hidden="true"><i></i><i></i><i></i></div>
<div class="stage">
  <section class="slide" aria-label="Slide 1: Title"><div class="wrap"> ... </div></section>
  ...
  <div class="brand" aria-hidden="true">...</div>
  <div class="counter" aria-live="polite"><b id="cur">01</b> / <span id="tot">18</span></div>
  <div class="progress" id="bar"></div>
</div>
<script src="deck.js"></script>
</body>
```

`deck.js` needs `#cur`, `#tot`, `#bar` and `#aurora`. `kit.js` treats `aria-hidden="true"` children of `body` or `.stage` (aurora, brand) as decor: they are copied into thumbnails and kept on save.

### deck.js

- `show(n)`: 0-based. Toggles `.is-active` on the current slide and `.is-past` on earlier ones, updates the counter, progress bar, aurora and URL hash. The hash is read **only on load**; setting `location.hash` later does not navigate, so call `show(n)`.
- Keys: arrows, PageUp/PageDown, Space, Enter, Backspace, Home, End.
- `fitCode()`: shrinks the font of any `pre` whose code is wider than its panel. It runs on font load and resize. The editor strips the inline font-size it sets before saving.
- `show`, `fitStage` and `fitCode` are globals; `kit.js` calls them.

### kit.js (the editor)

Decks open in edit mode. Presentation mode is active only in full screen; leaving full screen returns to edit mode.

Keys: **E** edit (leaves full screen), **P** present full screen, **O** all-slides overview, **F** full screen, **M** back to the menu, **A** replay the slide's animations (edit), **T** add a text box (edit), **Ctrl+D** duplicate, **Delete** remove, **Ctrl+Z / Ctrl+Shift+Z** undo/redo, **Ctrl+S** save.

In edit mode you can select (click, Shift-click, box-drag), move with snapping guides (hold Ctrl for free move), scale from the corners, set width from the sides, and double-click to edit text. Only elements matching the `SEL` list at the top of `kit.js` are editable; they get `data-kit` at runtime. In the overview and in the bottom slide strip, you drag to reorder, and Ctrl+D or Delete duplicates or deletes a slide.

State and saving:

- The slides in the DOM are the document. Every change is snapshotted for undo/redo (200 steps) and mirrored to `localStorage` under `deck-doc:<path>:v<deck-version>`.
- When served by `serve.py`, every change is **auto-saved 800 ms later by PUTting the whole serialized page back into the deck file**. Over `file://`, Save links a file via the File System Access API (the handle is kept in IndexedDB) or falls back to a download.
- `serialize()` removes everything the toolkit added at runtime: `body > .kit-*` nodes, `is-active`/`is-past`/`data-kit`/`contenteditable`, the `kit-*` body classes, and inline styles on `#aurora`, `#bar` and `html`. **Anything else your code adds to the DOM at runtime (attributes, classes, inline styles, nodes) gets written into the file.** For runtime-only effects, use the Web Animations API or CSS that is keyed off `.is-active`.
- Inside an iframe (the menu previews) the toolkit only adds `.kit-embed`. That class freezes every animation at its end state and hides the chrome.

### Slide markup and reusable blocks (from nusu.css)

- Entrance: put `data-a` on a block plus `style="--i:N"` for its stagger order. `.is-active [data-a]` runs the entrance.
- Layout: `.cols` (2 columns), `.vs` + `.vs-mid` (split with a divider), `.steps`, `.terms` (3-column term grids), `.rules`, `.why`, `.stack`, `.recap`.
- Code: `.term` > `.term-bar` + `pre`. Syntax classes `.k` keyword, `.s` string, `.c` comment, `.p` prompt, `.n` name. `pre.type` with `<span style="--i:N">` lines gives a typing effect. `.cursor` is the blinking caret.
- Data: `.table-wrap` > `table`. A `tr.hit` row pulses while the other rows dim; to turn the dimming off, use a deck-local rule like the one in `databases.html`.
- Diagrams: `svg.graph`. Paths use `pathLength="1"` and `--d` for their draw delay. `circle.ring` ripples, `.packet` travels along a path with `animateMotion`.
- Misc: `.pr` (pull-request mock), `.verb` (`.post`/`.put`/`.del` HTTP or SQL verb chips), `.pill`, `.defn`, `.logo-lockup`, `.git`/`.db` colour classes.
- Edit mode freezes looping effects (see the `.kit-edit` rules in `nusu.css`).
- Performance: every looping CSS animation must be scoped to `.is-active` so it stops on hidden slides. `show()` pauses the SMIL animations (`animateMotion` packets) in every `svg` that is not on the shown slide.

## Conventions (follow these)

1. **Shared vs deck-local.** `nusu.css`, `deck.js`, `kit.js` and `kit.css` are used by every deck. Put deck-specific styles in the deck's own `<style>` and deck-specific scripts after `deck.js`. Change shared files only when the change has to apply everywhere, then check every deck.
2. **Bump `<meta name="deck-version">`** whenever you change a deck's source by hand. The localStorage snapshot is tied to that version; without a bump, a stale snapshot from the browser can be loaded over your edit and then autosaved back into the file.
3. **Close the deck tab (or leave edit mode untouched) while editing a deck file by hand.** An open tab with `serve.py` running autosaves its DOM over the file on the next edit.
4. When you add, remove or reorder slides, update the `slides:` count in `decks/list.js`, the `#tot` text, and the `aria-label="Slide N: Title"` numbering.
5. Keep each file's existing line endings (UTF-8 everywhere). `deck.js` and `kit.js` are CRLF, the rest are LF. A find/replace written for the wrong ending silently matches nothing.
6. Match the existing markup patterns and comment style: short "why" comments, no frameworks, no build tools, no new dependencies.

## Design rules

- NUSU palette only (tokens in `nusu.css :root`): `--bg #050d18`, `--fg #eef4fa`, `--muted #a3b6ca`, `--git #29a3e0`, `--db #d6ebf9`, `--red #ff8a80`, navy/mid blues. Fonts are Anton (display, uppercase), Poppins (body) and JetBrains Mono (code only).
- Text contrast must pass **WCAG AA** (4.5:1 for body text, 3:1 for large text), including mid-animation states that persist, such as dimmed table rows.
- **Desktop/projector only.** There is no mobile layout, because the stage scales.
- **Never use a sparkle, stars or "AI magic" icon.** Use a meaningful icon or none.
- Motion: fast exponential ease-out (`--ease`) for entrances, `--ease-io` for big moves. Choreograph one moment per slide rather than scattering effects. Every looping effect must stop in `.kit-edit`, and everything must respect `prefers-reduced-motion` (`nusu.css` has the global rule).
- `git-github.html` and `databases.html` have the newest entrance choreography: headings "surface" (clip and rise while their letter spacing settles), panels "unfold" top to bottom, and other blocks "settle" (fade and rise 14px). The slide change itself is a quiet fade plus a 0.985 scale. Reuse that style when polishing the other decks.

## Verify before calling a change done

Serve the decks, open the deck, and run this in the console. Every slide must report `ok,0`:

```js
const S = [...document.querySelectorAll('.stage > .slide')], out = [];
for (let k = 0; k < S.length; k++) {
  show(k); await new Promise(r => setTimeout(r, 2500));
  const wide = [...S[k].querySelectorAll('pre')].filter(p => p.scrollWidth > p.clientWidth + 1).length;
  out.push(`${k + 1},${S[k].scrollHeight > S[k].clientHeight ? 'OVER' : 'ok'},${wide}`);
}
out.join(' | ');
```

Then look at every changed slide in a screenshot, both settled and mid-entrance (`document.getAnimations().forEach(a => a.pause())` freezes a frame). Check that fonts actually loaded (no fallback faces), contrast, overlap, and labels in the SVG diagrams. Test edit mode as well: E, drag in the strip, and check that the saved file contains no runtime leftovers.

## Known state and nits

- Session 1 uses a live Git and GitHub walkthrough and ends with a checkpoint. Session 2 introduces database concepts, connects to the shared PostgreSQL workshop database, and ends with a paired challenge. The query counts exactly 67 matching members and pairs submit it through a pull request.
- Session 2 shows how an app can store an uploaded file in a bucket and keep the object key in PostgreSQL. The example uses the S3-compatible APIs of [MinIO](https://github.com/minio/minio) and [Cloudflare R2](https://developers.cloudflare.com/r2/get-started/s3/).
- A period right after an inline `code` chip looks slightly detached. That is the chip padding from shared `nusu.css`, not a typo.
- Saved files contain whatever counter text was showing at save time (for example `<b id="cur">03</b>`). `show()` overwrites it on load, so it is harmless.

## PostgreSQL workshop handouts

Use the PostgreSQL connection provided by the instructor to access the shared `public.users` table. The paired challenge returns exactly 67 matching members. The workshop handouts cover [PostgreSQL data types](workshop/postgresql/postgresql_simple_data_types.pdf) and [practice tasks](workshop/postgresql/tasks_practice.pdf).
