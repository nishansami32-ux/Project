# Veltory — UI/UX Specification

**Version** 1.0 · November 2026
**Companion files** `index.html` (visual board) · `tokens/tokens.json` (design tokens) · `assets/*.svg` (logo)
**Frames** 11 desktop @ 1440 × 900 · 3 mobile @ 390 × 844

---

## 1. Product summary

Veltory is an AI-assisted inventory and point-of-sale system for small and mid-sized
retailers in Bangladesh — grocery, pharmacy, and light wholesale. It answers three questions
every morning:

1. **What do I have?** — live stock across branches, with expiry batches.
2. **What will I need?** — a 7-day demand forecast from the shop's own sales history.
3. **What should I do today?** — a ranked action plan: reorder, discount, transfer.

The design is built for a shopkeeper standing behind a counter with one hand free, and for an
owner reviewing numbers on a phone at night. Every screen must survive a slow connection,
a bright window, and a first-time user.

### Success measures

| Measure | Target |
|---|---|
| Time to first sale after signup | < 3 minutes |
| POS checkout, 3 items, keyboard only | < 20 seconds |
| Weekly report read rate | > 60% of active admins |
| Restock suggestions accepted | > 40% |
| Task success on mobile scan | > 95% without help |

---

## 2. Personas and roles

### Rahim — Owner / Admin (primary)
Runs two grocery branches in Dhaka. Checks the dashboard at 9 a.m. on a laptop, and the
WhatsApp report at 8 a.m. on Monday. Cares about margin, dead stock, and not running out of
milk. Comfortable with English and বাংলা. Decides what to buy.

**Needs:** confidence in the forecast, a one-page Monday brief, supplier contact in one tap.
**Frustrations:** spreadsheets, guessing reorder quantities, staff asking him what to order.

### Sadia — Cashier / Staff (primary)
Works the counter at Gulshan, 8-hour shifts, peak hours 6–9 p.m. Scans barcodes, takes cash
and bKash. Has no interest in analytics. Needs the till to never block.

**Needs:** instant scan feedback, big touch targets, offline mode, a receipt in 2 taps.
**Frustrations:** slow search, forced fields, permission errors mid-sale.

### Mizan — Branch manager (secondary)
Runs Dhanmondi. Requests transfers, receives purchase orders, checks staff activity.

### Nusrat — Accountant (occasional)
Exports CSV, checks profit margin, reconciles supplier statements.

### Permission matrix

| Capability | Admin | Staff |
|---|:--:|:--:|
| Dashboard, reports, AI assistant | ✅ | ✅ |
| Sell in POS, add/edit products | ✅ | ✅ |
| Adjust stock, create transfers | ✅ | ✅ |
| Suppliers and purchase orders | ✅ | 👁 view only |
| Company settings, team, integrations, billing | ✅ | ⛔ |

Rules: staff never see cost price by default (a Settings toggle enables it). Every destructive
action is written to Activity with actor, timestamp, and before/after values.

---

## 3. Information architecture

```
Public
└─ Landing ──► Sign in ──► (workspace)
            └─ Create company account ──► Onboarding (3 steps)

Workspace (authenticated shell)
├─ Dashboard            overview, KPIs, AI action plan
├─ Products             catalogue, stock, expiry batches, barcode
│  └─ Product detail    batches · movement · pricing · history
├─ Point of sale        scan / search → cart → pay → receipt
│  └─ Receipt           print, PDF, WhatsApp, email
├─ Suppliers            directory, purchase orders, reorder plan
│  └─ PO detail         lines, receiving, statement
├─ Branches             locations, transfers, staff per branch
├─ Reports              revenue, margin, forecast, dead stock, expiry
├─ AI assistant         chat + voice over live data
├─ Activity             audit trail, filterable
└─ Settings             company · team & roles · notifications ·
                        integrations · billing · data & export · security
```

Depth is capped at two levels below the shell. Anything three levels deep becomes a
full-screen sheet, not another page.

---

## 4. Design principles

1. **Numbers first, decoration second.** Every panel leads with the value and its delta.
   Charts exist to support a decision, not to fill space.
2. **The next action is always visible.** The AI action plan is a panel, not a page. Buttons
   are verbs: "Create 3 POs", not "Submit".
3. **Glass, not gloss.** Surfaces are translucent and layered, but text contrast never drops
   below WCAG AA. Blur is 18–24px, borders are 1px at 9% white.
4. **One accent gradient.** Cyan → indigo → violet marks *primary action* and *AI*. Nothing
   else uses it. Status colours are flat and semantic.
5. **Dark by default, light by choice.** The shop is dim in the evening; the office is bright
   in the morning. Both themes are first-class, not an afterthought.
6. **Bangla is not a translation layer.** Bengali text gets 8–12% more line height, its own
   font (Hind Siliguri), and never sits inside a fixed-width label.
7. **Motion explains, never delays.** 180–420ms, entrance easing, no blocking animation on
   the POS path.

---

## 5. Core flows

### 5.1 First run — signup to first sale (target 3 min)

1. **Landing** → "Create free account".
2. **Register** → company name, trade licence (optional), email, password. 3-step indicator
   shows Company → Products → Sell.
3. **Onboarding step 2** → add first product by barcode scan or 4 fields (name, price, stock,
   category). Bulk CSV import available.
4. **Onboarding step 3** → land in POS with the product pre-loaded. First sale completes
   onboarding.
5. Confetti-free success: a toast, then the Dashboard with a "You're live" checklist card
   that disappears after the first 5 sales.

**Escape hatches:** "Skip for now" on every onboarding step; demo data can be loaded from
Sign in ("Try the demo store").

### 5.2 Morning check — admin, 90 seconds

Dashboard → read KPI row → AI action plan panel → "Create 3 POs" → review draft POs →
send over WhatsApp/email. Every action is reversible until the PO is marked *sent*.

### 5.3 Sale — cashier, 20 seconds

POS → scan (hardware or camera) → item appears with qty 1 → adjust qty → "Charge" →
choose Cash / Card / bKash → receipt sheet (print, PDF, WhatsApp) → cart clears.
Offline: the badge turns amber, sales queue locally, sync toast on reconnect.

### 5.4 Expiry rescue — weekly

Reports → "Expiring soon" → AI proposes discount % per batch based on days left and sell
rate → "Apply all discounts" writes new prices → optional WhatsApp blast to customers.

### 5.5 Stock transfer — manager

Branches → "New transfer" → pick source, destination, products, quantities → request →
destination approves → in transit (driver + ETA) → received. Expiry dates travel with the
batch and are never reset.

---

## 6. Screen specifications

Legend: **P** = purpose · **L** = layout · **C** = key components · **S** = states · **X** = copy.

### 6.1 Landing page — 1440 × 900

**P** Convert a shopkeeper in under 15 seconds of reading.
**L** Sticky nav (logo, 4 links, language toggle, Sign in, Start free) → hero split 55/45
(headline left, live dashboard mock right) → 4 feature cards → trust strip.
**C** Headline "Never run out. Never overstock." with gradient on the second clause. Hero
mock shows a real forecast chart with a dashed projection and three floating chips
(low stock, +18% next week, report ready). Stats row: stock tracked, orders/month, margin,
time to first sale.
**S** Hover lifts cards 4px. Reduced-motion disables the float loop.
**X** CTA primary "Create free account"; secondary "Watch 90-sec demo". Both above the fold.

### 6.2 Sign in — 1440 × 900

**P** Return an existing user to their workspace in one step.
**L** Split screen: form left (max 360px, vertically centred), art right (three floating
glass tiles + a customer quote).
**C** Email, password with reveal toggle, "Keep me signed in", "Forgot password?", primary
button, demo-store helper card (fills credentials), Facebook SSO, "Create a company account".
**S** Empty · typing · invalid (inline, below field, rose text + icon) · submitting (button
spinner, fields disabled) · server error (toast, form preserved) · locked after 5 attempts
(15-minute cool-off message).
**X** Errors are specific: "That password doesn't match this email." Never "Invalid input".

### 6.3 Create company account — 1440 × 900

**P** Start a workspace with the minimum information needed to be useful.
**L** Same split; left form carries a 3-step indicator, right column sells what is included.
**C** Company name, trade licence (optional, mono), work email, password + confirm with
strength meter, terms checkbox (required), primary CTA, SSO, sign-in link.
**S** Password rules surface as the user types (8+, one number). Submit stays disabled until
valid — but the disabled state explains why on hover/focus.
**X** "14 days free. No card, no setup fee." is the first line under the heading.

### 6.4 Dashboard — 1440 × 900

**P** Answer "how is my shop doing, and what should I do today" in one screen.
**L** Sidebar 236px · topbar 56px · content: page header → 4 KPI cards → 2-up row
(sales + forecast chart | category donut) → 3-up row (restock priorities | expiring soon |
AI action plan).
**C**
- KPI cards: label, icon tile, value in display font, delta + context line. Accent variants
  are indigo (stock), cyan (revenue), emerald (profit), amber (risk).
- Forecast chart: solid actual line, dashed projection after "today", vertical marker, area
  gradient. Legend is textual, not colour-only.
- Donut: centre total, 5 legend rows with % — direct labels, no tooltip dependency.
- Restock list: thumbnail, name, SKU + reorder qty, status badge.
- AI action plan: 3 ranked sentences, each with a verb and a number, plus two actions.
**S** Loading = skeleton with the same geometry. Empty (new shop) = checklist card instead of
lists. Offline = amber badge in topbar + banner. Error = panel-level retry, other panels stay.
**X** Greeting uses time of day and first name. Sub-line states branch scope and sync age.

### 6.5 Products — 1440 × 900

**P** Find, edit, and judge the health of any SKU.
**L** Page header + actions → toolbar (search, category chips, low-stock chip, filters) →
data table (flex 1, scrolls) → 4 summary cards (healthy stock, needs attention,
dead-stock capital, damaged &amp; returned this month).
**C** Table columns: product (thumb, name, SKU, barcode), category chip, stock as
number + reorder meter, cost, price, expiry date (rose when < 7 days), status badge,
row menu. Pagination footer with count.
**S** Empty search ("No products match 'xyz'. Clear filters") · no products at all (illustration
+ "Add your first product" + "Import CSV") · bulk-select bar appears on checkbox · row hover
reveals actions · loading rows shimmer.
**X** "142 active · 6 below reorder level · 5 expiring" — the subtitle is a live summary.

### 6.6 Point of sale — 1440 × 900

**P** Take money quickly and correctly, online or off.
**L** No page header. Left 2/3: scan/search bar, category chips, product tile grid (3 columns).
Right 1/3 fixed 380px: cart header, cart lines, totals, payment method, actions, connection note.
**C** Product tile: icon, stock tag, name, price, add button (disabled at 0 stock). Cart line:
thumb, name, unit × qty, stepper, line total. Totals: subtotal, discount, VAT, grand total in
display font. Payment segmented control. Primary "Charge ৳X", then Print / PDF / clear.
**S** Scan success = green flash on the tile + toast + cart bump. Unknown barcode = sheet with
"Add as new product" prefilled from the code. Out of stock = tile dimmed, add disabled.
Offline = amber bar "Offline — 3 sales queued". Held sales = badge on "Hold".
**Keyboard** F2 focus scanner · F4 hold sale · Enter charge · Esc clear with confirm.
**X** Button label always includes the amount. Receipt footer is configurable (address, phone,
"Thank you").

### 6.7 AI assistant — 1440 × 900

**P** Let a shopkeeper ask a question in plain language and get an answer grounded in live data.
**L** Chat column (flex) + right rail 300px (live snapshot, suggested questions, voice, privacy).
**C** Message bubbles: AI left with sparkle avatar, user right. Every AI answer carries a
source strip ("Live stock + 70-day sales history · confidence 94%"). Rich answer cards:
mini chart, PO draft card, table. Suggestion chips above the composer. Composer: mic, input,
language hint, send.
**S** Thinking = three-dot pulse with "Reading your stock…". No data = "I need at least 7 days
of sales to forecast. Here's what I can tell you today." Out-of-scope = polite refusal +
suggestion. Without an API key the assistant runs on the local rules engine — say so in the
privacy card rather than degrading silently.
**X** Answers lead with the number, then the reasoning, then the action button.

### 6.8 Reports & forecasting — 1440 × 900

**P** Turn a month of trading into decisions: what to reorder, what to discount, what is dead.
**L** Header with date range + export → 4 metric cards → 2-up (forecast chart | suggested
reorders) → 3-up (margin bars | expiry discounts | dead stock).
**C** Forecast chart: actual, dashed forecast, 95% confidence band, "today" marker, y-axis in
৳k. Suggested reorders: product, qty, supplier, cost, days-to-stockout, one "Create all POs".
Margin bars: product, track, %, negative values in rose. Dead stock: SKU, units, days idle,
capital tied.
**S** Range change re-renders with a 300ms crossfade. No forecast yet = "Collecting sales
data — 4 of 7 days" progress. Export disabled while empty.
**X** "01 Nov – 29 Nov 2026 · both branches · 412 orders" — scope is always stated.

### 6.9 Suppliers & reorder — 1440 × 900

**P** Decide who to buy from and send the order without leaving the page.
**L** Header → AI reorder banner (full width) → 3 supplier cards → purchase order table →
connection strip (email, WhatsApp, lead time).
**C** Supplier card: initials tile, name, category · city · lead time, status badge, three
stats (spend, SKUs, rating), Call / WhatsApp / Order. PO table: number (mono), supplier,
items summary, total, expected date, status badge, contextual action.
**S** Banner is dismissible and returns when the plan changes. Late supplier = amber "2 late"
badge on the card and row. Receiving a PO opens a sheet that creates batches.
**X** Banner states cost and deadline: "5 products below reorder level · 3 suppliers ·
delivery before Friday if sent today."

### 6.10 Branches & transfers — 1440 × 900

**P** Move stock to where it sells, without losing the expiry trail.
**L** Header → 3 branch cards (selected card gets an accent border) → filter chips →
3-column kanban (Requested · In transit · Received) → summary strip.
**C** Branch card: name, address, stock value, SKU/staff/low counts. Kanban card: product,
quantity badge, route "A → B", footer with requester or driver + ETA, or received time.
**S** Requested cards show Approve for the destination manager. In-transit shows driver and
ETA. Received shows a check and timestamp. Empty column shows a dashed "New transfer" tile
only in Requested.
**X** "Expiry batches travel with the stock — dates are never reset." is stated inline,
because it is the thing managers worry about.

### 6.11 Settings & roles — 1440 × 900

**P** Administer the workspace without a manual.
**L** Vertical settings nav 200px + body. Sections: Company, Team & roles, Notifications,
Integrations, Billing, Data & export, Security.
**C** Team table (member, role, branch, POS PIN, status, menu). Permission matrix with
✅ / 👁 / ⛔ and a legend. Integrations grid with toggles (Shopify, WooCommerce, WhatsApp,
Email/SMTP, bKash, Facebook). Notification rows with schedule badge + toggle.
**S** Unsaved changes show a sticky "Save changes" with a dot. Toggle changes are optimistic
with an undo toast. Invite opens a modal with role and branch. Removing a member requires
typing their name.
**X** "Only admins can change team roles and integrations." in the sidebar promo.

### 6.12 Mobile dashboard — 390 × 844

**P** The 60-second morning check, standing up.
**L** Status bar → greeting header → 2×2 KPI grid → sales sparkline card → restocking card →
AI brief card → floating scan button → 5-tab bottom nav.
**C** Compact KPI cards keep label, value, delta. Cards are full-bleed with 14px gutters.
**S** Pull-to-refresh. Skeleton on first load. Offline banner replaces the greeting sub-line.

### 6.13 Mobile barcode scan — 390 × 844

**P** Scan a product and add it to the cart with one hand.
**L** Header (back, title, online badge) → camera viewport with corner frame and laser →
found-product sheet (name, price, stock, stepper, line total, Add to cart) → cart summary →
sticky Checkout → bottom nav.
**C** Torch toggle top-right of the viewport. The sheet is a bottom sheet that can expand.
**S** Scanning (laser animates) · found (green corners, sheet slides up, haptic) · not found
(sheet with "Add as new product") · permission denied (instructions + manual entry) ·
offline (scan still works from the cached catalogue).
**X** "Align the barcode inside the frame" — one instruction, no jargon.

### 6.14 Mobile AI assistant — 390 × 844

**P** Ask by voice in Bangla while restocking a shelf.
**L** Header with AI avatar → chat transcript → suggestion chips → voice composer with
waveform → bottom nav.
**C** Bubbles max 250px. Rich cards shrink to a single metric + meter. Mic turns gradient
while listening.
**S** Listening (waveform + "Listening in বাংলা") · transcribing · thinking · answered.
**X** The example question in the frame is in Bangla on purpose — code-switching is normal.

---

## 7. Component behaviour

| Component | States | Notes |
|---|---|---|
| Button | default, hover, active, focus-visible, disabled, loading | 4 sizes (26/30/36/42px). Loading keeps width. |
| Input | default, hover, focus, filled, error, disabled, read-only | Label above, helper below, error replaces helper. |
| Badge | ok, warn, danger, info, neutral | Always icon or text, never colour alone. |
| Chip | default, selected, with count, dismissible | Single-select for categories, multi for filters. |
| KPI card | default, loading, delta-up, delta-down | Value uses display font; delta uses tabular numbers. |
| Table | default, hover, selected, sorted, empty, loading | Sticky header, 40px rows, mono for numbers. |
| Meter | ok, warn, danger | Width = stock / reorder level, capped at 100%. |
| Modal | sm 420, md 560, lg 720 | Esc closes, focus trapped, returns focus to trigger. |
| Toast | success, error, info, undo | Bottom-right desktop, top mobile, 5s, max 3 stacked. |
| Toggle | on, off, disabled, saving | Optimistic with undo. |
| Command palette | idle, results, no results | `Ctrl/⌘ K`, fuzzy across pages, products, actions. |

---

## 8. Accessibility

- **Contrast** Text ≥ 4.5:1, large text and icons ≥ 3:1, in both themes. Muted text is
  `#93a0bd` on `#05070f` (7.1:1) and `#5a6885` on `#eef2fb` (5.4:1).
- **Focus** 2px indigo ring at 2px offset on every interactive element; never removed.
- **Keyboard** Full tab order; POS shortcuts (F2/F4/Enter/Esc); skip-to-content link;
  command palette.
- **Screen readers** Charts have `aria-hidden` SVG plus a visually hidden data table.
  Live regions for cart totals, toasts, and AI answers (`aria-live="polite"`).
- **Motion** `prefers-reduced-motion` disables float, tilt, laser, and chart draw.
- **Touch** Minimum 44 × 44px targets on mobile; 8px minimum gap.
- **Colour independence** Status always pairs colour with icon + word.
- **Zoom** Layout holds at 200% browser zoom; no horizontal scroll at 320px width.

---

## 9. Internationalisation (EN / বাংলা)

- Toggle in the topbar and on the landing nav; choice persists per user, not per device.
- Fonts: Inter for Latin, **Hind Siliguri** for Bengali, loaded together so mixed strings
  (very common in shop names) render correctly.
- Bengali line height +10%, letter spacing 0, no uppercase transforms, no fixed-width labels.
- Numbers stay in Latin digits by default (shopkeepers read them faster); a Settings option
  enables Bengali numerals.
- Currency: `৳` prefix, lakh/crore grouping (`৳8,42,600`), not thousands grouping.
- Dates: `29 Nov 2026` / `২৯ নভে ২০২৬`. Never `11/29/26`.
- Strings are externalised; no text baked into images. Plural forms handled per language.
- Right-to-left is out of scope; the layout is LTR-only.

---

## 10. Responsive behaviour

| Breakpoint | Shell | Grid | Notes |
|---|---|---|---|
| ≥ 1280 | Sidebar 236px + topbar | 4 KPI, 3-col panels | Full design |
| 1024–1279 | Sidebar collapses to 72px icons | 4 KPI, 2-col panels | Tooltips on nav |
| 768–1023 | Drawer nav | 2 KPI, 1-col panels | Tables scroll horizontally |
| < 768 | Bottom nav 5 tabs | 2 KPI, stacked cards | FAB for scan; sheets replace modals |

Mobile-first rules: the POS becomes scan-first; the dashboard keeps only KPIs, sparkline,
restock, and the AI brief; settings collapse to a list of sections.

---

## 11. Motion

| Token | Value | Use |
|---|---|---|
| instant | 120ms | Hover, focus |
| fast | 180ms | Button press, toggle |
| base | 260ms | Panel enter, sheet |
| slow | 420ms | Page transition, chart draw |
| float | 7s loop | Hero cards, ambient orbs |

Easing: `standard` for state, `entrance` (0.16, 1, 0.3, 1) for surfaces, `spring` for
confirmations only. Nothing on the POS critical path exceeds 180ms. Charts draw left-to-right
once, then never re-animate on data refresh.

---

## 12. Microcopy and tone

- **Verbs, not nouns.** "Create 3 POs" beats "Purchase order generation".
- **Numbers in buttons.** "Charge ৳1,168.50".
- **Explain the why.** "Milk is the expensive one — about ৳4,200 of lost sales if you wait."
- **No blame.** "That password doesn't match this email." not "Wrong password".
- **Empty states teach.** "No products yet. Add one by scanning a barcode, or import a CSV."
- **Currency and units always visible.** ৳, kg, pcs, L.
- **Bangla is written, not translated.** Short, direct, no Sanskritised register.

---

## 13. State inventory (build checklist)

For every screen, these must exist before it is "done":

- [ ] Default with realistic data
- [ ] Loading (skeleton matching final geometry)
- [ ] Empty (first-run, with a primary action)
- [ ] No-results (filters applied, with a clear-filters action)
- [ ] Error (panel-level, with retry; page-level for auth)
- [ ] Offline (banner + queued indicator)
- [ ] Permission-denied (staff hitting an admin route)
- [ ] Long content (60-char product name, 12-digit barcode, 3-word branch name)
- [ ] Bangla strings at +15% length
- [ ] 200% zoom, 320px width
- [ ] Reduced motion
- [ ] Keyboard only

---

## 14. Design QA

1. Contrast checked in both themes for text, borders, and status badges.
2. Every icon has a text label or `aria-label`.
3. Every number has a unit or currency.
4. No colour-only meaning anywhere.
5. Tab order follows visual order; focus never hidden behind a sticky bar.
6. Charts have a text alternative.
7. Nothing critical is more than 2 clicks from the dashboard.
8. POS path works with the network cable pulled.
9. Bangla layout does not clip at any breakpoint.
10. Print/PDF receipt fits one A6 page.
