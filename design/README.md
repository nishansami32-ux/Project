# Veltory — UI/UX Design Kit

A complete, **Figma-importable** design system and screen library for Veltory, an
AI inventory / POS / demand-forecasting app for retailers in Bangladesh.

Everything here is real, inspectable HTML and CSS — not flat images — so it can be imported
into Figma as editable layers, or used directly as a live prototype in the browser.

```
design/
├─ veltory-3-pages.html      ⭐ the ONE file to import — 3 marked pages
├─ veltory-design-kit.html   same board without the page bands
├─ figma-01-foundations.html optional: page 1 alone
├─ figma-02-components.html  optional: page 2 alone
├─ figma-03-screens.html     optional: page 3 alone
├─ index.html                live source board (open with its assets folder)
├─ UI-UX-SPEC.md             personas, IA, flows, specs, a11y, i18n
├─ tokens/tokens.json        Tokens Studio sets (dark + light)
├─ build-standalone.mjs      rebuilds the single-file kit
├─ veltory-rendered.html     browser export used by that build
└─ assets/
   ├─ board.css              design system + all screen layouts
   ├─ board.js               zoom, theme, shortcuts
   ├─ logo-mark.svg          primary mark
   ├─ app-icon.svg           PWA icon
   ├─ logo-wordmark.svg      horizontal lockup
   └─ logo-mono.svg          monochrome mark
```

---

## 1. The Figma file

Figma has no public API for creating design files, so a `.fig` cannot be generated here.
What you get instead is **`veltory-3-pages.html`** — a single file with three marked pages:

- **PAGE 01** — cover + foundations (brand, colour, type, spacing, motion)
- **PAGE 02** — component library
- **PAGE 03** — 14 screens + flows + system

and it contains:

- all 14 frames at true 1:1 size (1440 × 900 and 390 × 844),
- **477 icons already converted to inline SVG** (no CDN, no JavaScript),
- the supplied Veltory PNG artwork and the mark embedded once each as data URIs,
- the entire CSS inlined,
- no toolbar / chrome.

Import that file with the plugin below and you get a normal, fully editable Figma file:
frames, text layers, vector icons and cards — not an image.

---

## 2. Import into Figma — 2 minutes

1. Install **html.to.design** from the Figma Community.
2. Figma → **Plugins** → run **html.to.design** → choose **Import from file**.
3. Select `design/veltory-3-pages.html`. Set **Viewport width = 1440**,
   **Full page = on**, **delay = 2000 ms** (only needed for the Google fonts).
4. Import. One long frame appears containing every section.
5. Create three Figma pages and move each **PAGE 0n** band + its sections onto its own
   page. Then select each screen `figure` and press **S** (Slice) to cut the 14 frames
   into individual artboards. Captions like "Dashboard · admin home · 1440 × 900"
   survive as layer names.
   - Faster alternative: import `figma-01-foundations.html`, `figma-02-components.html`
     and `figma-03-screens.html` one at a time, each onto its own Figma page.
6. Install **Tokens Studio** → **Load from file** → `tokens/tokens.json` →
   **Create styles** to get editable colours, text styles and effects.
7. Drag the four SVGs in `assets/` onto the canvas if you need standalone logo vectors.

**Fonts:** install **Space Grotesk**, **Inter** and **Hind Siliguri** in Figma (free on
Google Fonts) so imported text stays editable and correctly measured.

**Light theme:** open `index.html`, press `d`, then import via URL (below) for a second,
light-theme version. Free plugin plans limit imports per month — check your quota first.

### Optional — import from URL instead

```bash
npx serve design     # http://localhost:3000
```

Plugin → **Import from URL** → `http://localhost:3000`, viewport `1440`, full page on.
Use this only if you want the live board's zoom/theme controls; the single file is cleaner.

### Fallback — PDF

`Ctrl/Cmd + P` → Save as PDF with background graphics on. The print stylesheet gives one
frame per page. Drop into Figma as a *reference only* — text will not be editable.

### Route C — PDF fallback (no plugin)

`Ctrl/Cmd + P` → **Save as PDF** with background graphics enabled. The print stylesheet
renders one screen per page at 1440 × 900 with no toolbar. Drop the PDF into Figma as
reference images. You lose editability, so use this only for stakeholder review.

### Logos

The four SVGs in `assets/` import directly: **File → Place image**, or drag them onto the
canvas. They are true vectors with no embedded raster. `logo-mono.svg` uses
`currentColor`, so it inherits the fill of whatever frame you place it in.

---

## 3. Import the tokens

`tokens/tokens.json` is in **Tokens Studio** (formerly Figma Tokens) format.

1. Install **Tokens Studio for Figma** from the Figma Community.
2. Open the plugin → **Tools → Load from file** (or drag the JSON into the plugin window).
3. The file declares nine sets via `$metadata.tokenSetOrder`:

   `core` · `theme/dark` · `theme/light` · `radius` · `space` · `size` ·
   `typography` · `shadow` · `motion`

4. Enable **`core` + `radius` + `space` + `size` + `typography` + `shadow` + `motion`**
   always, plus **either** `theme/dark` **or** `theme/light`.
5. **Styles → Create styles** to push colours, text styles, and effects into the Figma file.

Token naming mirrors the CSS variables in `board.css` one-to-one, so a value changed in
either place can be traced to the other:

| CSS variable | Token |
|---|---|
| `--bg` | `theme/dark.color.bg.canvas` |
| `--glass` | `theme/dark.color.glass.base` |
| `--line` | `theme/dark.color.border.subtle` |
| `--ink` | `theme/dark.color.text.primary` |
| `--muted` | `theme/dark.color.text.secondary` |
| `--cyan` / `--indigo` / `--violet` | `core.color.cyan.400` / `indigo.400` / `violet.400` |
| `--grad` | `core.color.brand.gradient` |
| `--shadow` | `shadow.glass` |

---

## 4. What is on the board

| Section | Contents |
|---|---|
| **00 Cover** | Brand lockup, the promise, 3D dashboard hero, section index |
| **01 Foundations** | Logo variants and clear space, colour (core, gradient, semantic pairs), typography scale with Bangla pairing, spacing / radius / elevation, glass recipe, motion, icon set |
| **02 Components** | Buttons (4 sizes × 6 variants), inputs and validation, badges and chips, KPI cards, meters, data table, empty / loading / error states, modal, toasts, scanner, chat + voice, navigation, command palette |
| **03 Screens** | 11 desktop + 3 mobile frames (see below) |
| **04 Flows** | Five end-to-end journeys with decision points and failure paths |
| **05 System** | Breakpoints, bilingual rules, accessibility checklist, motion budget |

### The 14 frames

**Desktop 1440 × 900**
1. Landing page — public marketing
2. Sign in — returning admin
3. Create company account — onboarding step 1 of 3
4. Dashboard — admin home with AI action plan
5. Products — catalogue, stock, expiry
6. Point of sale — barcode checkout, offline-ready
7. AI assistant — chat + voice over live stock
8. Reports & forecasting — weekly AI briefing
9. Suppliers & reorder — purchasing and POs
10. Branches & transfers — multi-location kanban
11. Settings & roles — RBAC, integrations, notifications

**Mobile 390 × 844**
12. Dashboard — the 60-second morning check
13. Barcode scan — one-handed add to cart
14. AI assistant — Bangla voice conversation

---

## 5. Design system at a glance

**Colour** Deep navy canvas (`#05070f`) with translucent white glass surfaces, and a single
brand gradient `#7dd3fc → #818cf8 → #c084fc` reserved for primary actions and AI. Status
colours are flat: emerald `#34d399`, amber `#fbbf24`, rose `#fb7185`, cyan `#7dd3fc`.

**Type** Space Grotesk for display and numbers, Inter for UI, Hind Siliguri for বাংলা.
Body 13px, labels 9–11px with 0.9–1.6px tracking, KPI values 24px at −0.8px tracking.

**Surface** 1px border at 9% white, `backdrop-filter: blur(18px)`, radius 10–18px,
shadow `0 24px 70px -30px rgba(0,0,0,.85)`.

**Motion** 120 / 180 / 260 / 420ms, entrance easing `cubic-bezier(.16,1,.3,1)`, ambient
float 7s. Nothing on the POS path exceeds 180ms.

**Layout** Sidebar 236px, topbar 56px, content padding 22px, panel gap 12px, 4-up KPI row.

---

## 6. Notes and known constraints

- **Naming.** This kit uses **Veltory** everywhere — matching the running React app. The
  demo credentials on the Sign in frame (`admin@veltory.app` / `Admin@123`) are the real
  demo accounts from the app.
- **Icons.** The live `index.html` loads Lucide from `unpkg.com`. The import file has all
  477 icons baked in as inline SVG, so it works with no network and no JavaScript.
- **Charts** are hand-authored SVG so they import into Figma as editable vectors. They are
  illustrative, not bound to data.
- **A `.fig` file is not included** — Figma's file format is proprietary and there is no
  public API to write one. Importing the single HTML file *creates* the editable Figma file.
  Treat this kit as the source of truth: make structural changes here, then re-import,
  so the prototype and the Figma file never drift.
- **Fonts** come from Google Fonts via a `<link>`. For a fully offline board, download the
  three families into `assets/fonts/` and switch to `@font-face`.

---

## 7. Editing the board

All styling lives in `assets/board.css`, organised top to bottom in the same order as the
page: tokens → chrome → board → cover → foundations → components → app shell → screens →
mobile → flows → responsive/print.

To add a screen:

1. Copy an existing `<figure>` inside `.frames` and change the `<figcaption>`.
2. Keep the `1440 × 900` frame fixed — `.frame-body.desktop` sets the size, and the
   content inside must fit without scrolling (this is a design board, not an app).
3. Reuse the shell: `.scr` → `.sc-side` + `.sc-main` → `.sc-top` + `.sc-body`.
4. Add icons with `<i data-lucide="name"></i>` and call `lucide.createIcons()` — the board
   script already does this on load.

Run the overflow audit after any change by checking that no element inside a `.frame-body`
extends past the frame; the board is built so every frame fits exactly.
