# Veltory - complete source code

Every text file below is the full, exact source from the project. Create the folders and files in VS Code with these paths, paste the contents, then follow the setup steps in README.md. Binary brand assets (PNG logo files) are included in Veltory-source.zip and live in frontend/public/ and design/assets/.

---

## `README.md`

```markdown
# Veltory

**AI inventory, POS and demand forecasting for shops, showrooms and small companies.**

Veltory is a complete, multi-tenant inventory operating system: products and expiry batches, barcode POS with PDF receipts, supplier purchasing, multi-branch transfers, profit and dead-stock analytics, an AI assistant that reads your live stock, and a weekly AI briefing. It is bilingual (English / বাংলা), works in dark or light mode, and the POS keeps selling when the internet drops.

---

## 1. What is included

| Area | Implemented |
| --- | --- |
| Auth & tenancy | Company registration, email/password login, JWT sessions, optional Facebook login, admin/staff RBAC, per-company data isolation |
| Products | SKU, barcode, category, unit, cost/selling price, reorder level, expiry tracking, image URL, archive instead of delete |
| Stock | Per-branch batches with expiry, FIFO consumption by nearest expiry, stock in/out/recount, damaged and returned stock, full movement ledger |
| POS | Product grid, search, camera barcode/QR scan, cart, discount, tax, cash/card/bKash, PDF invoice, offline sale queue with idempotent sync |
| AI | Live-data assistant (OpenAI when configured, rule-based otherwise), voice input, weekly AI report, reorder suggestions, expiry discount suggestions, dead-stock detection, demand forecasting |
| Forecasting | Python FastAPI service using Holt-Winters (statsmodels), with a seasonal moving-average fallback inside Node |
| Suppliers | Directory, lead times, WhatsApp links, low-stock reorder suggestions, purchase orders, receiving adds stock and batches |
| Branches | Multiple branches, per-branch stock, stock transfers that preserve expiry dates, staff assignment |
| Reports | Dashboard KPIs, 30-day revenue chart, category mix, top products, profit margin by product, dead stock, expiring batches, CSV exports |
| Operations | Activity history, notification outbox, low-stock/expiry signals, weekly report job endpoint |
| Integrations | Per-company API keys + webhook URL so Shopify/WooCommerce/custom storefronts deduct stock automatically |
| UX | Blueprint-grid + grain design system, glass cards, 3D tilt, aurora motion, dark/light, English/Bangla, mobile-first responsive layout |
| PWA | Manifest, icons, service worker caching the app shell (API responses are never cached) |

> **Reorder automation** means automated suggestions and one-click purchase orders. Veltory does not silently place orders with suppliers; receiving a PO is an explicit action.

---

## 2. Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  React SPA  ·  Vite + Tailwind + Recharts + lucide          │
│  POS · products · suppliers · branches · reports · AI chat  │
└───────────────────────────┬─────────────────────────────────┘
                            │ REST + JWT
┌───────────────────────────▼─────────────────────────────────┐
│  Express API  ·  Node.js                                    │
│  auth · sales engine · stock/batches · reports · AI · jobs  │
│  PDFKit invoices · Nodemailer / Twilio · webhook intake     │
└───────┬───────────────────┬───────────────────┬─────────────┘
        │                   │                   │
┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────────┐
│ PostgreSQL 16  │  │ Python FastAPI │  │ OpenAI (optional)  │
│ multi-tenant   │  │ Holt-Winters   │  │ chat + narratives  │
│ schema + seed  │  │ forecast       │  │                    │
└────────────────┘  └────────────────┘  └────────────────────┘
```

Every table carries `company_id`; every API query is scoped to the JWT's company. Stock is tracked company-wide in `products.stock_qty` and per branch in `product_batches`. Sales consume batches FIFO by expiry date.

---

## 3. Folder map

```
Default Project/
├─ frontend/                 React SPA (Vite)
│  ├─ public/                logo.svg, favicon, manifest, service worker
│  └─ src/
│     ├─ components/         Layout, charts, scanner, modal, cards…
│     ├─ context/            Auth, Theme, I18n providers
│     ├─ i18n/               en.js, bn.js
│     ├─ lib/                API client + offline queue, hooks, formatters
│     └─ pages/              Login, Register, Dashboard, Products, POS,
│                            Suppliers, Branches, Reports, Assistant,
│                            Activity, Settings
├─ backend/                  Express API
│  ├─ .env.example
│  └─ src/
│     ├─ routes/             auth, company, products, sales, suppliers,
│     │                      branches, reports, ai, ops, integrations, jobs
│     ├─ services/           sales engine, AI, forecast proxy, invoices,
│     │                      notifications, reports, snapshot, activity
│     ├─ middleware/         JWT auth, RBAC, errors
│     └─ scripts/            setup-db.js
├─ forecasting/              Python FastAPI service
│  ├─ app.py                 /health, /forecast
│  ├─ model.py               Holt-Winters + fallback
│  └─ requirements.txt
├─ db/
│  ├─ schema.sql             full PostgreSQL schema
│  └─ seed.sql               demo company, products, 70 days of sales
├─ docker-compose.yml        Postgres 16 with auto schema + seed
└─ package.json              root scripts
```

---

## 4. Quick start

### Prerequisites

- Node.js **18+** (tested on Node 26)
- PostgreSQL **14+** (or Docker)
- Python **3.10–3.13** *(optional — only for the Python forecasting service)*

### Windows PowerShell

```powershell
cd "C:\Users\HP\Documents\Default Project"

# 1. Install frontend + backend packages
npm.cmd run install:all

# 2. Create the backend env file (already present in this folder)
copy backend\.env.example backend\.env

# 3A. Fastest: start Postgres with Docker (schema + seed run automatically)
docker compose up -d

# 3B. Or use a local PostgreSQL install instead:
#     create role veltory with login password 'veltory';
#     create database veltory owner veltory;
npm.cmd run db:setup

# 3C. Postgres already installed but role/db not ready?
#     This helper asks for the postgres superuser password, creates the role/db,
#     fixes ownership + pgcrypto, then applies schema and seed:
.\setup-local-db.ps1

# 4. Start API + web app
npm.cmd run dev
```

Open **http://localhost:5173**.

**Open from other devices on the same Wi-Fi:** use the machine's LAN address instead, e.g. **http://192.168.1.6:5173**. Set `frontend/.env` → `VITE_API_URL=http://192.168.1.6:4000/api` and `backend/.env` → `CLIENT_URL=http://localhost:5173,http://192.168.1.6:5173`, then restart `npm run dev`. Windows Firewall must allow Node.js inbound. The camera scanner needs HTTPS or localhost; manual barcode entry works over LAN HTTP. For access from anywhere on the internet, deploy as described in §12 and share the Vercel URL.

> If `npm` fails with `npm.ps1 cannot be loaded because running scripts is disabled`, use `npm.cmd` (as above) or run once:
> `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`

### macOS / Linux

```bash
npm run install:all
cp backend/.env.example backend/.env
docker compose up -d          # or create the DB manually
npm run db:setup
npm run dev
```

### Optional: Python forecasting service

```powershell
python -m venv forecasting\.venv
forecasting\.venv\Scripts\Activate.ps1
python -m pip install -r forecasting\requirements.txt
npm.cmd run dev:all
```

macOS/Linux:

```bash
python3 -m venv forecasting/.venv
source forecasting/.venv/bin/activate
pip install -r forecasting/requirements.txt
npm run dev:all
```

The API calls `http://localhost:8000/forecast`. If the service is down, it automatically falls back to a seasonal moving-average model, so the app never breaks.

### Demo accounts

| Role | Email | Password |
| --- | --- | --- |
| Admin | `admin@veltory.app` | `Admin@123` |
| Staff | `staff@veltory.app` | `Staff@123` |

The seed creates **Veltory Demo Store** with 2 branches, 3 suppliers, 16 products, 70 days of sales history, expiring batches, dead stock and a pending transfer — enough to make every chart and AI answer meaningful.

---

## 5. Environment variables

`backend/.env` (copy from `.env.example`):

| Variable | Purpose | Default |
| --- | --- | --- |
| `PORT` | API port | `4000` |
| `NODE_ENV` | `development` / `production` | `development` |
| `CLIENT_URL` | Allowed CORS origin(s), comma-separated | `http://localhost:5173` |
| `DATABASE_URL` | PostgreSQL connection string | `postgres://veltory:veltory@localhost:5432/veltory` |
| `PGSSL` | `true` when the DB requires SSL (most hosted DBs) | `false` |
| `JWT_SECRET` | Token signing secret — change before deploying | dev value |
| `JWT_EXPIRES` | Session lifetime | `7d` |
| `FORECAST_SERVICE_URL` | Python service base URL | `http://localhost:8000` |
| `OPENAI_API_KEY` | Enables OpenAI chat/narratives | empty → rules |
| `OPENAI_MODEL` | Model name | `gpt-4o-mini` |
| `FACEBOOK_APP_ID` / `FACEBOOK_APP_SECRET` | Facebook login | empty |
| `SMTP_*`, `MAIL_FROM` | Email delivery | empty → outbox |
| `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_WHATSAPP_FROM` | WhatsApp delivery | empty → outbox |
| `JOB_SECRET` | Auth header for the weekly report job | `dev-job-secret` |

`frontend/.env` (optional):

| Variable | Purpose |
| --- | --- |
| `VITE_API_URL` | API base, e.g. `https://veltory-api.onrender.com/api` (defaults to `http://localhost:4000/api`) |
| `VITE_FACEBOOK_APP_ID` | Enables the Facebook login button |

Email/WhatsApp without credentials is not an error: messages are written to the notification outbox and shown in **Settings → Recent notifications**.

---

## 6. How the AI works

- **Chat assistant** — reads a live snapshot (stock, low stock, expiry, top sellers, dead stock, margins, catalogue) and answers with OpenAI when `OPENAI_API_KEY` is set. Without a key, a deterministic rules engine answers the same questions. The UI labels the source (`OpenAI` or `On-device rules`).
- **Weekly report** — computes revenue, profit, orders, units, stock value, restock priorities, expiring batches and dead stock, then writes a narrative (OpenAI or template) and stores it in `reports`.
- **Expiry discounts** — discount tiers based on days left (e.g. steeper discounts as expiry approaches); shown on the dashboard and reports.
- **Dead stock** — capital tied up in products with no sale in 60 days.
- **Demand forecast** — daily units from the stock ledger → Python Holt-Winters (weekly seasonality) → suggested order quantity. Node fallback keeps it working without Python.
- **Voice** — browser Web Speech API; language follows the selected UI language (`en-US` / `bn-BD`).

---

## 7. API overview

Base URL: `http://localhost:4000/api`. All routes except auth, health and the storefront webhook require `Authorization: Bearer <token>`.

| Method & path | What it does |
| --- | --- |
| `POST /auth/register` | Create company + admin + default branch |
| `POST /auth/login` | Email/password login |
| `POST /auth/facebook` | Facebook access-token login |
| `GET /auth/me` | Current user + company |
| `PATCH /auth/password` | Change password |
| `GET/PATCH /company` | Company profile, currency, settings |
| `GET/POST /company/staff` | Team list / add member |
| `PATCH/DELETE /company/staff/:id` | Role, branch, activate/deactivate |
| `GET /products` | Search/filter catalogue (`search`, `category`, `low`) |
| `GET /products/meta` | Categories + counts |
| `GET /products/barcode/:code` | Lookup by barcode or SKU |
| `POST /products` | Create product + opening batch |
| `PATCH /products/:id` | Update product |
| `DELETE /products/:id` | Archive product |
| `POST /products/:id/adjust` | Stock in/out/recount/damage/return |
| `POST /sales` | POS sale (stock, batches, ledger, idempotency) |
| `GET /sales` | Recent sales |
| `GET /sales/:id` | Sale + line items |
| `GET /sales/:id/invoice.pdf` | PDF receipt |
| `GET/POST /suppliers` | Directory |
| `GET /suppliers/reorder/suggestions` | Low-stock reorder plan |
| `GET /suppliers/purchase-orders/list` | Purchase orders |
| `POST /suppliers/purchase-orders` | Create PO |
| `PATCH /suppliers/purchase-orders/:id/receive` | Receive PO → stock + batches |
| `GET/POST /branches` | Branches |
| `GET/POST /transfers` | Stock transfers |
| `PATCH /transfers/:id/complete` | Move batches between branches |
| `PATCH /transfers/:id/cancel` | Cancel a pending transfer |
| `GET /reports/dashboard` | KPIs + charts |
| `GET /reports/profit` | Margin by product (30d) |
| `GET /reports/dead-stock` | Dead stock + capital |
| `GET /reports/expiring` | Expiring batches + discounts |
| `GET/POST /reports/weekly` | Latest / generate weekly AI report |
| `GET /reports/export?type=products\|sales\|movements` | CSV export |
| `POST /ai/chat` | Assistant answer |
| `GET /ai/insights` | Action plan + risks |
| `GET /ai/forecast/:productId` | Demand forecast |
| `GET /ops/activity` | Activity history |
| `GET/POST /ops/incidents` | Damaged / returned stock |
| `GET /ops/notifications` | Notification outbox |
| `POST /ops/notifications/send` | Send email/WhatsApp |
| `GET/POST /integrations` | Storefront connections |
| `PATCH/DELETE /integrations/:id` | Toggle / remove |
| `POST /webhooks/orders/:apiKey` | Public storefront order intake |
| `POST /jobs/weekly-report` | Scheduled weekly report (header `x-job-secret`) |

### Login and a sale with curl

```bash
TOKEN=$(curl -s -X POST http://localhost:4000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@veltory.app","password":"Admin@123"}' | jq -r .token)

curl -X POST http://localhost:4000/api/sales \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "items": [{"productId": "<product-uuid>", "qty": 2}],
    "discount": 20,
    "taxRate": 0,
    "paymentMethod": "cash",
    "customerName": "Nadia",
    "clientRef": "pos-2026-0001"
  }'
```

`clientRef` is the idempotency key: retrying the same reference returns the original sale and does **not** deduct stock twice. The offline POS uses this automatically.

---

## 8. Connect an online store

1. Sign in as **admin** → **Settings → Connect your selling websites** → **Add integration**.
2. Choose a name and channel (`Shopify`, `WooCommerce`, `Custom`).
3. Copy the generated **webhook URL** and **API key**. Treat the URL as a secret.
4. POST orders to it:

```bash
curl -X POST "http://localhost:4000/api/webhooks/orders/vt_live_xxxxxxxx" \
  -H "Content-Type: application/json" \
  -d '{
    "externalId": "SHOPIFY-1001",
    "items": [
      { "sku": "BEV-001", "qty": 2 },
      { "sku": "SNK-001", "qty": 1, "price": 55 }
    ],
    "customer": { "name": "Nadia", "phone": "+8801700000000" },
    "discount": 0,
    "paymentMethod": "online"
  }'
```

Response:

```json
{
  "ok": true,
  "duplicate": false,
  "invoiceNo": "INV-2601-0001",
  "total": 335,
  "saleId": "..."
}
```

Rules:

- `sku` matches the product SKU or barcode (case-insensitive).
- Unknown SKUs return **400** with the list of missing SKUs.
- `externalId` makes the call idempotent per integration — retries do not double-sell.
- Stock and batches are consumed FIFO by expiry, and the activity log records the channel as `online`.
- In Shopify/WooCommerce, call this URL from an order-created webhook and map line items to SKUs.

---

## 9. Weekly report automation

Generate reports for every company that has `weeklyReport` enabled:

```bash
curl -X POST https://your-api.onrender.com/api/jobs/weekly-report \
  -H "x-job-secret: your-job-secret"
```

The job builds a report per company and emails active admins (or queues the message in the outbox when SMTP is not configured).

- **Render Cron Job** — schedule `0 8 * * 1`, command:
  `curl -X POST https://your-api.onrender.com/api/jobs/weekly-report -H "x-job-secret: $JOB_SECRET"`
- **GitHub Actions** — run the same `curl` on a `schedule` trigger.
- **Manual** — the **Generate report** button in Reports calls the authenticated endpoint.

---

## 10. Offline POS & PWA

- Sales are sent with a `clientRef`. If the network is unavailable, the sale is stored in `localStorage` and shown as **queued**.
- When the browser comes back online (or the user taps the queue badge), the app retries. Successful syncs refresh products and recent sales.
- 4xx responses are dropped rather than retried forever (the payload can never succeed); 5xx responses stay queued.
- The service worker caches the app shell and static assets. **API responses are never cached**, so inventory data is not stale.
- Camera scanning requires **HTTPS** or **localhost**. Manual code entry is always available.

---

## 11. Roles

| Capability | Admin | Staff |
| --- | :---: | :---: |
| Dashboard, reports, AI assistant, activity | ✅ | ✅ |
| Sell in POS, view products | ✅ | ✅ |
| Add/edit/archive products, adjust stock | ✅ | ✅ |
| Create transfers, complete transfers | ✅ | ✅ |
| Suppliers, purchase orders, receiving | ✅ | 👁 view only |
| Company settings, team, integrations, test notifications | ✅ | 👁 view only |
| Create/cancel branches | ✅ | 👁 view only |

Admins cannot demote or deactivate their own account.

---

## 12. Deployment

### Frontend → Vercel

1. Push the repo to GitHub.
2. Vercel → **Add New Project** → import the repo.
3. **Root Directory**: `frontend`
4. Framework preset: **Vite** · Build: `npm run build` · Output: `dist`
5. Environment variable:
   - `VITE_API_URL=https://your-api.onrender.com/api`
   - optional `VITE_FACEBOOK_APP_ID`
6. Deploy. `frontend/vercel.json` rewrites unknown paths to `index.html` so React Router works on refresh.

### Database → Render PostgreSQL

1. Create a PostgreSQL instance and copy the **external** connection string.
2. From your machine, apply the schema and demo data:

```powershell
$env:DATABASE_URL="postgres://USER:PASS@HOST:5432/DB"
$env:PGSSL="true"
npm.cmd --prefix backend run db:setup
```

Use `npm.cmd --prefix backend run db:schema` if you want the schema **without** demo data. For production, remove the demo company afterwards or start from an empty database.

### API → Render Web Service

- Root directory: `backend`
- Build command: `npm install`
- Start command: `npm start`
- Health check: `/api/health`
- Environment:
  - `DATABASE_URL` = Render **internal** connection string
  - `PGSSL=false` for Render-internal, `true` for external
  - `CLIENT_URL=https://your-app.vercel.app` (comma-separate preview URLs)
  - `JWT_SECRET` = long random string
  - `JOB_SECRET` = long random string
  - `FORECAST_SERVICE_URL=https://your-forecast.onrender.com`
  - optional: `OPENAI_API_KEY`, SMTP, Twilio, Facebook

### Forecasting → Render Web Service

- Root directory: `forecasting`
- Build command: `pip install -r requirements.txt`
- Start command: `uvicorn app:app --host 0.0.0.0 --port $PORT`
- Health check: `/health`

Free instances sleep; the API's built-in fallback covers cold starts.

---

## 13. Troubleshooting

**`npm.ps1 cannot be loaded because running scripts is disabled`**
Use `npm.cmd ...` in PowerShell, or:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

**`ECONNREFUSED 127.0.0.1:5432` / `AggregateError`**
Postgres is not running. Start Docker (`docker compose up -d`), start the PostgreSQL service, or fix `DATABASE_URL`. Verify with `psql "postgres://veltory:veltory@localhost:5432/veltory" -c "select 1"`.

**`password authentication failed for user "veltory"`**
The role/database do not match `.env`. Recreate them:
```sql
create role veltory with login password 'veltory';
create database veltory owner veltory;
```
Then `npm.cmd run db:setup`.

**Port already in use**
Change `PORT` in `backend/.env`, or stop the old process:
```powershell
Get-NetTCPConnection -LocalPort 4000 -State Listen | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
```

**Camera scanner does not open**
Use `http://localhost:5173` or HTTPS, allow camera permission, and close other apps using the camera. The manual barcode/SKU field always works.

**Facebook button says it is unavailable**
Set both `FACEBOOK_APP_ID` and `FACEBOOK_APP_SECRET` on the API, and `VITE_FACEBOOK_APP_ID` for the frontend. Facebook requires a valid HTTPS domain in the app dashboard.

**Python install fails on a very new Python version**
`statsmodels` may not have wheels for Python 3.14/3.15 yet. Use Python 3.12, or skip the service — the Node fallback produces forecasts automatically.

**`npm run build` fails with “Application Control policy has blocked … rollup.win32-x64-msvc.node”**
Some managed Windows machines block native `.node` binaries. Dev mode still works (Vite uses esbuild). To build locally, either allow that file in your organization policy, build on Vercel/CI, or swap Rollup for its WASM build:

```json
// frontend/package.json
"overrides": {
  "rollup": "npm:@rollup/wasm-node@^4.24.0"
}
```

Then delete `frontend/node_modules` + `frontend/package-lock.json` and run `npm.cmd --prefix frontend install` again. Normal machines and Vercel do not need this.

**CORS error in the browser**
Add the exact frontend origin to `CLIENT_URL` (including `https://` and port). Multiple origins are comma-separated.

**Charts or lists are empty**
The demo seed may not have run. Run `npm.cmd run db:setup`, then sign in as the demo admin. New companies start empty by design.

---

## 14. Security notes

- Change `JWT_SECRET`, `JOB_SECRET`, and the demo passwords before going live.
- Integration API keys are bearer secrets embedded in the webhook URL; rotate by deleting and recreating the integration.
- Serve the API over HTTPS. The POS scanner requires HTTPS anyway.
- Back up PostgreSQL regularly (`pg_dump`). Stock history and sale ledgers are the business record.
- Not included yet: refresh tokens, rate limiting, 2FA, email verification, and granular per-branch permissions. Add these before handling high-value or regulated data.
- The rule-based AI never sends your data anywhere. With OpenAI enabled, the snapshot context is sent to OpenAI's API.

---

## 15. Brand assets

Veltory's brand identity — the navy-to-green ascending-arrow **V**, the **Veltory** wordmark and the tagline *"Intelligent Inventory. Smarter Business."* — is included as the original PNG artwork (transparent backgrounds):

- `frontend/public/logo-mark.png` — the mark (sidebar, auth screens)
- `frontend/public/logo-wordmark.png` — full lockup with tagline (social `og:image`)
- `frontend/public/logo.png` — 512×512 square icon (loading screen, PWA)
- `frontend/public/favicon.png` — browser tab icon

SVG recreations (`logo.svg`, `logo-wordmark.svg`, `favicon.svg`) remain as lightweight fallbacks. The wordmark inside `src/components/Logo.jsx` uses live text so it stays readable in both dark and light mode; the mark image itself comes from your supplied artwork. The original source files are also kept in `design/assets/`.

---

## 16. Useful scripts

| Command | Action |
| --- | --- |
| `npm run install:all` | Install frontend + backend packages |
| `npm run install:ai` | Install Python forecasting requirements |
| `npm run db:setup` | Apply schema **and** demo seed |
| `npm run dev` | API + web app |
| `npm run dev:all` | API + web + Python forecasting |
| `npm run dev:api` / `dev:web` / `dev:ai` | Run one service |
| `npm run build` | Production frontend build |
| `npm --prefix backend run db:schema` | Schema only, no demo data |

---

Built for shops that cannot afford to guess.
```

## `README-BN.md`

```markdown
# Veltory — সেটআপ নির্দেশিকা (বাংলা)

**Veltory** হলো দোকান, শোরুম ও ছোট কোম্পানির জন্য AI-চালিত ইনভেন্টরি, POS ও বিক্রি-পূর্বাভাস ওয়েব অ্যাপ। নিচে ধাপে ধাপে পুরো প্রকল্পটি নিজের কম্পিউটার ও পরে অনলাইনে চালু করার নির্দেশ দেওয়া আছে।

---

## ১. কী কী লাগবে

| সফটওয়্যার | সংস্করণ | কেন লাগবে |
| --- | --- | --- |
| Node.js | ১৮ বা তার বেশি (Node 26-এ টেস্ট করা) | Backend + Frontend চালাতে |
| PostgreSQL | ১৪ বা তার বেশি **অথবা** Docker Desktop | ডাটাবেস |
| Python | ৩.১০–৩.১৩ (**ঐচ্ছিক**) | শুধু Python forecasting সার্ভিসের জন্য |
| VS Code | যেকোনো সংস্করণ | কোড এডিট করতে |

> Python না ইনস্টল করলেও অ্যাপ চলবে — forecasting-এর জন্য Node-এর ভেতরে একটি ব্যাকআপ (fallback) মডেল আছে।

---

## ২. প্রজেক্ট ফোল্ডার খুলুন

```powershell
cd "C:\Users\HP\Documents\Default Project"
code .
```

আপনি যদি `.zip` ফাইলটি নতুন জায়গায় Extract করে থাকেন, তবে সেই ফোল্ডারে গিয়ে `code .` লিখুন।

ফোল্ডার গঠন:

```
Veltory/
├─ README.md              ইংরেজি পূর্ণ নির্দেশিকা
├─ README-BN.md           এই বাংলা নির্দেশিকা
├─ VELTORY-ALL-CODE.md    সব ফাইলের কোড এক ফাইলে
├─ Veltory-source.zip     কোডের কম্প্রেসড কপি
├─ package.json           মূল স্ক্রিপ্ট
├─ docker-compose.yml     PostgreSQL কন্টেইনার
├─ db/                    schema.sql, seed.sql
├─ backend/               Express API
├─ frontend/              React ওয়েব অ্যাপ
└─ forecasting/           Python FastAPI সার্ভিস
```

---

## ৩. ধাপে ধাপে ইনস্টল ও চালু (Windows PowerShell)

### ধাপ ৩.১ — প্যাকেজ ইনস্টল করুন

```powershell
npm.cmd run install:all
```

একটি কমান্ডেই frontend ও backend-এর সব লাইব্রেরি ইনস্টল হয়ে যাবে।

> PowerShell-এ `npm` লিখলে যদি **"npm.ps1 cannot be loaded"** এরর দেখা যায়, তবে সব জায়গায় `npm.cmd` ব্যবহার করুন। অথবা একবার চালান:
> `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`

### ধাপ ৩.২ — Environment ফাইল তৈরি করুন

```powershell
copy backend\.env.example backend\.env
```

`backend\.env` ফাইলে ডাটাবেস সংযোগ, JWT secret ইত্যাদি থাকে। এটি এখনই আছে; না থাকলে উপরের কমান্ডটি চালান।

### ধাপ ৩.৩ — ডাটাবেস চালু করুন

**option A — Docker (সবচেয়ে সহজ):**

```powershell
docker compose up -d
```

এটি PostgreSQL 16 চালু করবে এবং `schema.sql` + `seed.sql` নিজে থেকেই Apply করে দেবে (ডেমো ডাটা সহ)।

**option B — আপনার নিজের PostgreSQLinstallation:**

প্রথমে psql বা pgAdmin-এ এই দুটি কমান্ড চালান:

```sql
create role veltory with login password 'veltory';
create database veltory owner veltory;
```

এরপর প্রজেক্ট রুট থেকে:

```powershell
npm.cmd run db:setup
```

**Docker/installation ছাড়াই যদি PostgreSQL আগ থেকে ইনস্টল থাকে**, তবে এই হেল্পারটি চালালেই সব কাজ হয় (আপনার postgres password জিজ্ঞেস করবে, role/db বানাবে, ownership ও pgcrypto ঠিক করবে, schema+seed Apply করবে):

```powershell
.\setup-local-db.ps1
```

কেবল schema চাই (ডেমো ডাটা ছাড়া):

```powershell
npm.cmd --prefix backend run db:schema
```

### ধাপ ৩.৪ — অ্যাপ চালু করুন

```powershell
npm.cmd run dev
```

দুটি সার্ভিস একসাথে চলবে:

- **ওয়েব অ্যাপ:** http://localhost:5173
- **API:** http://localhost:4000/api

ব্রাউজারে http://localhost:5173 খুলুন।

### ধাপ ৩.৫ — ডেমো অ্যাকাউন্ট দিয়ে লগ ইন করুন

| ভূমিকা | ইমেইল | পাসওয়ার্ড |
| --- | --- | --- |
| Admin | `admin@veltory.app` | `Admin@123` |
| Staff | `staff@veltory.app` | `Staff@123` |

ডেমো ডাটায় আছে: ২টি ব্রাঞ্চ, ৩টি সরবরাহকারী, ১৬টি পণ্য, ৭০ দিনের বিক্রিHistory, মেয়াদ শেষ হতে চলা ব্যাচ, dead stock এবং একটি pending stock transfer — তাই সব চার্ট ও AI উত্তর অর্থবহ দেখাবে।

---

## ৩.৬ একই Wi-Fi-র মোবাইল/অন্য কম্পিউটার থেকে খোলা

আপনার কম্পিউটারের LAN IP হলো **192.168.1.6**। নিচের দুটি ফাইল ইতিমধ্যে সেই অনুযায়ী সেট করা আছে:

- `frontend\.env` → `VITE_API_URL=http://192.168.1.6:4000/api`
- `backend\.env` → `CLIENT_URL=http://localhost:5173,http://192.168.1.6:5173`

এখন `npm.cmd run dev` চালু রেখে, মোবাইল বা অন্য কম্পিউটার থেকে **একই Wi-Fi**-তে কানেক্ট করে খুলুন:

```
http://192.168.1.6:5173
```

- Windows Firewall-এ Node.js-এর inbound rule থাকতে হবে (ইনস্টলের সময় সাধারণত হয়ে যায়)।
- ক্যামেরা barcode scanner শুধু `localhost` বা HTTPS-এ কাজ করে; LAN HTTP-তে ম্যানুয়াল barcode ইনপুট ব্যবহার করুন।
Wi-Fi/IP বদলে গেলে ওই দুটি `.env` আপডেট করে dev server আবার চালু করুন।

**ইন্টারনেটের যেকোনো জায়গা থেকে** খোলার জন্য নিচের §৯ অনুযায়ী Vercel/Render-এ Deploy করুন, তারপর Vercel URL-টি যেকোনো ডিভাইসে শেয়ার করুন।

---

## ৪. প্রথমবার নিজের কোম্পানি তৈরি করুন (ঐচ্ছিক)

লগ ইন পেজে **Register**-এ ক্লিক করুন → কোম্পানির নাম, company code, ইমেইল ও পাসওয়ার্ড দিন → Admin অ্যাকাউন্ট তৈরি হবে। পরে Settings → Team থেকে Staff যোগ করুন।

Facebook লগ ইন চালু করতে `backend\.env`-এ `FACEBOOK_APP_ID` ও `FACEBOOK_APP_SECRET` এবং `frontend\.env`-এ `VITE_FACEBOOK_APP_ID` বসান (Facebook-এ HTTPS ডোমেইন যাচাই করতে হবে)।

---

## ৫. Python forecasting সার্ভিস (ঐচ্ছিক)

```powershell
python -m venv forecasting\.venv
forecasting\.venv\Scripts\Activate.ps1
python -m pip install -r forecasting\requirements.txt
npm.cmd run dev:all
```

`npm.cmd run dev:all` একসাথে API + ওয়েব + Python সার্ভিস (পোর্ট 8000) চালু করে। Python না চালু করলেও অ্যাপ স্বয়ংক্রিয়ভাবে Node-এর fallback মডেল ব্যবহার করে।

> আপনার Python যদি 3.14/3.15 হয়, `statsmodels`-এর wheel পাওয়া যায় না — Python 3.12 ব্যবহার করুন বা এই সার্ভিসটি এড়িয়ে চলুন।

---

## ৬. অনলাইন স্টোর সংযোগ করুন (Shopify / WooCommerce / Custom)

১. Admin হিসেবে লগ ইন করুন → **Settings → Connect your selling websites → Add integration**।
২. নাম ও channel বেছে API key + webhook URL কপি করুন (URL ও key গোপন রাখুন)।
৩. আপনার স্টোর থেকে অর্ডার তৈরি হলে এই URL-এ POST করুন:

```bash
curl -X POST "http://localhost:4000/api/webhooks/orders/vt_live_xxxxxxxx" \
  -H "Content-Type: application/json" \
  -d '{
    "externalId": "SHOPIFY-1001",
    "items": [
      { "sku": "BEV-001", "qty": 2 },
      { "sku": "SNK-001", "qty": 1, "price": 55 }
    ],
    "customer": { "name": "Nadia", "phone": "+8801700000000" },
    "discount": 0,
    "paymentMethod": "online"
  }'
```

- `sku` পণ্যের SKU বা barcode-এর সাথে মিলে (case-insensitive)।
- `externalId` একই অর্ডার বার বার পাঠালে স্টক দুইবার কাটা যাবে না (idempotency)।
- স্টক মেয়াদ অনুযায়ী FIFO পদ্ধতিতে কমবে এবং activity log-এ channel = `online` লিখবে।

---

## ৭. সাপ্তাহিক AI রিপোর্ট অটোমেশন

```bash
curl -X POST http://localhost:4000/api/jobs/weekly-report \
  -H "x-job-secret: dev-job-secret"
```

Render Cron Job বা GitHub Actions-এ সপ্তাহে একবার (`0 8 * * 1`) এই কমান্ডটি চালান। Reports পেজে **Generate report** বাটন দিয়েও তৈরি করা যায়।

---

## ৮. OpenAI, Email ও WhatsApp (ঐচ্ছিক)

`backend\.env`-এ বসান:

```
OPENAI_API_KEY=your-key          # AI chat ও রিপোর্ট OpenAI দিয়ে চলবে
SMTP_HOST=smtp.example.com       # Email পাঠানোর জন্য
SMTP_PORT=587
SMTP_USER=...
SMTP_PASS=...
TWILIO_ACCOUNT_SID=...           # WhatsApp-এর জন্য
TWILIO_AUTH_TOKEN=...
TWILIO_WHATSAPP_FROM=whatsapp:+14155238886
```

কোনো key না দিলে অ্যাপ ঠিকই চলে: AI **rule-based fallback** মডেল ব্যবহার করে, আর email/WhatsApp বার্তা **Settings → Recent notifications**-এ queued হিসেবে দেখা যায়।

---

## ৯. অনলাইনে Deploy করুন

### Frontend → Vercel
1. GitHub-এ প্রজেক্ট push করুন → Vercel-এ import করুন।
2. **Root Directory:** `frontend`, Framework: **Vite**, Build: `npm run build`, Output: `dist`।
3. Environment variable: `VITE_API_URL=https://your-api.onrender.com/api`।

### Database → Render PostgreSQL
নতুন PostgreSQL ইনস্ট্যান্স তৈরি করে external connection string কপি করুন, তারপর নিজের মেশিন থেকে:

```powershell
$env:DATABASE_URL="postgres://USER:PASS@HOST:5432/DB"
$env:PGSSL="true"
npm.cmd --prefix backend run db:setup
```

### API → Render Web Service
- Root directory: `backend`
- Build: `npm install` · Start: `npm start` · Health: `/api/health`
- Environment: `DATABASE_URL` (Render internal), `PGSSL=false`, `CLIENT_URL=https://your-app.vercel.app`, `JWT_SECRET`, `JOB_SECRET`, `FORECAST_SERVICE_URL`।

### Forecasting → Render Web Service
- Root: `forecasting` · Build: `pip install -r requirements.txt`
- Start: `uvicorn app:app --host 0.0.0.0 --port $PORT` · Health: `/health`

Deploy-এর আগে `JWT_SECRET`, `JOB_SECRET` এবং ডেমো পাসওয়ার্ড অবশ্যই বদলে নিন।

---

## ১০. সাধারণ সমস্যা ও সমাধান

| সমস্যা | সমাধান |
| --- | --- |
| `npm.ps1 cannot be loaded` | `npm.cmd` ব্যবহার করুন বা `Set-ExecutionPolicy -Scope Process Bypass` চালান |
| `ECONNREFUSED 127.0.0.1:5432` | Postgres চালু নেই — `docker compose up -d` চালান বা `DATABASE_URL` ঠিক করুন |
| `password authentication failed` | role/db মিলছে না — `create role veltory with login password 'veltory'; create database veltory owner veltory;` তারপর `npm.cmd run db:setup` |
| Camera scanner খুলছে না | `http://localhost` বা HTTPS ব্যবহার করুন, camera permission দিন; ম্যানুয়াল barcode ইনপুট সবসময় কাজ করে |
| `npm run build` ব্লক হয় (Application Control policy) | এটি এই মেশিনের নীতি, কোডের সমস্যা নয় — Vite dev চলে, Vercel-এ build চলবে। বিস্তারিত README.md §13 |
| CORS error | `CLIENT_URL`-এ frontend-এর ঠিক originটি (httpsসহ) যোগ করুন |
| চার্ট খালি | `npm.cmd run db:setup` চালু করে ডেমো admin দিয়ে লগ ইন করুন |

---

## ১১. লোগো

`frontend/public/`-এ তিনটি SVG আছে: `logo.svg`, `logo-wordmark.svg`, `favicon.svg`। আপনার নিজের লোগো থাকলে একই নামে এই ফাইলগুলো বদলে দিলেই সব পেজে নতুন লোগো দেখা যাবে।

---

**সাহায্য:** সম্পূর্ণ ইংরেজি ডকুমেন্টেশন `README.md`-এ এবং সব ফাইলের কোড `VELTORY-ALL-CODE.md`-এ আছে।

Built for shops that cannot afford to guess.
```

## `setup-local-db.ps1`

```text
$ErrorActionPreference = 'Stop'

# Locate psql
$psql = 'C:\Program Files\PostgreSQL\19\bin\psql.exe'
if (-not (Test-Path -LiteralPath $psql)) {
  $psql = 'C:\Program Files\PostgreSQL\16\bin\psql.exe'
}
if (-not $psql -or -not (Test-Path -LiteralPath $psql)) {
  Write-Error 'psql.exe not found. Edit $psql to your PostgreSQL bin folder.'
  exit 1
}

$secure = Read-Host 'Enter the PostgreSQL "postgres" superuser password' -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
$env:PGPASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$sql = @'
do $do$
begin
  if not exists (select 1 from pg_roles where rolname = 'veltory') then
    create role veltory with login password 'veltory';
  else
    alter role veltory with login password 'veltory';
  end if;
end
$do$;

select 'create database veltory owner veltory'
where not exists (select from pg_database where datname = 'veltory') \gexec
'@

$tmp = Join-Path $env:TEMP 'veltory-create-role.sql'
# UTF8 with NO BOM - psql treats a BOM as a stray character before "do"
[System.IO.File]::WriteAllText($tmp, $sql, [System.Text.UTF8Encoding]::new($false))

try {
  Write-Host 'Creating role veltory and database veltory...'
  & $psql -U postgres -h localhost -v ON_ERROR_STOP=1 -q -f $tmp
  if ($LASTEXITCODE -ne 0) { throw 'psql failed' }

  # pgcrypto is not trusted on some servers; install it as superuser once.
  # Also force the database owner + schema rights so the app role can create tables.
  Write-Host 'Fixing database ownership, schema rights and pgcrypto...'
  & $psql -U postgres -h localhost -d postgres -v ON_ERROR_STOP=1 -q -c "alter database veltory owner to veltory"
  if ($LASTEXITCODE -ne 0) { throw 'database ownership fix failed' }
  & $psql -U postgres -h localhost -d veltory -v ON_ERROR_STOP=1 -q -c "create extension if not exists pgcrypto"
  if ($LASTEXITCODE -ne 0) { throw 'pgcrypto install failed' }
  & $psql -U postgres -h localhost -d veltory -v ON_ERROR_STOP=1 -q `
    -c "grant usage, create on schema public to veltory"
  if ($LASTEXITCODE -ne 0) { throw 'schema grant failed' }
} finally {
  Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
}

Write-Host 'Applying Veltory schema + demo data...'
Set-Location 'C:\Users\HP\Documents\Default Project'
& npm.cmd run db:setup
if ($LASTEXITCODE -ne 0) { throw 'db:setup failed' }

Write-Host ''
Write-Host 'DONE. Now run: npm.cmd run dev'
Write-Host 'Then open http://localhost:5173 and log in with admin@veltory.app / Admin@123'
```

## `.gitignore`

```text
node_modules/
dist/
build/
.env
.env.local
*.log
.DS_Store
__pycache__/
.venv/
venv/
*.pyc
.pytest_cache/
coverage/
.vscode/
.idea/
uploads/
*.pdf
```

## `package.json`

```json
{
  "name": "veltory",
  "version": "1.0.0",
  "private": true,
  "description": "Veltory - AI inventory, POS and demand forecasting for small businesses",
  "scripts": {
    "install:all": "npm install && npm --prefix backend install && npm --prefix frontend install",
    "install:ai": "npm --prefix forecasting run install:deps",
    "db:setup": "npm --prefix backend run db:setup",
    "dev": "concurrently -n API,WEB -c blue,magenta \"npm --prefix backend run dev\" \"npm --prefix frontend run dev\"",
    "dev:all": "concurrently -n API,WEB,AI -c blue,magenta,green \"npm --prefix backend run dev\" \"npm --prefix frontend run dev\" \"npm --prefix forecasting run dev\"",
    "dev:api": "npm --prefix backend run dev",
    "dev:web": "npm --prefix frontend run dev",
    "dev:ai": "npm --prefix forecasting run dev",
    "build": "npm --prefix frontend run build"
  },
  "devDependencies": {
    "concurrently": "^9.1.0"
  }
}
```

## `docker-compose.yml`

```yaml
version: "3.9"

services:
  db:
    image: postgres:16-alpine
    container_name: veltory-db
    restart: unless-stopped
    environment:
      POSTGRES_USER: veltory
      POSTGRES_PASSWORD: veltory
      POSTGRES_DB: veltory
    ports:
      - "5432:5432"
    volumes:
      - veltory_pgdata:/var/lib/postgresql/data
      - ./db/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql:ro
      - ./db/seed.sql:/docker-entrypoint-initdb.d/02-seed.sql:ro
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U veltory -d veltory"]
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  veltory_pgdata:
```

## `db\schema.sql`

```sql
-- ============================================================
-- Veltory - multi-tenant inventory, POS & forecasting schema
-- PostgreSQL 14+
-- ============================================================
create extension if not exists pgcrypto;

-- ---------- Tenants ----------
create table if not exists companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  company_code text not null unique,
  currency text not null default 'BDT',
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists branches (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  name text not null,
  address text,
  phone text,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  branch_id uuid references branches(id) on delete set null,
  name text not null,
  email text not null,
  password_hash text,
  role text not null default 'staff' check (role in ('admin', 'staff')),
  provider text not null default 'local',
  facebook_id text,
  avatar_color text default '#818cf8',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);
create unique index if not exists users_email_ci on users (lower(email));
create index if not exists users_company_idx on users (company_id);

-- ---------- Catalogue ----------
create table if not exists suppliers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  name text not null,
  contact_name text,
  email text,
  phone text,
  whatsapp text,
  address text,
  lead_time_days integer not null default 3,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists products (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  supplier_id uuid references suppliers(id) on delete set null,
  sku text not null,
  name text not null,
  category text not null default 'General',
  unit text not null default 'pcs',
  barcode text,
  cost_price numeric(12, 2) not null default 0,
  price numeric(12, 2) not null default 0,
  stock_qty integer not null default 0,
  reorder_level integer not null default 5,
  expiry_tracked boolean not null default true,
  image_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index if not exists products_company_sku on products (company_id, lower(sku));
create index if not exists products_company_idx on products (company_id);
create index if not exists products_barcode_idx on products (company_id, barcode);

create table if not exists product_batches (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  product_id uuid not null references products(id) on delete cascade,
  branch_id uuid references branches(id) on delete cascade,
  batch_no text,
  quantity integer not null default 0,
  expiry_date date,
  received_at timestamptz not null default now()
);
create index if not exists batches_product_idx on product_batches (product_id, expiry_date);

-- ---------- Stock ledger ----------
create table if not exists stock_movements (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  product_id uuid not null references products(id) on delete cascade,
  branch_id uuid references branches(id) on delete set null,
  type text not null check (type in ('in', 'out', 'adjust', 'sale', 'transfer_in', 'transfer_out', 'damage', 'return')),
  qty integer not null,
  reference text,
  note text,
  user_id uuid references users(id) on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists movements_company_idx on stock_movements (company_id, created_at desc);
create index if not exists movements_product_idx on stock_movements (product_id, created_at desc);

-- ---------- Sales / POS ----------
create table if not exists sales (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  branch_id uuid references branches(id) on delete set null,
  invoice_no text not null,
  customer_name text default 'Walk-in',
  customer_phone text,
  subtotal numeric(12, 2) not null default 0,
  discount numeric(12, 2) not null default 0,
  tax numeric(12, 2) not null default 0,
  total numeric(12, 2) not null default 0,
  payment_method text not null default 'cash',
  channel text not null default 'pos' check (channel in ('pos', 'online')),
  status text not null default 'paid' check (status in ('paid', 'due', 'refunded')),
  client_ref text,
  note text,
  sold_by uuid references users(id) on delete set null,
  created_at timestamptz not null default now()
);
create unique index if not exists sales_company_invoice on sales (company_id, invoice_no);
create unique index if not exists sales_client_ref on sales (company_id, client_ref) where client_ref is not null;
create index if not exists sales_company_date on sales (company_id, created_at desc);

create table if not exists sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references sales(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  name_snapshot text not null,
  qty integer not null,
  unit_price numeric(12, 2) not null,
  unit_cost numeric(12, 2) not null default 0,
  line_total numeric(12, 2) not null
);

-- ---------- Purchasing ----------
create table if not exists purchase_orders (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  supplier_id uuid references suppliers(id) on delete set null,
  branch_id uuid references branches(id) on delete set null,
  po_no text not null,
  status text not null default 'draft' check (status in ('draft', 'sent', 'received', 'cancelled')),
  expected_date date,
  total numeric(12, 2) not null default 0,
  notes text,
  created_by uuid references users(id) on delete set null,
  created_at timestamptz not null default now()
);
create unique index if not exists po_company_no on purchase_orders (company_id, po_no);

create table if not exists purchase_order_items (
  id uuid primary key default gen_random_uuid(),
  po_id uuid not null references purchase_orders(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  qty integer not null,
  unit_cost numeric(12, 2) not null default 0
);

-- ---------- Transfers ----------
create table if not exists transfers (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  from_branch uuid references branches(id) on delete set null,
  to_branch uuid references branches(id) on delete set null,
  status text not null default 'pending' check (status in ('pending', 'completed', 'cancelled')),
  note text,
  created_by uuid references users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists transfer_items (
  id uuid primary key default gen_random_uuid(),
  transfer_id uuid not null references transfers(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  qty integer not null
);

-- ---------- Damaged / returned ----------
create table if not exists incidents (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  product_id uuid references products(id) on delete set null,
  branch_id uuid references branches(id) on delete set null,
  type text not null check (type in ('damage', 'return')),
  qty integer not null,
  reason text,
  refund_amount numeric(12, 2) not null default 0,
  user_id uuid references users(id) on delete set null,
  created_at timestamptz not null default now()
);

-- ---------- Integrations / notifications ----------
create table if not exists integrations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  name text not null,
  channel text not null default 'custom' check (channel in ('shopify', 'woocommerce', 'custom')),
  api_key text not null unique,
  is_active boolean not null default true,
  last_sync_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists notifications (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  channel text not null check (channel in ('email', 'whatsapp')),
  recipient text not null,
  subject text,
  body text not null,
  status text not null default 'queued',
  error text,
  created_at timestamptz not null default now()
);

-- ---------- AI reports ----------
create table if not exists reports (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  kind text not null default 'weekly',
  period_start date,
  period_end date,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

-- ---------- Audit trail ----------
create table if not exists activity_log (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  user_id uuid references users(id) on delete set null,
  action text not null,
  entity text,
  entity_id text,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists activity_company_idx on activity_log (company_id, created_at desc);
```

## `db\seed.sql`

```sql
-- ============================================================
-- Veltory demo data. Safe to re-run (guards + on conflict).
-- Login: admin@veltory.app / Admin@123
--        staff@veltory.app / Staff@123
-- ============================================================
insert into companies (name, company_code, currency, settings)
values (
  'Veltory Demo Store', 'VEL-DEMO', 'BDT',
  '{"taxRate": 0, "language": "en", "lowStockAlerts": true, "weeklyReport": true, "address": "12 Gulshan Avenue, Dhaka"}'::jsonb
)
on conflict (company_code) do nothing;

do $$
declare
  v_company uuid;
  v_main uuid;
  v_gulshan uuid;
  v_admin uuid;
  v_staff uuid;
  v_supplier uuid;
  v_prod record;
  v_sale uuid;
  v_n int;
  i int;
  j int;
  qty int;
  price numeric;
  d date;
  inv int := 0;
  p record;
begin
  select id into v_company from companies where company_code = 'VEL-DEMO';

  insert into branches (company_id, name, address, phone, is_default)
  select v_company, 'Main Showroom', '12 Gulshan Avenue, Dhaka', '+8801700000001', true
  where not exists (select 1 from branches where company_id = v_company and name = 'Main Showroom');
  insert into branches (company_id, name, address, phone, is_default)
  select v_company, 'Uttara Branch', 'House 7, Sector 4, Uttara', '+8801700000002', false
  where not exists (select 1 from branches where company_id = v_company and name = 'Uttara Branch');

  select id into v_main from branches where company_id = v_company and name = 'Main Showroom';
  select id into v_gulshan from branches where company_id = v_company and name = 'Uttara Branch';

  insert into users (company_id, branch_id, name, email, password_hash, role, avatar_color)
  select v_company, v_main, 'Arif Rahman', 'admin@veltory.app',
         crypt('Admin@123', gen_salt('bf')), 'admin', '#818cf8'
  where not exists (select 1 from users where lower(email) = 'admin@veltory.app');

  insert into users (company_id, branch_id, name, email, password_hash, role, avatar_color)
  select v_company, v_main, 'Nusrat Jahan', 'staff@veltory.app',
         crypt('Staff@123', gen_salt('bf')), 'staff', '#34d399'
  where not exists (select 1 from users where lower(email) = 'staff@veltory.app');

  select id into v_admin from users where lower(email) = 'admin@veltory.app';
  select id into v_staff from users where lower(email) = 'staff@veltory.app';

  insert into suppliers (company_id, name, contact_name, email, phone, whatsapp, address, lead_time_days)
  select * from (values
    (v_company, 'Meghna Distribution', 'Rakib Hasan', 'rakib@meghna.example', '+8801811111111', '+8801811111111', 'Tejgaon I/A, Dhaka', 2),
    (v_company, 'FreshFarm Supply', 'Shila Akter', 'shila@freshfarm.example', '+8801822222222', '+8801822222222', 'Savar, Dhaka', 1),
    (v_company, 'Padma Wholesale', 'Kamal Uddin', 'kamal@padma.example', '+8801833333333', '+8801833333333', 'Narayanganj', 4)
  ) as t(company_id, name, contact_name, email, phone, whatsapp, address, lead_time_days)
  where not exists (select 1 from suppliers s where s.company_id = v_company and s.name = t.name);

  insert into products (company_id, supplier_id, sku, name, category, unit, barcode, cost_price, price, stock_qty, reorder_level, expiry_tracked)
  select v_company, (select id from suppliers where company_id = v_company and name = t.sup),
         t.sku, t.name, t.cat, t.unit, t.barcode, t.cost, t.price, t.stock, t.reorder, t.exp
  from (values
    ('Meghna Distribution', 'BEV-001', 'Cold Brew Coffee 250ml', 'Beverages', 'pcs', '8901234500011', 85, 140, 64, 20, true),
    ('Meghna Distribution', 'BEV-002', 'Sparkling Water 500ml', 'Beverages', 'pcs', '8901234500028', 30, 55, 18, 24, true),
    ('FreshFarm Supply',   'DRY-001', 'Full Cream Milk 1L', 'Dairy', 'pcs', '8901234500035', 75, 110, 12, 18, true),
    ('FreshFarm Supply',   'DRY-002', 'Greek Yogurt 400g', 'Dairy', 'pcs', '8901234500042', 95, 150, 7, 12, true),
    ('FreshFarm Supply',   'SNK-001', 'Oat Energy Bar', 'Snacks', 'pcs', '8901234500059', 28, 55, 120, 30, true),
    ('Meghna Distribution', 'SNK-002', 'Sea Salt Chips 90g', 'Snacks', 'pcs', '8901234500066', 32, 60, 86, 25, true),
    ('Padma Wholesale',    'STA-001', 'A4 Copy Paper (500)', 'Stationery', 'pack', '8901234500073', 320, 470, 44, 10, false),
    ('Padma Wholesale',    'STA-002', 'Gel Pen - Blue', 'Stationery', 'pcs', '8901234500080', 8, 18, 300, 50, false),
    ('FreshFarm Supply',   'HRB-001', 'Aloe Face Wash 100ml', 'Personal Care', 'pcs', '8901234500097', 140, 240, 26, 8, true),
    ('Meghna Distribution', 'HRB-002', 'Vitamin C Serum 30ml', 'Personal Care', 'pcs', '8901234500103', 380, 650, 9, 6, true),
    ('FreshFarm Supply',   'FOD-001', 'Basmati Rice 5kg', 'Grocery', 'bag', '8901234500110', 520, 720, 32, 8, false),
    ('Padma Wholesale',    'FOD-002', 'Sunflower Oil 2L', 'Grocery', 'bottle', '8901234500127', 310, 430, 21, 10, true),
    ('Padma Wholesale',    'ELE-001', 'USB-C Cable 1m', 'Electronics', 'pcs', '8901234500134', 120, 290, 15, 6, false),
    ('Padma Wholesale',    'ELE-002', 'Bluetooth Earbuds', 'Electronics', 'pcs', '8901234500141', 950, 1650, 5, 4, false),
    ('Padma Wholesale',    'SLW-001', 'Winter Jacket - M', 'Apparel', 'pcs', '8901234500158', 1200, 2100, 14, 3, false),
    ('Padma Wholesale',    'SLW-002', 'Canvas Tote Bag', 'Apparel', 'pcs', '8901234500165', 220, 450, 40, 6, false)
  ) as t(sup, sku, name, cat, unit, barcode, cost, price, stock, reorder, exp)
  where not exists (select 1 from products pr where pr.company_id = v_company and pr.sku = t.sku);

  -- batches (stock is stored per product; batches drive expiry intelligence)
  for v_prod in select * from products where company_id = v_company loop
    if not exists (select 1 from product_batches where product_id = v_prod.id) then
      if v_prod.sku = 'DRY-001' then
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-MILK-A', 4, current_date + 2),
               (v_company, v_prod.id, v_main, 'B-MILK-B', 8, current_date + 12);
      elsif v_prod.sku = 'DRY-002' then
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-YOG-A', 7, current_date + 4);
      elsif v_prod.sku = 'HRB-002' then
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-SERUM-A', 9, current_date + 18);
      elsif v_prod.sku = 'SNK-001' then
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-OAT-A', 60, current_date + 25),
               (v_company, v_prod.id, v_main, 'B-OAT-B', 60, current_date + 90);
      elsif v_prod.expiry_tracked then
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-' || v_prod.sku, v_prod.stock_qty, current_date + 45 + floor(random() * 120)::int);
      else
        insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
        values (v_company, v_prod.id, v_main, 'B-' || v_prod.sku, v_prod.stock_qty, null);
      end if;
    end if;
  end loop;

  -- 70 days of sales history so charts and forecasts have signal
  if not exists (select 1 from sales where company_id = v_company) then
    for i in 1..70 loop
      d := current_date - (70 - i);
      for v_n in 1..(1 + floor(random() * 3)::int) loop
        inv := inv + 1;
        insert into sales (company_id, branch_id, invoice_no, customer_name, subtotal, total,
                           payment_method, channel, sold_by, created_at)
        values (v_company, v_main, 'SEED-' || lpad(inv::text, 5, '0'), 'Walk-in', 0, 0,
                (array['cash', 'bkash', 'card'])[1 + floor(random() * 3)],
                'pos', v_admin, d + (9 + random() * 9) * interval '1 hour')
        returning id into v_sale;

        for j in 1..(1 + floor(random() * 3)::int) loop
          select * into v_prod from products
          where company_id = v_company and sku not in ('SLW-001', 'SLW-002')
          order by random() limit 1;
          qty := 1 + floor(random() * 3)::int;
          price := v_prod.price;
          insert into sale_items (sale_id, product_id, name_snapshot, qty, unit_price, unit_cost, line_total)
          values (v_sale, v_prod.id, v_prod.name, qty, price, v_prod.cost_price, price * qty);
          update products set stock_qty = greatest(stock_qty - qty, 0) where id = v_prod.id;
          insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, user_id, created_at)
          values (v_company, v_prod.id, v_main, 'sale', -qty, 'SEED-' || lpad(inv::text, 5, '0'), v_admin,
                  d + interval '10 hour');
        end loop;

        update sales s
        set subtotal = coalesce((select sum(line_total) from sale_items where sale_id = v_sale), 0),
            total = coalesce((select sum(line_total) from sale_items where sale_id = v_sale), 0)
        where id = v_sale;
      end loop;

      -- weekly replenishment keeps the demo realistic; three items are
      -- deliberately left without restock so low-stock alerts still fire.
      if i % 7 = 0 then
        for v_prod in select * from products where company_id = v_company loop
          if v_prod.sku not in ('DRY-002', 'BEV-002', 'ELE-002') then
            qty := 6 + floor(random() * 7)::int;
            update products set stock_qty = stock_qty + qty where id = v_prod.id;
            insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, user_id, created_at)
            values (v_company, v_prod.id, v_main, 'in', qty, 'SEED-RESTOCK-' || i, v_admin, d + interval '7 hour');
            if v_prod.expiry_tracked then
              insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
              values (v_company, v_prod.id, v_main, 'B-R-' || v_prod.sku || '-' || i, qty,
                      current_date + 60 + floor(random() * 120)::int);
            else
              insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
              values (v_company, v_prod.id, v_main, 'B-R-' || v_prod.sku || '-' || i, qty, null);
            end if;
          end if;
        end loop;
      end if;
    end loop;

    -- make the two slow movers genuinely dead stock
    delete from sale_items where product_id in (select id from products where sku in ('SLW-001', 'SLW-002'));
    delete from stock_movements where product_id in (select id from products where sku in ('SLW-001', 'SLW-002'));

    -- reconcile batches with company stock after the simulated sales.
    -- Sales consume the earliest expiry first, so trim the same way (FIFO).
    for v_prod in select * from products where company_id = v_company loop
      select coalesce(sum(quantity), 0)::int into v_n
      from product_batches where product_id = v_prod.id;
      qty := v_n - v_prod.stock_qty; -- excess batch units to remove
      if qty > 0 then
        for p in select id, quantity from product_batches
                 where product_id = v_prod.id and quantity > 0
                 order by expiry_date nulls last, received_at
        loop
          exit when qty <= 0;
          if p.quantity <= qty then
            update product_batches set quantity = 0 where id = p.id;
            qty := qty - p.quantity;
          else
            update product_batches set quantity = p.quantity - qty where id = p.id;
            qty := 0;
          end if;
        end loop;
      end if;
    end loop;

    insert into activity_log (company_id, user_id, action, entity, meta)
    values (v_company, v_admin, 'seed.created', 'company', '{"note":"Demo dataset generated"}'::jsonb);
  end if;

  -- one pending transfer to demo multi-branch flows
  if not exists (select 1 from transfers where company_id = v_company) then
    insert into transfers (company_id, from_branch, to_branch, status, note, created_by)
    values (v_company, v_main, v_gulshan, 'pending', 'Weekend replenishment', v_admin);
    insert into transfer_items (transfer_id, product_id, qty)
    select t.id, prod.id, 5 from transfers t, products prod
    where t.company_id = v_company and prod.company_id = v_company and prod.sku = 'SNK-001'
    limit 1;
  end if;
end $$;
```

## `backend\.env.example`

```ini
# ---- Core ----
PORT=4000
NODE_ENV=development
CLIENT_URL=http://localhost:5173
DATABASE_URL=postgres://veltory:veltory@localhost:5432/veltory
PGSSL=false
JWT_SECRET=change-this-to-a-long-random-string
JWT_EXPIRES=7d

# ---- Python forecasting service ----
FORECAST_SERVICE_URL=http://localhost:8000

# ---- AI (optional: rule-based fallback works without a key) ----
OPENAI_API_KEY=
OPENAI_MODEL=gpt-4o-mini

# ---- Facebook login (optional) ----
FACEBOOK_APP_ID=
FACEBOOK_APP_SECRET=

# ---- Email (optional) ----
SMTP_HOST=
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=
SMTP_PASS=
MAIL_FROM=Veltory <no-reply@veltory.app>

# ---- WhatsApp via Twilio (optional) ----
TWILIO_ACCOUNT_SID=
TWILIO_AUTH_TOKEN=
TWILIO_WHATSAPP_FROM=whatsapp:+14155238886

# ---- Weekly report cron endpoint ----
JOB_SECRET=dev-job-secret
```

## `backend\package.json`

```json
{
  "name": "veltory-api",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "main": "src/index.js",
  "scripts": {
    "dev": "node --watch src/index.js",
    "start": "node src/index.js",
    "db:setup": "node src/scripts/setup-db.js --seed",
    "db:schema": "node src/scripts/setup-db.js",
    "db:seed": "node src/scripts/setup-db.js --seed"
  },
  "dependencies": {
    "bcryptjs": "^2.4.3",
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "express": "^4.19.2",
    "helmet": "^7.1.0",
    "jsonwebtoken": "^9.0.2",
    "morgan": "^1.10.0",
    "nodemailer": "^6.9.14",
    "openai": "^4.56.0",
    "pdfkit": "^0.15.0",
    "pg": "^8.12.0",
    "zod": "^3.23.8"
  }
}
```

## `backend\src\config.js`

```javascript
import 'dotenv/config';

const num = (value, fallback) => (value ? Number(value) : fallback);

export const config = {
  env: process.env.NODE_ENV || 'development',
  port: num(process.env.PORT, 4000),
  clientUrls: (process.env.CLIENT_URL || 'http://localhost:5173')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean),
  databaseUrl:
    process.env.DATABASE_URL ||
    'postgres://veltory:veltory@localhost:5432/veltory',
  pgSsl: process.env.PGSSL === 'true',
  jwtSecret: process.env.JWT_SECRET || 'dev-secret-change-me',
  jwtExpires: process.env.JWT_EXPIRES || '7d',
  forecastUrl: process.env.FORECAST_SERVICE_URL || 'http://localhost:8000',
  openaiKey: process.env.OPENAI_API_KEY || '',
  openaiModel: process.env.OPENAI_MODEL || 'gpt-4o-mini',
  facebook: {
    appId: process.env.FACEBOOK_APP_ID || '',
    appSecret: process.env.FACEBOOK_APP_SECRET || '',
  },
  smtp: {
    host: process.env.SMTP_HOST || '',
    port: num(process.env.SMTP_PORT, 587),
    secure: process.env.SMTP_SECURE === 'true',
    user: process.env.SMTP_USER || '',
    pass: process.env.SMTP_PASS || '',
    from: process.env.MAIL_FROM || 'Veltory <no-reply@veltory.app>',
  },
  twilio: {
    sid: process.env.TWILIO_ACCOUNT_SID || '',
    token: process.env.TWILIO_AUTH_TOKEN || '',
    from: process.env.TWILIO_WHATSAPP_FROM || 'whatsapp:+14155238886',
  },
  jobSecret: process.env.JOB_SECRET || 'dev-job-secret',
};
```

## `backend\src\db.js`

```javascript
import pg from 'pg';
import { config } from './config.js';

// numeric -> JS number, so API responses stay clean
pg.types.setTypeParser(1700, (value) => (value === null ? null : parseFloat(value)));

export const pool = new pg.Pool({
  connectionString: config.databaseUrl,
  ssl: config.pgSsl ? { rejectUnauthorized: false } : false,
  max: 12,
  idleTimeoutMillis: 30_000,
});

pool.on('error', (err) => console.error('[db] idle client error', err.message));

export const query = (text, params) => pool.query(text, params);

/** Run a set of statements inside a single transaction. */
export async function tx(fn) {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const result = await fn(client);
    await client.query('COMMIT');
    return result;
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}
```

## `backend\src\index.js`

```javascript
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import { config } from './config.js';
import { query } from './db.js';
import { ah } from './utils/async.js';
import { notFoundHandler, errorHandler } from './middleware/error.js';

import authRoutes from './routes/auth.js';
import companyRoutes from './routes/company.js';
import productRoutes from './routes/products.js';
import salesRoutes from './routes/sales.js';
import supplierRoutes from './routes/suppliers.js';
import branchRoutes, { transferRouter } from './routes/branches.js';
import reportRoutes from './routes/reports.js';
import aiRoutes from './routes/ai.js';
import opsRoutes from './routes/ops.js';
import integrationRoutes, { webhookRouter } from './routes/integrations.js';
import jobRoutes from './routes/jobs.js';

const app = express();

app.use(helmet({ crossOriginResourcePolicy: false }));
app.use(cors({
  origin(origin, callback) {
    if (!origin || config.clientUrls.includes('*') || config.clientUrls.includes(origin)) {
      return callback(null, true);
    }
    return callback(new Error('Origin not allowed by CORS'));
  },
}));
app.use(express.json({ limit: '2mb' }));
app.use(morgan(config.env === 'production' ? 'combined' : 'dev'));

app.get('/api/health', ah(async (_req, res) => {
  await query('select 1');
  res.json({
    ok: true,
    service: 'veltory-api',
    ai: config.openaiKey ? 'openai' : 'rules-fallback',
    forecastService: config.forecastUrl,
    time: new Date().toISOString(),
  });
}));

app.use('/api/auth', authRoutes);
app.use('/api/company', companyRoutes);
app.use('/api/products', productRoutes);
app.use('/api/sales', salesRoutes);
app.use('/api/suppliers', supplierRoutes);
app.use('/api/branches', branchRoutes);
app.use('/api/transfers', transferRouter);
app.use('/api/reports', reportRoutes);
app.use('/api/ai', aiRoutes);
app.use('/api/ops', opsRoutes);
app.use('/api/integrations', integrationRoutes);
app.use('/api/webhooks', webhookRouter);
app.use('/api/jobs', jobRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

app.listen(config.port, () => {
  console.log(`\n  Veltory API  →  http://localhost:${config.port}/api/health`);
  console.log(`  Environment  →  ${config.env}`);
  console.log(`  AI mode      →  ${config.openaiKey ? 'OpenAI connected' : 'rule-based fallback'}\n`);
});
```

## `backend\src\middleware\auth.js`

```javascript
import jwt from 'jsonwebtoken';
import { config } from '../config.js';

export function signToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      companyId: user.company_id,
      role: user.role,
      branchId: user.branch_id,
      name: user.name,
      email: user.email,
    },
    config.jwtSecret,
    { expiresIn: config.jwtExpires },
  );
}

export function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Authentication required' });
  try {
    const payload = jwt.verify(token, config.jwtSecret);
    req.user = {
      id: payload.sub,
      companyId: payload.companyId,
      role: payload.role,
      branchId: payload.branchId,
      name: payload.name,
      email: payload.email,
    };
    next();
  } catch {
    return res.status(401).json({ error: 'Session expired. Please sign in again.' });
  }
}

export function requireRole(...roles) {
  return (req, res, next) => {
    if (!roles.includes(req.user?.role)) {
      return res.status(403).json({ error: 'You do not have permission for this action' });
    }
    next();
  };
}

export const adminOnly = requireRole('admin');
```

## `backend\src\middleware\error.js`

```javascript
export function notFoundHandler(req, res) {
  res.status(404).json({ error: `Route not found: ${req.method} ${req.originalUrl}` });
}

export function errorHandler(err, req, res, _next) {
  if (err?.name === 'ZodError') {
    return res.status(400).json({
      error: 'Validation failed',
      details: err.issues.map((issue) => ({
        path: issue.path.join('.'),
        message: issue.message,
      })),
    });
  }

  if (err?.code === '23505') {
    return res.status(409).json({ error: 'That record already exists (duplicate value)' });
  }
  if (err?.code === '23503') {
    return res.status(400).json({ error: 'Linked record not found or still in use' });
  }
  if (err?.code === '22P02') {
    return res.status(400).json({ error: 'Invalid identifier format' });
  }

  const status = err.status || 500;
  if (status >= 500) console.error('[api]', err);
  res.status(status).json({
    error: err.message || 'Something went wrong',
    ...(err.details ? { details: err.details } : {}),
  });
}
```

## `backend\src\utils\async.js`

```javascript
/** Wrap async route handlers so rejections reach the error middleware. */
export const ah = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

export class HttpError extends Error {
  constructor(status, message, details) {
    super(message);
    this.status = status;
    this.details = details;
  }
}

export const badRequest = (message) => new HttpError(400, message);
export const notFound = (message = 'Not found') => new HttpError(404, message);
export const forbidden = (message = 'Not allowed') => new HttpError(403, message);
```

## `backend\src\services\activity.js`

```javascript
/** Append an audit-trail row. Accepts a pool or a transaction client. */
export async function logActivity(db, { companyId, userId, action, entity, entityId, meta = {} }) {
  await db.query(
    `insert into activity_log (company_id, user_id, action, entity, entity_id, meta)
     values ($1, $2, $3, $4, $5, $6)`,
    [companyId, userId || null, action, entity || null, entityId ? String(entityId) : null, JSON.stringify(meta)],
  );
}
```

## `backend\src\services\snapshot.js`

```javascript
import { query } from '../db.js';

const money = (n) => Math.round((Number(n) || 0) * 100) / 100;

/** A compact, AI-friendly picture of the business. */
export async function getSnapshot(companyId) {
  const [totals, products, lowStock, expiring, topProducts, deadStock] = await Promise.all([
    query(
      `select
         (select count(*)::int from products where company_id = $1 and is_active) as product_count,
         (select coalesce(sum(stock_qty * cost_price),0) from products where company_id = $1 and is_active) as stock_value,
         (select coalesce(sum(stock_qty * price),0) from products where company_id = $1 and is_active) as retail_value,
         (select count(*)::int from products where company_id = $1 and is_active and stock_qty <= reorder_level) as low_stock_count,
         (select coalesce(sum(total),0) from sales where company_id = $1 and created_at >= current_date - 30) as revenue_30d,
         (select coalesce(sum((si.unit_price - si.unit_cost) * si.qty),0)
            from sale_items si join sales s on s.id = si.sale_id
           where s.company_id = $1 and s.created_at >= current_date - 30) as profit_30d,
         (select count(*)::int from sales where company_id = $1 and created_at >= current_date - 30) as orders_30d,
         (select coalesce(sum(si.qty),0)::int
            from sale_items si join sales s on s.id = si.sale_id
           where s.company_id = $1 and s.created_at >= current_date - 30) as units_30d,
         (select count(*)::int from product_batches b join products p on p.id = b.product_id
           where b.company_id = $1 and b.quantity > 0 and b.expiry_date is not null
             and b.expiry_date <= current_date + 30) as expiring_count,
         (select coalesce(sum(p.stock_qty * p.cost_price),0) from products p
           where p.company_id = $1 and p.stock_qty > 0
             and not exists (select 1 from sale_items si join sales s on s.id = si.sale_id
                             where si.product_id = p.id and s.created_at >= current_date - 60)) as dead_stock_value`,
      [companyId],
    ),
    query(
      `select p.id, p.name, p.sku, p.category, p.stock_qty, p.reorder_level, p.unit,
              p.cost_price, p.price, p.expiry_tracked,
              round(((p.price - p.cost_price) / nullif(p.price, 0)) * 100, 1) as margin_pct,
              (select min(b.expiry_date) from product_batches b
                where b.product_id = p.id and b.quantity > 0) as nearest_expiry
       from products p where p.company_id = $1 and p.is_active
       order by p.name limit 150`,
      [companyId],
    ),
    query(
      `select id, name, sku, stock_qty, reorder_level, unit, cost_price,
              greatest(reorder_level * 2 - stock_qty, 5) as suggested_qty
       from products where company_id = $1 and is_active and stock_qty <= reorder_level
       order by (stock_qty::float / greatest(reorder_level, 1)) asc limit 12`,
      [companyId],
    ),
    query(
      `select b.id, b.batch_no, b.quantity, b.expiry_date,
              (b.expiry_date - current_date) as days_left,
              p.id as product_id, p.name, p.sku, p.price, p.cost_price, p.category
       from product_batches b join products p on p.id = b.product_id
       where b.company_id = $1 and b.quantity > 0 and b.expiry_date is not null
         and b.expiry_date <= current_date + 30
       order by b.expiry_date asc limit 20`,
      [companyId],
    ),
    query(
      `select si.name_snapshot as name, sum(si.qty)::int as units,
              round(sum(si.line_total),2) as revenue,
              round(sum((si.unit_price - si.unit_cost) * si.qty),2) as profit
       from sale_items si join sales s on s.id = si.sale_id
       where s.company_id = $1 and s.created_at >= current_date - 30
       group by si.name_snapshot order by revenue desc limit 8`,
      [companyId],
    ),
    query(
      `select p.id, p.name, p.sku, p.stock_qty, p.cost_price,
              round(p.stock_qty * p.cost_price, 2) as capital,
              (select max(s.created_at) from sale_items si join sales s on s.id = si.sale_id
                where si.product_id = p.id) as last_sold
       from products p
       where p.company_id = $1 and p.stock_qty > 0
         and not exists (select 1 from sale_items si join sales s on s.id = si.sale_id
                         where si.product_id = p.id and s.created_at >= current_date - 60)
       order by capital desc limit 12`,
      [companyId],
    ),
  ]);

  return {
    totals: totals.rows[0],
    products: products.rows,
    lowStock: lowStock.rows,
    expiring: expiring.rows,
    topProducts: topProducts.rows,
    deadStock: deadStock.rows,
    generatedAt: new Date().toISOString(),
  };
}

export const formatMoney = (value, currency = 'BDT') =>
  `${currency} ${money(value).toLocaleString('en-US', { minimumFractionDigits: 0, maximumFractionDigits: 2 })}`;

export function discountForDays(daysLeft) {
  if (daysLeft <= 2) return 40;
  if (daysLeft <= 5) return 30;
  if (daysLeft <= 10) return 20;
  if (daysLeft <= 20) return 12;
  return 8;
}
```

## `backend\src\services\sales.js`

```javascript
import { tx } from '../db.js';
import { logActivity } from './activity.js';
import { badRequest } from '../utils/async.js';

const money = (n) => Math.round((Number(n) || 0) * 100) / 100;

/**
 * Single source of truth for turning a cart / external order into a sale.
 * Handles stock validation, FIFO expiry-batch consumption, ledger entries,
 * idempotency for offline sync, and the audit trail.
 */
export async function createSale({
  companyId,
  branchId,
  userId = null,
  items,
  discount = 0,
  taxRate = 0,
  paymentMethod = 'cash',
  customerName = 'Walk-in',
  customerPhone = null,
  channel = 'pos',
  clientRef = null,
  note = null,
}) {
  if (!Array.isArray(items) || items.length === 0) throw badRequest('Cart is empty');

  const clean = items.map((item) => ({
    productId: item.productId,
    qty: Math.floor(Number(item.qty)),
    price: item.price === undefined || item.price === null ? null : Number(item.price),
  }));

  if (clean.some((i) => !i.productId || !Number.isFinite(i.qty) || i.qty <= 0)) {
    throw badRequest('Every line needs a product and a positive quantity');
  }

  return tx(async (client) => {
    // Idempotency: a retried offline sale must not double-deduct stock.
    if (clientRef) {
      const existing = await client.query(
        'select * from sales where company_id = $1 and client_ref = $2',
        [companyId, clientRef],
      );
      if (existing.rowCount) {
        const its = await client.query('select * from sale_items where sale_id = $1', [existing.rows[0].id]);
        return { sale: existing.rows[0], items: its.rows, duplicate: true };
      }
    }

    const ids = [...new Set(clean.map((i) => i.productId))];
    const found = await client.query(
      'select * from products where company_id = $1 and id = any($2::uuid[]) and is_active = true for update',
      [companyId, ids],
    );
    const products = new Map(found.rows.map((p) => [p.id, p]));

    const needed = new Map();
    for (const item of clean) {
      const product = products.get(item.productId);
      if (!product) throw badRequest('One of the products is no longer available');
      needed.set(item.productId, (needed.get(item.productId) || 0) + item.qty);
    }

    for (const [productId, qty] of needed) {
      const product = products.get(productId);
      if (product.stock_qty < qty) {
        throw badRequest(`Not enough stock for ${product.name} (${product.stock_qty} left)`);
      }
    }

    const lines = clean.map((item) => {
      const product = products.get(item.productId);
      const unitPrice = item.price === null || Number.isNaN(item.price) ? product.price : Math.max(0, item.price);
      return {
        product,
        qty: item.qty,
        unitPrice: money(unitPrice),
        unitCost: money(product.cost_price),
        lineTotal: money(unitPrice * item.qty),
      };
    });

    const subtotal = money(lines.reduce((sum, line) => sum + line.lineTotal, 0));
    const safeDiscount = money(Math.min(Math.max(Number(discount) || 0, 0), subtotal));
    const tax = money((subtotal - safeDiscount) * (Math.max(Number(taxRate) || 0, 0) / 100));
    const total = money(subtotal - safeDiscount + tax);

    const seq = await client.query(
      `select count(*)::int as n from sales where company_id = $1 and created_at >= current_date`,
      [companyId],
    );
    const stamp = new Date().toISOString().slice(0, 10).replace(/-/g, '');
    const invoiceNo = `INV-${stamp}-${String(seq.rows[0].n + 1).padStart(4, '0')}`;

    const saleResult = await client.query(
      `insert into sales
        (company_id, branch_id, invoice_no, customer_name, customer_phone, subtotal, discount, tax,
         total, payment_method, channel, client_ref, note, sold_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)
       returning *`,
      [companyId, branchId || null, invoiceNo, customerName || 'Walk-in', customerPhone || null,
        subtotal, safeDiscount, tax, total, paymentMethod || 'cash', channel, clientRef, note, userId],
    );
    const sale = saleResult.rows[0];
    const savedItems = [];

    for (const line of lines) {
      const itemResult = await client.query(
        `insert into sale_items (sale_id, product_id, name_snapshot, qty, unit_price, unit_cost, line_total)
         values ($1,$2,$3,$4,$5,$6,$7) returning *`,
        [sale.id, line.product.id, line.product.name, line.qty, line.unitPrice, line.unitCost, line.lineTotal],
      );
      savedItems.push(itemResult.rows[0]);

      await client.query(
        'update products set stock_qty = stock_qty - $1, updated_at = now() where id = $2',
        [line.qty, line.product.id],
      );

      // Consume batches closest to expiry first, preferring the selling branch.
      let remaining = line.qty;
      const batches = await client.query(
        `select * from product_batches
         where product_id = $1 and quantity > 0
         order by (branch_id is not distinct from $2) desc, expiry_date nulls last, received_at asc
         for update`,
        [line.product.id, branchId || null],
      );
      for (const batch of batches.rows) {
        if (remaining <= 0) break;
        const take = Math.min(batch.quantity, remaining);
        await client.query('update product_batches set quantity = quantity - $1 where id = $2', [take, batch.id]);
        remaining -= take;
      }

      await client.query(
        `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
         values ($1,$2,$3,'sale',$4,$5,$6,$7)`,
        [companyId, line.product.id, branchId || null, -line.qty, invoiceNo, channel === 'online' ? 'Online order' : null, userId],
      );
    }

    await logActivity(client, {
      companyId,
      userId,
      action: 'sale.created',
      entity: 'sale',
      entityId: sale.id,
      meta: { invoiceNo, total, channel, items: savedItems.length },
    });

    return { sale, items: savedItems, duplicate: false };
  });
}
```

## `backend\src\services\invoice.js`

```javascript
import PDFDocument from 'pdfkit';

const CURRENCY = { BDT: 'BDT', USD: '$', EUR: '€', INR: '₹', GBP: '£' };
const fmt = (currency, value) =>
  `${CURRENCY[currency] || currency} ${Number(value || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

/** Build an A4 PDF invoice and resolve a Buffer. */
export function buildInvoicePdf({ sale, items, company, branch }) {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ size: 'A4', margin: 48 });
    const chunks = [];
    doc.on('data', (chunk) => chunks.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(chunks)));
    doc.on('error', reject);

    const ink = '#0b1226';
    const muted = '#64748b';
    const accent = '#6366f1';
    const currency = company?.currency || 'BDT';

    // Header band
    doc.rect(0, 0, 595, 132).fill(ink);
    doc.fillColor('#ffffff').font('Helvetica-Bold').fontSize(26).text('VELTORY', 48, 42);
    doc.font('Helvetica').fontSize(9).fillColor('#93a4c8').text('AI INVENTORY OS', 49, 74);
    doc.fontSize(9).fillColor('#c7d2fe').text('SMART STOCK. SHARPER DECISIONS.', 49, 90);

    doc.font('Helvetica-Bold').fontSize(20).fillColor('#ffffff').text('INVOICE', 0, 42, { align: 'right', width: 547 });
    doc.font('Helvetica').fontSize(9).fillColor('#c7d2fe')
      .text(sale.invoice_no, 0, 68, { align: 'right', width: 547 })
      .text(new Date(sale.created_at).toLocaleString('en-GB'), 0, 82, { align: 'right', width: 547 });

    let y = 162;
    doc.fillColor(muted).fontSize(8).font('Helvetica-Bold').text('BILLED TO', 48, y);
    doc.fillColor(ink).fontSize(12).font('Helvetica-Bold').text(sale.customer_name || 'Walk-in customer', 48, y + 14);
    doc.font('Helvetica').fontSize(9).fillColor(muted);
    if (sale.customer_phone) doc.text(sale.customer_phone, 48, y + 32);
    doc.text(`${company?.name || 'Veltory'}${branch?.name ? ` · ${branch.name}` : ''}`, 48, y + 46);

    doc.fillColor(muted).fontSize(8).font('Helvetica-Bold').text('PAYMENT', 380, y, { width: 167, align: 'right' });
    doc.fillColor(ink).fontSize(11).font('Helvetica-Bold')
      .text(String(sale.payment_method || 'cash').toUpperCase(), 380, y + 14, { width: 167, align: 'right' });
    doc.font('Helvetica').fontSize(9).fillColor(muted)
      .text(sale.channel === 'online' ? 'Online storefront' : 'Point of sale', 380, y + 32, { width: 167, align: 'right' });

    // Table
    y = 250;
    doc.rect(48, y, 499, 26).fill('#eef2ff');
    doc.fillColor('#3730a3').font('Helvetica-Bold').fontSize(8);
    doc.text('ITEM', 58, y + 9);
    doc.text('QTY', 340, y + 9, { width: 40, align: 'right' });
    doc.text('UNIT PRICE', 390, y + 9, { width: 70, align: 'right' });
    doc.text('TOTAL', 470, y + 9, { width: 66, align: 'right' });

    y += 34;
    doc.font('Helvetica').fontSize(9);
    for (const item of items) {
      if (y > 650) {
        doc.addPage();
        y = 60;
      }
      doc.fillColor(ink).font('Helvetica-Bold').text(item.name_snapshot, 58, y, { width: 265 });
      doc.font('Helvetica').fillColor(muted).text(String(item.qty), 340, y, { width: 40, align: 'right' });
      doc.text(fmt(currency, item.unit_price), 390, y, { width: 70, align: 'right' });
      doc.fillColor(ink).text(fmt(currency, item.line_total), 470, y, { width: 66, align: 'right' });
      y += 22;
      doc.moveTo(48, y - 6).lineTo(547, y - 6).strokeColor('#e2e8f0').lineWidth(0.6).stroke();
    }

    // Totals
    y += 12;
    const totalsX = 340;
    const totalRows = [
      ['Subtotal', sale.subtotal],
      ['Discount', -sale.discount],
      ['Tax', sale.tax],
    ];
    doc.font('Helvetica').fontSize(9).fillColor(muted);
    for (const [label, value] of totalRows) {
      doc.text(label, totalsX, y, { width: 100 });
      doc.fillColor(ink).text(fmt(currency, value), 440, y, { width: 96, align: 'right' });
      y += 18;
    }
    doc.rect(totalsX - 10, y + 2, 217, 34).fill('#0b1226');
    doc.fillColor('#c7d2fe').font('Helvetica-Bold').fontSize(9).text('TOTAL PAID', totalsX, y + 13);
    doc.fillColor('#ffffff').fontSize(13).text(fmt(currency, sale.total), 430, y + 10, { width: 106, align: 'right' });

    // Footer
    doc.fillColor(muted).font('Helvetica').fontSize(8);
    doc.text('Thank you for your business.', 48, 742);
    doc.text('Generated by Veltory · veltory.app', 0, 742, { align: 'right', width: 547 });
    doc.moveTo(48, 728).lineTo(547, 728).strokeColor('#e2e8f0').lineWidth(0.6).stroke();

    doc.end();
  });
}
```

## `backend\src\services\notify.js`

```javascript
import nodemailer from 'nodemailer';
import { query } from '../db.js';
import { config } from '../config.js';

let transporter = null;

function getTransport() {
  if (!config.smtp.host) return null;
  if (!transporter) {
    transporter = nodemailer.createTransport({
      host: config.smtp.host,
      port: config.smtp.port,
      secure: config.smtp.secure,
      auth: config.smtp.user ? { user: config.smtp.user, pass: config.smtp.pass } : undefined,
    });
  }
  return transporter;
}

const htmlWrap = (body) => `
  <div style="font-family:Inter,Segoe UI,Arial,sans-serif;background:#f4f6fb;padding:32px">
    <div style="max-width:560px;margin:auto;background:#fff;border-radius:16px;padding:32px;border:1px solid #e2e8f0">
      <div style="font-weight:800;letter-spacing:3px;color:#0b1226;font-size:18px">VELTORY</div>
      <div style="height:1px;background:#e2e8f0;margin:18px 0"></div>
      <div style="color:#334155;font-size:14px;line-height:1.7">${String(body).replace(/\n/g, '<br/>')}</div>
      <div style="margin-top:26px;font-size:11px;color:#94a3b8">Sent by Veltory · AI Inventory OS</div>
    </div>
  </div>`;

export async function sendEmail({ companyId, to, subject, body }) {
  const row = await query(
    `insert into notifications (company_id, channel, recipient, subject, body, status)
     values ($1,'email',$2,$3,$4,'queued') returning id`,
    [companyId, to, subject || 'Veltory update', body],
  );
  const id = row.rows[0].id;
  const transport = getTransport();
  if (!transport) {
    return { id, status: 'queued', reason: 'SMTP is not configured — message stored in outbox' };
  }
  try {
    await transport.sendMail({ from: config.smtp.from, to, subject: subject || 'Veltory update', text: body, html: htmlWrap(body) });
    await query(`update notifications set status = 'sent' where id = $1`, [id]);
    return { id, status: 'sent' };
  } catch (err) {
    await query(`update notifications set status = 'failed', error = $1 where id = $2`, [err.message, id]);
    return { id, status: 'failed', error: err.message };
  }
}

export async function sendWhatsApp({ companyId, to, body }) {
  const row = await query(
    `insert into notifications (company_id, channel, recipient, body, status)
     values ($1,'whatsapp',$2,$3,'queued') returning id`,
    [companyId, to, body],
  );
  const id = row.rows[0].id;
  const { sid, token, from } = config.twilio;
  if (!sid || !token) {
    return { id, status: 'queued', reason: 'Twilio is not configured — message stored in outbox' };
  }
  try {
    const payload = new URLSearchParams({
      From: from,
      To: to.startsWith('whatsapp:') ? to : `whatsapp:${to}`,
      Body: body,
    });
    const res = await fetch(`https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`, {
      method: 'POST',
      headers: {
        Authorization: `Basic ${Buffer.from(`${sid}:${token}`).toString('base64')}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: payload,
    });
    if (!res.ok) throw new Error(`Twilio responded ${res.status}`);
    await query(`update notifications set status = 'sent' where id = $1`, [id]);
    return { id, status: 'sent' };
  } catch (err) {
    await query(`update notifications set status = 'failed', error = $1 where id = $2`, [err.message, id]);
    return { id, status: 'failed', error: err.message };
  }
}
```

## `backend\src\services\forecast.js`

```javascript
import { query } from '../db.js';
import { config } from '../config.js';

const dayKey = (d) => new Date(d).toISOString().slice(0, 10);

function buildSeries(rows, days) {
  const byDay = new Map(rows.map((r) => [dayKey(r.d), Number(r.qty)]));
  const series = [];
  for (let i = days - 1; i >= 0; i -= 1) {
    const date = new Date();
    date.setUTCHours(0, 0, 0, 0);
    date.setUTCDate(date.getUTCDate() - i);
    const key = dayKey(date);
    series.push({ date: key, value: byDay.get(key) || 0 });
  }
  return series;
}

/** Daily units sold for a product over the last `days` days. */
export async function productSalesSeries(companyId, productId, days = 90) {
  const rows = await query(
    `select date_trunc('day', sm.created_at)::date as d, sum(-sm.qty)::int as qty
     from stock_movements sm
     where sm.company_id = $1 and sm.product_id = $2 and sm.type = 'sale'
       and sm.created_at >= current_date - ($3::int * interval '1 day')
     group by 1 order by 1`,
    [companyId, productId, days],
  );
  return buildSeries(rows.rows, days);
}

/** Simple weighted moving average with weekday seasonality — always available. */
function fallbackForecast(history, horizon) {
  const values = history.map((p) => p.value);
  const recent = values.slice(-14);
  const mean = recent.length ? recent.reduce((a, b) => a + b, 0) / recent.length : 0;
  const last7 = values.slice(-7);
  const prev7 = values.slice(-14, -7);
  const trend = last7.length && prev7.length
    ? (last7.reduce((a, b) => a + b, 0) - prev7.reduce((a, b) => a + b, 0)) / 7
    : 0;

  const weekdayAvg = new Map();
  history.forEach((point, idx) => {
    const weekday = new Date(`${point.date}T00:00:00Z`).getUTCDay();
    const bucket = weekdayAvg.get(weekday) || { sum: 0, count: 0 };
    bucket.sum += point.value;
    bucket.count += 1;
    weekdayAvg.set(weekday, bucket);
  });
  const globalMean = values.length ? values.reduce((a, b) => a + b, 0) / values.length : 0;

  const forecast = [];
  for (let i = 1; i <= horizon; i += 1) {
    const date = new Date();
    date.setUTCHours(0, 0, 0, 0);
    date.setUTCDate(date.getUTCDate() + i);
    const bucket = weekdayAvg.get(date.getUTCDay());
    const seasonal = bucket && bucket.count >= 2 && globalMean > 0 ? bucket.sum / bucket.count / globalMean : 1;
    const raw = (mean + trend * i * 0.35) * seasonal;
    forecast.push({ date: dayKey(date), value: Math.max(0, Math.round(raw * 10) / 10) });
  }
  return forecast;
}

/**
 * Ask the Python service (Holt-Winters / Prophet) for a forecast.
 * Falls back to the local model so the product never breaks.
 */
export async function forecastProduct(companyId, productId, horizon = 14) {
  const history = await productSalesSeries(companyId, productId, 90);

  try {
    const res = await fetch(`${config.forecastUrl}/forecast`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        series: history.map((p) => ({ date: p.date, value: p.value })),
        horizon,
      }),
      signal: AbortSignal.timeout(4500),
    });
    if (res.ok) {
      const data = await res.json();
      if (Array.isArray(data.forecast) && data.forecast.length) {
        return { history, forecast: data.forecast, method: data.method || 'holt-winters', source: 'python-service' };
      }
    }
  } catch {
    // service offline — use the local model
  }

  return {
    history,
    forecast: fallbackForecast(history, horizon),
    method: 'seasonal-moving-average',
    source: 'local-fallback',
  };
}

export function totalForecast(forecast) {
  return Math.round(forecast.reduce((sum, p) => sum + p.value, 0));
}
```

## `backend\src\services\ai.js`

```javascript
import OpenAI from 'openai';
import { config } from '../config.js';
import { getSnapshot, formatMoney, discountForDays } from './snapshot.js';

const client = config.openaiKey ? new OpenAI({ apiKey: config.openaiKey }) : null;

function catalogue(snapshot, currency) {
  return snapshot.products
    .slice(0, 45)
    .map((p) => `${p.name} (${p.sku}) | stock ${p.stock_qty}/${p.reorder_level} ${p.unit} | price ${formatMoney(p.price, currency)} | margin ${p.margin_pct ?? '—'}%${p.nearest_expiry ? ` | expires ${String(p.nearest_expiry).slice(0, 10)}` : ''}`)
    .join('\n');
}

export function buildContext(snapshot, currency = 'BDT') {
  const t = snapshot.totals;
  return `BUSINESS SNAPSHOT (last 30 days unless noted)
- Products: ${t.product_count} active · stock at cost ${formatMoney(t.stock_value, currency)} · retail ${formatMoney(t.retail_value, currency)}
- Revenue: ${formatMoney(t.revenue_30d, currency)} · profit ${formatMoney(t.profit_30d, currency)} · orders ${t.orders_30d} · units ${t.units_30d}
- Low stock items: ${t.low_stock_count} · expiring batches (30d): ${t.expiring_count} · dead stock capital: ${formatMoney(t.dead_stock_value, currency)}

LOW STOCK:
${snapshot.lowStock.map((p) => `- ${p.name}: ${p.stock_qty} left (reorder at ${p.reorder_level}); suggested order ${p.suggested_qty}`).join('\n') || '- none'}

EXPIRING SOON:
${snapshot.expiring.map((b) => `- ${b.name}: ${b.quantity} units, expires ${String(b.expiry_date).slice(0, 10)} (${b.days_left}d)`).join('\n') || '- none'}

TOP SELLERS:
${snapshot.topProducts.map((p) => `- ${p.name}: ${p.units} units, ${formatMoney(p.revenue, currency)} revenue`).join('\n') || '- no sales yet'}

DEAD STOCK (no sale in 60 days):
${snapshot.deadStock.map((p) => `- ${p.name}: ${p.stock_qty} units, ${formatMoney(p.capital, currency)} tied up`).join('\n') || '- none'}

CATALOGUE:
${catalogue(snapshot, currency)}`;
}

const SYSTEM_PROMPT = `You are Veltory AI, an inventory and retail operations copilot for a small business owner.
Rules:
- Use ONLY the business snapshot provided. Never invent products or numbers.
- Be concise and practical: short paragraphs, bullet points, bold key numbers.
- If the user writes in Bangla, answer in Bangla. Otherwise answer in the user's language.
- When recommending purchases, give quantities and a reason (sales velocity, reorder level, expiry risk).
- Currency is the company currency shown in the snapshot.
- End with one concrete next action when relevant.`;

function findMentionedProduct(message, products) {
  const text = message.toLowerCase();
  return products.find((p) => text.includes(p.name.toLowerCase()) || text.includes(p.sku.toLowerCase()));
}

function fallbackAnswer(message, snapshot, currency) {
  const text = message.toLowerCase();
  const t = snapshot.totals;
  const money = (n) => formatMoney(n, currency);
  const product = findMentionedProduct(message, snapshot.products);

  if (product) {
    const margin = product.margin_pct ?? 0;
    return [
      `**${product.name}** (${product.sku})`,
      `- Stock: **${product.stock_qty} ${product.unit}** · reorder level ${product.reorder_level}`,
      `- Price: ${money(product.price)} · cost ${money(product.cost_price)} · margin **${margin}%**`,
      `- Category: ${product.category}${product.nearest_expiry ? ` · nearest expiry **${String(product.nearest_expiry).slice(0, 10)}**` : ''}`,
      product.stock_qty <= product.reorder_level
        ? `- ⚠️ At or below reorder level. Order roughly **${Math.max(product.reorder_level * 2 - product.stock_qty, 5)} ${product.unit}** to cover the next cycle.`
        : '- Stock level looks healthy right now.',
    ].join('\n');
  }

  if (/low|restock|reorder|out of stock|stock out|শেষ|স্টক|রিস্টক/.test(text)) {
    if (!snapshot.lowStock.length) return 'Good news — no product is at or below its reorder level right now.';
    return [
      `**${snapshot.lowStock.length} product(s) need attention:**`,
      ...snapshot.lowStock.slice(0, 8).map((p) => `- **${p.name}** — ${p.stock_qty} left (reorder at ${p.reorder_level}) → order **${p.suggested_qty} ${p.unit}**`),
      '',
      'Start with the items at the top: they are furthest below their reorder level.',
    ].join('\n');
  }

  if (/expir|expire|মেয়াদ|তারিখ/.test(text)) {
    if (!snapshot.expiring.length) return 'No batch expires within the next 30 days. Shelf life is under control.';
    return [
      `**${snapshot.expiring.length} batch(es) expire within 30 days:**`,
      ...snapshot.expiring.slice(0, 8).map((b) => `- **${b.name}** — ${b.quantity} units · ${String(b.expiry_date).slice(0, 10)} (${b.days_left} days) → suggest **${discountForDays(b.days_left)}% off**`),
      '',
      'Bundle the shortest-dated items with a best seller to clear them faster.',
    ].join('\n');
  }

  if (/best|top|sell|popular|বিক্রি|সেরা/.test(text)) {
    if (!snapshot.topProducts.length) return 'There are no recorded sales yet. Ring up a sale in POS to unlock insights.';
    return [
      '**Top sellers (30 days):**',
      ...snapshot.topProducts.slice(0, 6).map((p, i) => `${i + 1}. **${p.name}** — ${p.units} units · ${money(p.revenue)} revenue`),
    ].join('\n');
  }

  if (/profit|margin|লাভ|মার্জিন/.test(text)) {
    const best = [...snapshot.products].filter((p) => p.margin_pct != null).sort((a, b) => b.margin_pct - a.margin_pct).slice(0, 5);
    return [
      `Profit in the last 30 days: **${money(t.profit_30d)}** on ${money(t.revenue_30d)} revenue.`,
      '',
      '**Highest-margin products:**',
      ...best.map((p) => `- ${p.name} — **${p.margin_pct}%** margin (${money(p.price)} price)`),
    ].join('\n');
  }

  if (/dead|slow|clearance|মরা/.test(text)) {
    if (!snapshot.deadStock.length) return 'No dead stock detected — every product with stock has sold in the last 60 days.';
    return [
      `**${money(t.dead_stock_value)} is tied up in dead stock:**`,
      ...snapshot.deadStock.slice(0, 6).map((p) => `- ${p.name} — ${p.stock_qty} units · ${money(p.capital)} capital`),
      '',
      'Try a clearance bundle or a 15–25% markdown before it ages further.',
    ].join('\n');
  }

  if (/value|worth|total|stock|মূল্য|স্টক/.test(text)) {
    return [
      `**Inventory value:** ${money(t.stock_value)} at cost · ${money(t.retail_value)} at retail.`,
      `- ${t.product_count} active products, ${t.units_30d} units sold in 30 days`,
      `- ${t.low_stock_count} low-stock items · ${t.expiring_count} expiring batches · ${money(t.dead_stock_value)} dead stock`,
      '',
      'Ask me “what should I reorder?” or “what expires soon?” for the action list.',
    ].join('\n');
  }

  return [
    `Here is the current picture for your store:`,
    `- Revenue (30d): **${money(t.revenue_30d)}** across ${t.orders_30d} orders`,
    `- Profit: **${money(t.profit_30d)}** · stock value: ${money(t.stock_value)}`,
    `- ${t.low_stock_count} low-stock items · ${t.expiring_count} expiring batches · ${money(t.dead_stock_value)} dead stock`,
    '',
    'Try: “What should I reorder?”, “Which products expire soon?”, “What are my top sellers?”, or ask about any product by name.',
  ].join('\n');
}

export async function answerQuestion({ companyId, message, currency = 'BDT' }) {
  const snapshot = await getSnapshot(companyId);

  if (client) {
    try {
      const completion = await client.chat.completions.create({
        model: config.openaiModel,
        temperature: 0.3,
        max_tokens: 650,
        messages: [
          { role: 'system', content: `${SYSTEM_PROMPT}\n\n${buildContext(snapshot, currency)}` },
          { role: 'user', content: message },
        ],
      });
      const answer = completion.choices[0]?.message?.content?.trim();
      if (answer) return { answer, source: 'openai', snapshot };
    } catch (err) {
      console.warn('[ai] OpenAI unavailable, using rules:', err.message);
    }
  }

  return { answer: fallbackAnswer(message, snapshot, currency), source: 'rules', snapshot };
}

export async function generateWeeklyNarrative({ company, snapshot, thisWeek, lastWeek, currency }) {
  const change = lastWeek.revenue > 0
    ? Math.round(((thisWeek.revenue - lastWeek.revenue) / lastWeek.revenue) * 1000) / 10
    : null;
  const direction = change === null ? 'no prior-week baseline' : `${change >= 0 ? 'up' : 'down'} ${Math.abs(change)}% vs last week`;

  const fallback = [
    `This week ${company.name} recorded ${thisWeek.orders} orders worth ${formatMoney(thisWeek.revenue, currency)} (${direction}).`,
    `Gross profit was ${formatMoney(thisWeek.profit, currency)}, with ${thisWeek.units} units sold.`,
    `${snapshot.lowStock.length} products are at or below reorder level and ${snapshot.expiring.length} batches expire within 30 days.`,
    snapshot.lowStock.length
      ? `Priority restock: ${snapshot.lowStock.slice(0, 3).map((p) => `${p.name} (+${p.suggested_qty})`).join(', ')}.`
      : 'No urgent restock is needed.',
    snapshot.deadStock.length
      ? `${formatMoney(snapshot.totals.dead_stock_value, currency)} is tied up in slow-moving stock — consider a clearance bundle.`
      : 'Dead stock is under control.',
  ].join(' ');

  if (!client) return fallback;

  try {
    const completion = await client.chat.completions.create({
      model: config.openaiModel,
      temperature: 0.4,
      max_tokens: 320,
      messages: [
        { role: 'system', content: 'You write a concise weekly inventory report for a small-shop owner. 4-6 sentences, plain English, no headings, no markdown, focus on revenue, profit, restock priorities, expiry and dead stock. Use only the numbers given.' },
        {
          role: 'user',
          content: `${buildContext(snapshot, currency)}\n\nThis week: revenue ${formatMoney(thisWeek.revenue, currency)}, profit ${formatMoney(thisWeek.profit, currency)}, orders ${thisWeek.orders}, units ${thisWeek.units}. Last week revenue ${formatMoney(lastWeek.revenue, currency)}. Write the report.`,
        },
      ],
    });
    return completion.choices[0]?.message?.content?.trim() || fallback;
  } catch {
    return fallback;
  }
}
```

## `backend\src\services\report.js`

```javascript
import { query } from '../db.js';
import { getSnapshot } from './snapshot.js';
import { generateWeeklyNarrative } from './ai.js';

export async function buildWeeklyReport(companyId) {
  const companyRes = await query('select * from companies where id = $1', [companyId]);
  const company = companyRes.rows[0];
  if (!company) throw new Error('Company not found');
  const currency = company.currency || 'BDT';

  const [snapshot, thisWeekRes, lastWeekRes] = await Promise.all([
    getSnapshot(companyId),
    query(
      `select coalesce(sum(s.total),0) as revenue, count(*)::int as orders,
              coalesce(sum((select sum((si.unit_price - si.unit_cost) * si.qty) from sale_items si where si.sale_id = s.id)),0) as profit,
              coalesce(sum((select sum(si.qty) from sale_items si where si.sale_id = s.id)),0)::int as units
       from sales s where s.company_id = $1 and s.created_at >= current_date - 7`,
      [companyId],
    ),
    query(
      `select coalesce(sum(s.total),0) as revenue, count(*)::int as orders
       from sales s where s.company_id = $1
         and s.created_at >= current_date - 14 and s.created_at < current_date - 7`,
      [companyId],
    ),
  ]);

  const thisWeek = thisWeekRes.rows[0];
  const lastWeek = lastWeekRes.rows[0];
  const changePct = Number(lastWeek.revenue) > 0
    ? Math.round(((Number(thisWeek.revenue) - Number(lastWeek.revenue)) / Number(lastWeek.revenue)) * 1000) / 10
    : null;

  const narrative = await generateWeeklyNarrative({ company, snapshot, thisWeek, lastWeek, currency });

  const payload = {
    currency,
    period: { start: new Date(Date.now() - 7 * 864e5).toISOString().slice(0, 10), end: new Date().toISOString().slice(0, 10) },
    narrative,
    summary: {
      revenue: Number(thisWeek.revenue),
      profit: Number(thisWeek.profit),
      orders: thisWeek.orders,
      units: thisWeek.units,
      changePct,
      stockValue: Number(snapshot.totals.stock_value),
      lowStockCount: snapshot.totals.low_stock_count,
      expiringCount: snapshot.totals.expiring_count,
      deadStockValue: Number(snapshot.totals.dead_stock_value),
    },
    topProducts: snapshot.topProducts,
    restock: snapshot.lowStock,
    expiring: snapshot.expiring,
    deadStock: snapshot.deadStock,
  };

  const inserted = await query(
    `insert into reports (company_id, kind, period_start, period_end, payload)
     values ($1,'weekly',current_date - 7,current_date,$2) returning *`,
    [companyId, JSON.stringify(payload)],
  );

  return inserted.rows[0];
}
```

## `backend\src\routes\auth.js`

```javascript
import { Router } from 'express';
import bcrypt from 'bcryptjs';
import { z } from 'zod';
import { query, tx } from '../db.js';
import { config } from '../config.js';
import { auth, signToken } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';

const router = Router();
const COLORS = ['#818cf8', '#34d399', '#f472b6', '#fbbf24', '#22d3ee', '#a78bfa'];

const toPublic = (u) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  role: u.role,
  branchId: u.branch_id,
  companyId: u.company_id,
  companyName: u.company_name,
  companyCode: u.company_code,
  currency: u.currency,
  avatarColor: u.avatar_color,
  provider: u.provider,
});

const fetchUser = async (id) => {
  const { rows } = await query(
    `select u.*, c.name as company_name, c.company_code, c.currency
     from users u join companies c on c.id = u.company_id
     where u.id = $1`,
    [id],
  );
  return rows[0];
};

router.post('/register', ah(async (req, res) => {
  const body = z.object({
    companyName: z.string().trim().min(2).max(80),
    name: z.string().trim().min(2).max(80),
    email: z.string().trim().email(),
    password: z.string().min(8).max(72),
    companyCode: z.string().trim().max(20).optional(),
  }).parse(req.body);

  const duplicate = await query('select 1 from users where lower(email) = lower($1)', [body.email]);
  if (duplicate.rowCount) throw new HttpError(409, 'This email is already registered. Try signing in.');

  const base = (body.companyCode || body.companyName)
    .toUpperCase()
    .replace(/[^A-Z0-9]+/g, '-')
    .replace(/^-|-$/g, '')
    .slice(0, 12) || 'VELTORY';
  const companyCode = `${base}-${Math.random().toString(36).slice(2, 6).toUpperCase()}`;

  const result = await tx(async (client) => {
    const companyRes = await client.query(
      `insert into companies (name, company_code, settings)
       values ($1, $2, '{"taxRate":0,"language":"en","lowStockAlerts":true,"weeklyReport":true}'::jsonb)
       returning *`,
      [body.companyName, companyCode],
    );
    const company = companyRes.rows[0];

    const branchRes = await client.query(
      `insert into branches (company_id, name, is_default) values ($1, 'Main Branch', true) returning *`,
      [company.id],
    );

    const hash = await bcrypt.hash(body.password, 10);
    const userRes = await client.query(
      `insert into users (company_id, branch_id, name, email, password_hash, role, avatar_color)
       values ($1,$2,$3,lower($4),$5,'admin',$6) returning *`,
      [company.id, branchRes.rows[0].id, body.name, body.email, hash, COLORS[Math.floor(Math.random() * COLORS.length)]],
    );

    await logActivity(client, {
      companyId: company.id,
      userId: userRes.rows[0].id,
      action: 'company.created',
      entity: 'company',
      entityId: company.id,
      meta: { companyName: company.name },
    });

    return { user: userRes.rows[0], company };
  });

  const token = signToken(result.user);
  res.status(201).json({
    token,
    user: toPublic({
      ...result.user,
      company_name: result.company.name,
      company_code: result.company.company_code,
      currency: result.company.currency,
    }),
  });
}));

router.post('/login', ah(async (req, res) => {
  const body = z.object({
    email: z.string().trim().email(),
    password: z.string().min(1),
  }).parse(req.body);

  const { rows } = await query(
    `select u.*, c.name as company_name, c.company_code, c.currency
     from users u join companies c on c.id = u.company_id
     where lower(u.email) = lower($1)`,
    [body.email],
  );
  const user = rows[0];
  if (!user || !user.password_hash) throw new HttpError(401, 'Email or password is incorrect');
  if (!user.is_active) throw new HttpError(403, 'This account has been deactivated');

  const ok = await bcrypt.compare(body.password, user.password_hash);
  if (!ok) throw new HttpError(401, 'Email or password is incorrect');

  res.json({ token: signToken(user), user: toPublic(user) });
}));

router.post('/facebook', ah(async (req, res) => {
  const body = z.object({
    accessToken: z.string().min(10),
    companyName: z.string().trim().min(2).max(80).optional(),
    companyCode: z.string().trim().max(20).optional(),
  }).parse(req.body);

  if (!config.facebook.appId) {
    throw new HttpError(501, 'Facebook login is not configured. Add FACEBOOK_APP_ID and FACEBOOK_APP_SECRET on the server.');
  }

  const graph = await fetch(
    `https://graph.facebook.com/me?fields=id,name,email&access_token=${encodeURIComponent(body.accessToken)}`,
  );
  if (!graph.ok) throw new HttpError(401, 'Facebook rejected that access token');
  const profile = await graph.json();
  if (!profile.email) throw new HttpError(400, 'Your Facebook account must have a verified email');

  const existing = await query(
    `select u.*, c.name as company_name, c.company_code, c.currency
     from users u join companies c on c.id = u.company_id
     where u.facebook_id = $1 or lower(u.email) = lower($2)`,
    [profile.id, profile.email],
  );

  if (existing.rowCount) {
    const user = existing.rows[0];
    if (!user.is_active) throw new HttpError(403, 'This account has been deactivated');
    await query('update users set facebook_id = $1, provider = $2 where id = $3', [profile.id, 'facebook', user.id]);
    return res.json({ token: signToken(user), user: toPublic(user) });
  }

  if (!body.companyName) {
    return res.status(409).json({
      error: 'No Veltory account is linked to this Facebook profile',
      needsCompany: true,
      profile: { name: profile.name, email: profile.email },
    });
  }

  const base = (body.companyCode || body.companyName).toUpperCase().replace(/[^A-Z0-9]+/g, '-').slice(0, 12) || 'VELTORY';
  const companyCode = `${base}-${Math.random().toString(36).slice(2, 6).toUpperCase()}`;

  const created = await tx(async (client) => {
    const company = (await client.query(
      `insert into companies (name, company_code) values ($1,$2) returning *`,
      [body.companyName, companyCode],
    )).rows[0];
    const branch = (await client.query(
      `insert into branches (company_id, name, is_default) values ($1,'Main Branch',true) returning *`,
      [company.id],
    )).rows[0];
    const user = (await client.query(
      `insert into users (company_id, branch_id, name, email, role, provider, facebook_id, avatar_color)
       values ($1,$2,$3,lower($4),'admin','facebook',$5,$6) returning *`,
      [company.id, branch.id, profile.name, profile.email, profile.id, COLORS[0]],
    )).rows[0];
    return { user, company };
  });

  res.status(201).json({
    token: signToken(created.user),
    user: toPublic({
      ...created.user,
      company_name: created.company.name,
      company_code: created.company.company_code,
      currency: created.company.currency,
    }),
  });
}));

router.get('/me', auth, ah(async (req, res) => {
  const user = await fetchUser(req.user.id);
  if (!user) throw new HttpError(401, 'Account no longer exists');
  res.json({ user: toPublic(user) });
}));

router.post('/password', auth, ah(async (req, res) => {
  const body = z.object({
    currentPassword: z.string().min(1),
    newPassword: z.string().min(8).max(72),
  }).parse(req.body);
  const { rows } = await query('select * from users where id = $1', [req.user.id]);
  const user = rows[0];
  if (!user?.password_hash) throw new HttpError(400, 'Password login is not enabled for this account');
  const ok = await bcrypt.compare(body.currentPassword, user.password_hash);
  if (!ok) throw new HttpError(401, 'Current password is incorrect');
  const hash = await bcrypt.hash(body.newPassword, 10);
  await query('update users set password_hash = $1 where id = $2', [hash, user.id]);
  res.json({ ok: true });
}));

export default router;
```

## `backend\src\routes\company.js`

```javascript
import { Router } from 'express';
import bcrypt from 'bcryptjs';
import { z } from 'zod';
import { query } from '../db.js';
import { auth, adminOnly } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';

const router = Router();
router.use(auth);

router.get('/', ah(async (req, res) => {
  const { rows } = await query('select * from companies where id = $1', [req.user.companyId]);
  if (!rows.length) throw new HttpError(404, 'Company not found');
  const company = rows[0];
  const [staff, branches, products, sales] = await Promise.all([
    query('select count(*)::int as n from users where company_id = $1 and is_active', [company.id]),
    query('select count(*)::int as n from branches where company_id = $1', [company.id]),
    query('select count(*)::int as n from products where company_id = $1 and is_active', [company.id]),
    query('select count(*)::int as n from sales where company_id = $1', [company.id]),
  ]);
  res.json({
    company: {
      ...company,
      settings: {
        taxRate: 0,
        language: 'en',
        lowStockAlerts: true,
        weeklyReport: true,
        ...(company.settings || {}),
      },
      stats: {
        staff: staff.rows[0].n,
        branches: branches.rows[0].n,
        products: products.rows[0].n,
        sales: sales.rows[0].n,
      },
    },
  });
}));

router.patch('/', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80).optional(),
    currency: z.string().trim().min(1).max(8).optional(),
    settings: z.record(z.any()).optional(),
  }).parse(req.body);

  const { rows } = await query(
    `update companies set
       name = coalesce($2, name),
       currency = coalesce($3, currency),
       settings = coalesce(settings, '{}'::jsonb) || coalesce($4::jsonb, '{}'::jsonb)
     where id = $1 returning *`,
    [req.user.companyId, body.name || null, body.currency || null, body.settings ? JSON.stringify(body.settings) : null],
  );

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'company.updated',
    entity: 'company',
    entityId: req.user.companyId,
  });

  res.json({ company: rows[0] });
}));

router.get('/staff', ah(async (req, res) => {
  const { rows } = await query(
    `select u.id, u.name, u.email, u.role, u.branch_id, u.is_active, u.avatar_color, u.created_at,
            b.name as branch_name
     from users u left join branches b on b.id = u.branch_id
     where u.company_id = $1 order by u.created_at`,
    [req.user.companyId],
  );
  res.json({ staff: rows });
}));

router.post('/staff', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80),
    email: z.string().trim().email(),
    password: z.string().min(8).max(72),
    role: z.enum(['admin', 'staff']).default('staff'),
    branchId: z.string().uuid().optional().nullable(),
  }).parse(req.body);

  const dup = await query('select 1 from users where lower(email) = lower($1)', [body.email]);
  if (dup.rowCount) throw new HttpError(409, 'That email is already in use');

  const hash = await bcrypt.hash(body.password, 10);
  const colors = ['#818cf8', '#34d399', '#f472b6', '#fbbf24', '#22d3ee'];
  const { rows } = await query(
    `insert into users (company_id, branch_id, name, email, password_hash, role, avatar_color)
     values ($1,$2,$3,lower($4),$5,$6,$7)
     returning id, name, email, role, branch_id, is_active, avatar_color`,
    [req.user.companyId, body.branchId || null, body.name, body.email, hash, body.role,
      colors[Math.floor(Math.random() * colors.length)]],
  );

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'staff.created',
    entity: 'user',
    entityId: rows[0].id,
    meta: { role: body.role, email: body.email },
  });

  res.status(201).json({ user: rows[0] });
}));

router.patch('/staff/:id', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80).optional(),
    role: z.enum(['admin', 'staff']).optional(),
    branchId: z.string().uuid().nullable().optional(),
    isActive: z.boolean().optional(),
  }).parse(req.body);

  if (req.params.id === req.user.id && (body.role === 'staff' || body.isActive === false)) {
    throw new HttpError(400, 'You cannot demote or deactivate your own account');
  }

  const { rows } = await query(
    `update users set
       name = coalesce($3, name),
       role = coalesce($4, role),
       branch_id = coalesce($5, branch_id),
       is_active = coalesce($6, is_active)
     where id = $1 and company_id = $2
     returning id, name, email, role, branch_id, is_active`,
    [req.params.id, req.user.companyId, body.name || null, body.role || null,
      body.branchId === undefined ? null : body.branchId, body.isActive ?? null],
  );
  if (!rows.length) throw new HttpError(404, 'Staff member not found');

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'staff.updated',
    entity: 'user',
    entityId: req.params.id,
    meta: body,
  });

  res.json({ user: rows[0] });
}));

router.delete('/staff/:id', adminOnly, ah(async (req, res) => {
  if (req.params.id === req.user.id) throw new HttpError(400, 'You cannot remove your own account');
  const { rowCount } = await query(
    'update users set is_active = false where id = $1 and company_id = $2',
    [req.params.id, req.user.companyId],
  );
  if (!rowCount) throw new HttpError(404, 'Staff member not found');
  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'staff.deactivated',
    entity: 'user',
    entityId: req.params.id,
  });
  res.json({ ok: true });
}));

export default router;
```

## `backend\src\routes\products.js`

```javascript
import { Router } from 'express';
import { z } from 'zod';
import { query, tx } from '../db.js';
import { auth } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';

const router = Router();
router.use(auth);

const FIELDS = {
  name: 'name',
  sku: 'sku',
  category: 'category',
  unit: 'unit',
  barcode: 'barcode',
  costPrice: 'cost_price',
  price: 'price',
  reorderLevel: 'reorder_level',
  expiryTracked: 'expiry_tracked',
  supplierId: 'supplier_id',
  imageUrl: 'image_url',
};

async function defaultBranchId(companyId) {
  const { rows } = await query(
    'select id from branches where company_id = $1 order by is_default desc, created_at limit 1',
    [companyId],
  );
  return rows[0]?.id || null;
}

router.get('/', ah(async (req, res) => {
  const search = (req.query.search || '').toString().trim() || null;
  const category = (req.query.category || '').toString().trim() || null;
  const low = ['1', 'true'].includes(String(req.query.low));

  const { rows } = await query(
    `select p.*, s.name as supplier_name,
            (select min(b.expiry_date) from product_batches b
              where b.product_id = p.id and b.quantity > 0) as nearest_expiry,
            round(p.stock_qty * p.cost_price, 2) as stock_value,
            round(((p.price - p.cost_price) / nullif(p.price, 0)) * 100, 1) as margin_pct
     from products p left join suppliers s on s.id = p.supplier_id
     where p.company_id = $1 and p.is_active = true
       and ($2::text is null or p.name ilike '%' || $2 || '%' or p.sku ilike '%' || $2 || '%' or p.barcode = $2)
       and ($3::text is null or p.category = $3)
       and ($4::boolean is not true or p.stock_qty <= p.reorder_level)
     order by p.name asc
     limit 400`,
    [req.user.companyId, search, category, low],
  );
  res.json({ products: rows });
}));

router.get('/meta', ah(async (req, res) => {
  const { rows } = await query(
    `select category, count(*)::int as products, coalesce(sum(stock_qty),0)::int as units
     from products where company_id = $1 and is_active = true
     group by category order by products desc`,
    [req.user.companyId],
  );
  res.json({ categories: rows });
}));

router.get('/barcode/:code', ah(async (req, res) => {
  const { rows } = await query(
    `select * from products
     where company_id = $1 and (barcode = $2 or lower(sku) = lower($2)) and is_active = true
     limit 1`,
    [req.user.companyId, req.params.code],
  );
  if (!rows.length) throw new HttpError(404, 'No product matches that barcode');
  res.json({ product: rows[0] });
}));

router.get('/:id', ah(async (req, res) => {
  const productRes = await query(
    `select p.*, s.name as supplier_name
     from products p left join suppliers s on s.id = p.supplier_id
     where p.id = $1 and p.company_id = $2`,
    [req.params.id, req.user.companyId],
  );
  if (!productRes.rowCount) throw new HttpError(404, 'Product not found');

  const [batches, movements] = await Promise.all([
    query(
      `select * from product_batches where product_id = $1 and quantity > 0 order by expiry_date nulls last`,
      [req.params.id],
    ),
    query(
      `select sm.*, u.name as user_name from stock_movements sm
       left join users u on u.id = sm.user_id
       where sm.product_id = $1 order by sm.created_at desc limit 30`,
      [req.params.id],
    ),
  ]);

  res.json({ product: productRes.rows[0], batches: batches.rows, movements: movements.rows });
}));

router.post('/', ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(120),
    sku: z.string().trim().max(60).optional(),
    category: z.string().trim().max(60).optional(),
    unit: z.string().trim().max(20).optional(),
    barcode: z.string().trim().max(60).optional().nullable(),
    costPrice: z.coerce.number().min(0).default(0),
    price: z.coerce.number().min(0).default(0),
    stockQty: z.coerce.number().int().min(0).default(0),
    reorderLevel: z.coerce.number().int().min(0).default(5),
    expiryTracked: z.boolean().default(true),
    expiryDate: z.string().optional().nullable(),
    supplierId: z.string().uuid().optional().nullable(),
    imageUrl: z.string().url().optional().nullable(),
  }).parse(req.body);

  const branchId = req.user.branchId || (await defaultBranchId(req.user.companyId));
  const sku = body.sku || `SKU-${Math.random().toString(36).slice(2, 7).toUpperCase()}`;

  const product = await tx(async (client) => {
    const { rows } = await client.query(
      `insert into products
        (company_id, supplier_id, sku, name, category, unit, barcode, cost_price, price,
         stock_qty, reorder_level, expiry_tracked, image_url)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning *`,
      [req.user.companyId, body.supplierId || null, sku, body.name, body.category || 'General',
        body.unit || 'pcs', body.barcode || null, body.costPrice, body.price, body.stockQty,
        body.reorderLevel, body.expiryTracked, body.imageUrl || null],
    );
    const created = rows[0];

    if (body.stockQty > 0) {
      await client.query(
        `insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
         values ($1,$2,$3,$4,$5,$6)`,
        [req.user.companyId, created.id, branchId, `OPEN-${sku}`, body.stockQty, body.expiryDate || null],
      );
      await client.query(
        `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
         values ($1,$2,$3,'in',$4,$5,'Opening stock',$6)`,
        [req.user.companyId, created.id, branchId, body.stockQty, `OPEN-${sku}`, req.user.id],
      );
    }

    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: 'product.created',
      entity: 'product',
      entityId: created.id,
      meta: { name: created.name, stock: body.stockQty },
    });

    return created;
  });

  res.status(201).json({ product });
}));

router.patch('/:id', ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(120).optional(),
    sku: z.string().trim().min(1).max(60).optional(),
    category: z.string().trim().max(60).optional(),
    unit: z.string().trim().max(20).optional(),
    barcode: z.string().trim().max(60).optional().nullable(),
    costPrice: z.coerce.number().min(0).optional(),
    price: z.coerce.number().min(0).optional(),
    reorderLevel: z.coerce.number().int().min(0).optional(),
    expiryTracked: z.boolean().optional(),
    supplierId: z.string().uuid().nullable().optional(),
    imageUrl: z.string().url().nullable().optional(),
  }).parse(req.body);

  const sets = [];
  const values = [req.params.id, req.user.companyId];
  for (const [key, column] of Object.entries(FIELDS)) {
    if (body[key] !== undefined) {
      values.push(body[key]);
      sets.push(`${column} = $${values.length}`);
    }
  }
  if (!sets.length) throw new HttpError(400, 'Nothing to update');

  const { rows } = await query(
    `update products set ${sets.join(', ')}, updated_at = now()
     where id = $1 and company_id = $2 returning *`,
    values,
  );
  if (!rows.length) throw new HttpError(404, 'Product not found');

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'product.updated',
    entity: 'product',
    entityId: req.params.id,
    meta: body,
  });

  res.json({ product: rows[0] });
}));

router.delete('/:id', ah(async (req, res) => {
  const { rowCount } = await query(
    'update products set is_active = false, updated_at = now() where id = $1 and company_id = $2',
    [req.params.id, req.user.companyId],
  );
  if (!rowCount) throw new HttpError(404, 'Product not found');
  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'product.archived',
    entity: 'product',
    entityId: req.params.id,
  });
  res.json({ ok: true });
}));

/** Manual stock in / out / adjust / damage / return. */
router.post('/:id/adjust', ah(async (req, res) => {
  const body = z.object({
    type: z.enum(['in', 'out', 'adjust', 'damage', 'return']),
    qty: z.coerce.number().int().min(0),
    expiryDate: z.string().optional().nullable(),
    batchNo: z.string().trim().max(40).optional().nullable(),
    note: z.string().trim().max(300).optional().nullable(),
  }).parse(req.body);

  const result = await tx(async (client) => {
    const { rows } = await client.query(
      'select * from products where id = $1 and company_id = $2 for update',
      [req.params.id, req.user.companyId],
    );
    if (!rows.length) throw new HttpError(404, 'Product not found');
    const product = rows[0];
    const branchId = req.user.branchId || (await defaultBranchId(req.user.companyId));

    let delta;
    if (body.type === 'adjust') delta = body.qty - product.stock_qty;
    else if (body.type === 'in' || body.type === 'return') delta = body.qty;
    else delta = -body.qty;

    if (delta === 0) return { product, delta: 0 };
    if (product.stock_qty + delta < 0) {
      throw new HttpError(400, `Only ${product.stock_qty} ${product.unit} available`);
    }

    const updated = (await client.query(
      'update products set stock_qty = stock_qty + $1, updated_at = now() where id = $2 returning *',
      [delta, product.id],
    )).rows[0];

    if (delta > 0) {
      await client.query(
        `insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
         values ($1,$2,$3,$4,$5,$6)`,
        [req.user.companyId, product.id, branchId, body.batchNo || `ADJ-${Date.now().toString(36).toUpperCase()}`,
          delta, body.expiryDate || null],
      );
    } else {
      let remaining = -delta;
      const batches = await client.query(
        `select * from product_batches where product_id = $1 and quantity > 0
         order by (branch_id is not distinct from $2) desc, expiry_date nulls last, received_at
         for update`,
        [product.id, branchId],
      );
      for (const batch of batches.rows) {
        if (remaining <= 0) break;
        const take = Math.min(batch.quantity, remaining);
        await client.query('update product_batches set quantity = quantity - $1 where id = $2', [take, batch.id]);
        remaining -= take;
      }
    }

    const movementType = body.type === 'adjust' ? (delta > 0 ? 'in' : 'out') : body.type;
    await client.query(
      `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8)`,
      [req.user.companyId, product.id, branchId, movementType, delta,
        body.batchNo || 'MANUAL', body.note || `Manual ${body.type}`, req.user.id],
    );

    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: `stock.${body.type}`,
      entity: 'product',
      entityId: product.id,
      meta: { name: product.name, delta, note: body.note || null },
    });

    return { product: updated, delta };
  });

  res.json(result);
}));

export default router;
```

## `backend\src\routes\sales.js`

```javascript
import { Router } from 'express';
import { z } from 'zod';
import { query } from '../db.js';
import { auth } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { createSale } from '../services/sales.js';
import { buildInvoicePdf } from '../services/invoice.js';

const router = Router();
router.use(auth);

router.post('/', ah(async (req, res) => {
  const body = z.object({
    items: z.array(z.object({
      productId: z.string().uuid(),
      qty: z.coerce.number().int().positive(),
      price: z.coerce.number().min(0).optional().nullable(),
    })).min(1),
    discount: z.coerce.number().min(0).default(0),
    taxRate: z.coerce.number().min(0).max(100).default(0),
    paymentMethod: z.string().trim().max(30).default('cash'),
    customerName: z.string().trim().max(120).optional(),
    customerPhone: z.string().trim().max(30).optional().nullable(),
    clientRef: z.string().trim().max(120).optional().nullable(),
    note: z.string().trim().max(300).optional().nullable(),
    branchId: z.string().uuid().optional().nullable(),
  }).parse(req.body);

  const result = await createSale({
    companyId: req.user.companyId,
    branchId: body.branchId || req.user.branchId || null,
    userId: req.user.id,
    items: body.items,
    discount: body.discount,
    taxRate: body.taxRate,
    paymentMethod: body.paymentMethod,
    customerName: body.customerName,
    customerPhone: body.customerPhone,
    clientRef: body.clientRef,
    note: body.note,
    channel: 'pos',
  });

  res.status(201).json(result);
}));

router.get('/', ah(async (req, res) => {
  const limit = Math.min(Number(req.query.limit) || 100, 300);
  const { rows } = await query(
    `select s.*, u.name as sold_by_name, b.name as branch_name,
            (select count(*)::int from sale_items si where si.sale_id = s.id) as item_count
     from sales s
     left join users u on u.id = s.sold_by
     left join branches b on b.id = s.branch_id
     where s.company_id = $1
     order by s.created_at desc limit $2`,
    [req.user.companyId, limit],
  );
  res.json({ sales: rows });
}));

router.get('/:id', ah(async (req, res) => {
  const saleRes = await query(
    `select s.*, u.name as sold_by_name, b.name as branch_name
     from sales s left join users u on u.id = s.sold_by
     left join branches b on b.id = s.branch_id
     where s.id = $1 and s.company_id = $2`,
    [req.params.id, req.user.companyId],
  );
  if (!saleRes.rowCount) throw new HttpError(404, 'Sale not found');
  const items = await query('select * from sale_items where sale_id = $1 order by id', [req.params.id]);
  res.json({ sale: saleRes.rows[0], items: items.rows });
}));

router.get('/:id/invoice.pdf', ah(async (req, res) => {
  const saleRes = await query(
    `select s.*, b.name as branch_name, b.address as branch_address, b.phone as branch_phone
     from sales s left join branches b on b.id = s.branch_id
     where s.id = $1 and s.company_id = $2`,
    [req.params.id, req.user.companyId],
  );
  if (!saleRes.rowCount) throw new HttpError(404, 'Sale not found');
  const sale = saleRes.rows[0];

  const [items, company] = await Promise.all([
    query('select * from sale_items where sale_id = $1 order by id', [sale.id]),
    query('select * from companies where id = $1', [req.user.companyId]),
  ]);

  const buffer = await buildInvoicePdf({
    sale,
    items: items.rows,
    company: company.rows[0],
    branch: { name: sale.branch_name },
  });

  res.setHeader('Content-Type', 'application/pdf');
  res.setHeader('Content-Disposition', `attachment; filename="${sale.invoice_no}.pdf"`);
  res.send(buffer);
}));

export default router;
```

## `backend\src\routes\suppliers.js`

```javascript
import { Router } from 'express';
import { z } from 'zod';
import { query, tx } from '../db.js';
import { auth, adminOnly } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';

const router = Router();
router.use(auth);

router.get('/', ah(async (req, res) => {
  const { rows } = await query(
    `select s.*,
       (select count(*)::int from products p where p.supplier_id = s.id and p.is_active) as products,
       (select count(*)::int from products p where p.supplier_id = s.id and p.is_active
          and p.stock_qty <= p.reorder_level) as low_stock
     from suppliers s where s.company_id = $1 order by s.name`,
    [req.user.companyId],
  );
  res.json({ suppliers: rows });
}));

router.post('/', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(120),
    contactName: z.string().trim().max(80).optional().nullable(),
    email: z.string().trim().email().optional().nullable().or(z.literal('')),
    phone: z.string().trim().max(30).optional().nullable(),
    whatsapp: z.string().trim().max(30).optional().nullable(),
    address: z.string().trim().max(200).optional().nullable(),
    leadTimeDays: z.coerce.number().int().min(0).max(120).default(3),
    notes: z.string().trim().max(400).optional().nullable(),
  }).parse(req.body);

  const { rows } = await query(
    `insert into suppliers (company_id, name, contact_name, email, phone, whatsapp, address, lead_time_days, notes)
     values ($1,$2,$3,$4,$5,$6,$7,$8,$9) returning *`,
    [req.user.companyId, body.name, body.contactName || null, body.email || null, body.phone || null,
      body.whatsapp || null, body.address || null, body.leadTimeDays, body.notes || null],
  );

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'supplier.created',
    entity: 'supplier',
    entityId: rows[0].id,
    meta: { name: body.name },
  });

  res.status(201).json({ supplier: rows[0] });
}));

router.patch('/:id', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(120).optional(),
    contactName: z.string().trim().max(80).optional().nullable(),
    email: z.string().trim().email().optional().nullable().or(z.literal('')),
    phone: z.string().trim().max(30).optional().nullable(),
    whatsapp: z.string().trim().max(30).optional().nullable(),
    address: z.string().trim().max(200).optional().nullable(),
    leadTimeDays: z.coerce.number().int().min(0).max(120).optional(),
    notes: z.string().trim().max(400).optional().nullable(),
  }).parse(req.body);

  const { rows } = await query(
    `update suppliers set
       name = coalesce($3, name),
       contact_name = coalesce($4, contact_name),
       email = coalesce($5, email),
       phone = coalesce($6, phone),
       whatsapp = coalesce($7, whatsapp),
       address = coalesce($8, address),
       lead_time_days = coalesce($9, lead_time_days),
       notes = coalesce($10, notes)
     where id = $1 and company_id = $2 returning *`,
    [req.params.id, req.user.companyId, body.name || null, body.contactName ?? null, body.email || null,
      body.phone ?? null, body.whatsapp ?? null, body.address ?? null, body.leadTimeDays ?? null, body.notes ?? null],
  );
  if (!rows.length) throw new HttpError(404, 'Supplier not found');
  res.json({ supplier: rows[0] });
}));

router.delete('/:id', adminOnly, ah(async (req, res) => {
  const { rowCount } = await query(
    'delete from suppliers where id = $1 and company_id = $2',
    [req.params.id, req.user.companyId],
  );
  if (!rowCount) throw new HttpError(404, 'Supplier not found');
  res.json({ ok: true });
}));

/** Low-stock products grouped with a sensible reorder quantity. */
router.get('/reorder/suggestions', ah(async (req, res) => {
  const { rows } = await query(
    `select p.id, p.name, p.sku, p.stock_qty, p.reorder_level, p.cost_price, p.unit,
            s.id as supplier_id, s.name as supplier_name, s.whatsapp, s.lead_time_days,
            greatest(p.reorder_level * 2 - p.stock_qty, 5) as suggested_qty
     from products p left join suppliers s on s.id = p.supplier_id
     where p.company_id = $1 and p.is_active = true and p.stock_qty <= p.reorder_level
     order by (p.stock_qty::float / greatest(p.reorder_level, 1)) asc
     limit 100`,
    [req.user.companyId],
  );
  res.json({ suggestions: rows });
}));

/* ---------------- Purchase orders ---------------- */

router.get('/purchase-orders/list', ah(async (req, res) => {
  const { rows } = await query(
    `select po.*, s.name as supplier_name, b.name as branch_name,
       (select count(*)::int from purchase_order_items i where i.po_id = po.id) as item_count
     from purchase_orders po
     left join suppliers s on s.id = po.supplier_id
     left join branches b on b.id = po.branch_id
     where po.company_id = $1 order by po.created_at desc limit 100`,
    [req.user.companyId],
  );
  res.json({ purchaseOrders: rows });
}));

router.get('/purchase-orders/:id', ah(async (req, res) => {
  const po = await query(
    `select po.*, s.name as supplier_name from purchase_orders po
     left join suppliers s on s.id = po.supplier_id
     where po.id = $1 and po.company_id = $2`,
    [req.params.id, req.user.companyId],
  );
  if (!po.rowCount) throw new HttpError(404, 'Purchase order not found');
  const items = await query(
    `select i.*, p.name, p.sku, p.unit from purchase_order_items i
     left join products p on p.id = i.product_id where i.po_id = $1`,
    [req.params.id],
  );
  res.json({ purchaseOrder: po.rows[0], items: items.rows });
}));

router.post('/purchase-orders', adminOnly, ah(async (req, res) => {
  const body = z.object({
    supplierId: z.string().uuid().nullable().optional(),
    branchId: z.string().uuid().nullable().optional(),
    expectedDate: z.string().optional().nullable(),
    notes: z.string().trim().max(400).optional().nullable(),
    items: z.array(z.object({
      productId: z.string().uuid(),
      qty: z.coerce.number().int().positive(),
      unitCost: z.coerce.number().min(0).optional(),
    })).min(1),
  }).parse(req.body);

  const result = await tx(async (client) => {
    const count = await client.query(
      'select count(*)::int as n from purchase_orders where company_id = $1',
      [req.user.companyId],
    );
    const poNo = `PO-${new Date().toISOString().slice(2, 10).replace(/-/g, '')}-${String(count.rows[0].n + 1).padStart(3, '0')}`;

    let total = 0;
    for (const item of body.items) {
      if (item.unitCost === undefined) {
        const p = await client.query('select cost_price from products where id = $1 and company_id = $2',
          [item.productId, req.user.companyId]);
        total += (p.rows[0]?.cost_price || 0) * item.qty;
      } else {
        total += item.unitCost * item.qty;
      }
    }

    const po = (await client.query(
      `insert into purchase_orders (company_id, supplier_id, branch_id, po_no, expected_date, total, notes, created_by)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning *`,
      [req.user.companyId, body.supplierId || null, body.branchId || req.user.branchId || null,
        poNo, body.expectedDate || null, Math.round(total * 100) / 100, body.notes || null, req.user.id],
    )).rows[0];

    for (const item of body.items) {
      let unitCost = item.unitCost;
      if (unitCost === undefined) {
        const p = await client.query('select cost_price from products where id = $1 and company_id = $2',
          [item.productId, req.user.companyId]);
        unitCost = p.rows[0]?.cost_price || 0;
      }
      await client.query(
        'insert into purchase_order_items (po_id, product_id, qty, unit_cost) values ($1,$2,$3,$4)',
        [po.id, item.productId, item.qty, unitCost],
      );
    }

    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: 'purchase_order.created',
      entity: 'purchase_order',
      entityId: po.id,
      meta: { poNo, total: po.total },
    });

    return po;
  });

  res.status(201).json({ purchaseOrder: result });
}));

router.patch('/purchase-orders/:id/receive', adminOnly, ah(async (req, res) => {
  const body = z.object({
    expiryDate: z.string().optional().nullable(),
  }).parse(req.body);

  const result = await tx(async (client) => {
    const poRes = await client.query(
      'select * from purchase_orders where id = $1 and company_id = $2 for update',
      [req.params.id, req.user.companyId],
    );
    if (!poRes.rowCount) throw new HttpError(404, 'Purchase order not found');
    const po = poRes.rows[0];
    if (po.status === 'received') throw new HttpError(400, 'This order was already received');

    const items = await client.query('select * from purchase_order_items where po_id = $1', [po.id]);
    const branchId = po.branch_id || req.user.branchId;

    for (const item of items.rows) {
      if (!item.product_id) continue;
      await client.query(
        'update products set stock_qty = stock_qty + $1, cost_price = $2, updated_at = now() where id = $3',
        [item.qty, item.unit_cost, item.product_id],
      );
      await client.query(
        `insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
         values ($1,$2,$3,$4,$5,$6)`,
        [req.user.companyId, item.product_id, branchId, `${po.po_no}-${item.id.slice(0, 4)}`,
          item.qty, body.expiryDate || null],
      );
      await client.query(
        `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
         values ($1,$2,$3,'in',$4,$5,'Purchase order received',$6)`,
        [req.user.companyId, item.product_id, branchId, item.qty, po.po_no, req.user.id],
      );
    }

    await client.query(`update purchase_orders set status = 'received' where id = $1`, [po.id]);
    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: 'purchase_order.received',
      entity: 'purchase_order',
      entityId: po.id,
      meta: { poNo: po.po_no, items: items.rowCount },
    });

    return { ...po, status: 'received' };
  });

  res.json({ purchaseOrder: result });
}));

export default router;
```

## `backend\src\routes\branches.js`

```javascript
import { Router } from 'express';
import { z } from 'zod';
import { query, tx } from '../db.js';
import { auth, adminOnly } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';

const router = Router();
router.use(auth);

router.get('/', ah(async (req, res) => {
  const { rows } = await query(
    `select b.*,
       (select coalesce(sum(pb.quantity),0)::int from product_batches pb where pb.branch_id = b.id) as units,
       (select count(distinct pb.product_id)::int from product_batches pb where pb.branch_id = b.id and pb.quantity > 0) as products,
       (select count(*)::int from users u where u.branch_id = b.id and u.is_active) as staff
     from branches b where b.company_id = $1
     order by b.is_default desc, b.name`,
    [req.user.companyId],
  );
  res.json({ branches: rows });
}));

router.post('/', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80),
    address: z.string().trim().max(200).optional().nullable(),
    phone: z.string().trim().max(30).optional().nullable(),
  }).parse(req.body);

  const { rows } = await query(
    `insert into branches (company_id, name, address, phone) values ($1,$2,$3,$4) returning *`,
    [req.user.companyId, body.name, body.address || null, body.phone || null],
  );
  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'branch.created',
    entity: 'branch',
    entityId: rows[0].id,
    meta: { name: body.name },
  });
  res.status(201).json({ branch: rows[0] });
}));

router.patch('/:id', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80).optional(),
    address: z.string().trim().max(200).optional().nullable(),
    phone: z.string().trim().max(30).optional().nullable(),
  }).parse(req.body);

  const { rows } = await query(
    `update branches set
       name = coalesce($3, name),
       address = coalesce($4, address),
       phone = coalesce($5, phone)
     where id = $1 and company_id = $2 returning *`,
    [req.params.id, req.user.companyId, body.name || null, body.address ?? null, body.phone ?? null],
  );
  if (!rows.length) throw new HttpError(404, 'Branch not found');
  res.json({ branch: rows[0] });
}));

export default router;

/* ================= Stock transfers ================= */

export const transferRouter = Router();
transferRouter.use(auth);

transferRouter.get('/', ah(async (req, res) => {
  const { rows } = await query(
    `select t.*, fb.name as from_branch_name, tb.name as to_branch_name, u.name as created_by_name,
       (select coalesce(sum(qty),0)::int from transfer_items ti where ti.transfer_id = t.id) as total_qty,
       (select count(*)::int from transfer_items ti where ti.transfer_id = t.id) as item_count
     from transfers t
     left join branches fb on fb.id = t.from_branch
     left join branches tb on tb.id = t.to_branch
     left join users u on u.id = t.created_by
     where t.company_id = $1 order by t.created_at desc limit 100`,
    [req.user.companyId],
  );
  res.json({ transfers: rows });
}));

transferRouter.get('/:id', ah(async (req, res) => {
  const t = await query(
    `select t.*, fb.name as from_branch_name, tb.name as to_branch_name
     from transfers t left join branches fb on fb.id = t.from_branch
     left join branches tb on tb.id = t.to_branch
     where t.id = $1 and t.company_id = $2`,
    [req.params.id, req.user.companyId],
  );
  if (!t.rowCount) throw new HttpError(404, 'Transfer not found');
  const items = await query(
    `select ti.*, p.name, p.sku, p.unit from transfer_items ti
     left join products p on p.id = ti.product_id where ti.transfer_id = $1`,
    [req.params.id],
  );
  res.json({ transfer: t.rows[0], items: items.rows });
}));

transferRouter.post('/', ah(async (req, res) => {
  const body = z.object({
    fromBranch: z.string().uuid(),
    toBranch: z.string().uuid(),
    note: z.string().trim().max(300).optional().nullable(),
    items: z.array(z.object({
      productId: z.string().uuid(),
      qty: z.coerce.number().int().positive(),
    })).min(1),
  }).parse(req.body);

  if (body.fromBranch === body.toBranch) throw new HttpError(400, 'Choose two different branches');

  const result = await tx(async (client) => {
    const branches = await client.query(
      'select id from branches where company_id = $1 and id = any($2::uuid[])',
      [req.user.companyId, [body.fromBranch, body.toBranch]],
    );
    if (branches.rowCount !== 2) throw new HttpError(400, 'Invalid branch selection');

    const transfer = (await client.query(
      `insert into transfers (company_id, from_branch, to_branch, note, created_by)
       values ($1,$2,$3,$4,$5) returning *`,
      [req.user.companyId, body.fromBranch, body.toBranch, body.note || null, req.user.id],
    )).rows[0];

    for (const item of body.items) {
      await client.query(
        'insert into transfer_items (transfer_id, product_id, qty) values ($1,$2,$3)',
        [transfer.id, item.productId, item.qty],
      );
    }

    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: 'transfer.created',
      entity: 'transfer',
      entityId: transfer.id,
      meta: { items: body.items.length },
    });

    return transfer;
  });

  res.status(201).json({ transfer: result });
}));

transferRouter.patch('/:id/complete', ah(async (req, res) => {
  const result = await tx(async (client) => {
    const tRes = await client.query(
      'select * from transfers where id = $1 and company_id = $2 for update',
      [req.params.id, req.user.companyId],
    );
    if (!tRes.rowCount) throw new HttpError(404, 'Transfer not found');
    const transfer = tRes.rows[0];
    if (transfer.status !== 'pending') throw new HttpError(400, `This transfer is already ${transfer.status}`);

    const items = await client.query('select * from transfer_items where transfer_id = $1', [transfer.id]);

    for (const item of items.rows) {
      const available = await client.query(
        `select coalesce(sum(quantity),0)::int as qty from product_batches
         where product_id = $1 and branch_id = $2 and quantity > 0`,
        [item.product_id, transfer.from_branch],
      );
      if (available.rows[0].qty < item.qty) {
        throw new HttpError(400, 'Not enough stock at the source branch for one of the items');
      }

      let remaining = item.qty;
      const batches = await client.query(
        `select * from product_batches
         where product_id = $1 and branch_id = $2 and quantity > 0
         order by expiry_date nulls last, received_at for update`,
        [item.product_id, transfer.from_branch],
      );

      for (const batch of batches.rows) {
        if (remaining <= 0) break;
        const take = Math.min(batch.quantity, remaining);
        await client.query('update product_batches set quantity = quantity - $1 where id = $2', [take, batch.id]);
        await client.query(
          `insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
           values ($1,$2,$3,$4,$5,$6)`,
          [req.user.companyId, item.product_id, transfer.to_branch,
            `${batch.batch_no || 'TRF'}-T${transfer.id.slice(0, 4)}`, take, batch.expiry_date],
        );
        remaining -= take;
      }

      await client.query(
        `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
         values ($1,$2,$3,'transfer_out',$4,$5,'Stock transfer out',$6)`,
        [req.user.companyId, item.product_id, transfer.from_branch, -item.qty, transfer.id, req.user.id],
      );
      await client.query(
        `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
         values ($1,$2,$3,'transfer_in',$4,$5,'Stock transfer in',$6)`,
        [req.user.companyId, item.product_id, transfer.to_branch, item.qty, transfer.id, req.user.id],
      );
    }

    await client.query(`update transfers set status = 'completed' where id = $1`, [transfer.id]);
    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: 'transfer.completed',
      entity: 'transfer',
      entityId: transfer.id,
      meta: { items: items.rowCount },
    });

    return { ...transfer, status: 'completed' };
  });

  res.json({ transfer: result });
}));

transferRouter.patch('/:id/cancel', adminOnly, ah(async (req, res) => {
  const { rows } = await query(
    `update transfers set status = 'cancelled'
     where id = $1 and company_id = $2 and status = 'pending' returning *`,
    [req.params.id, req.user.companyId],
  );
  if (!rows.length) throw new HttpError(404, 'Pending transfer not found');
  res.json({ transfer: rows[0] });
}));
```

## `backend\src\routes\reports.js`

```javascript
import { Router } from 'express';
import { query } from '../db.js';
import { auth } from '../middleware/auth.js';
import { ah } from '../utils/async.js';
import { buildWeeklyReport } from '../services/report.js';
import { discountForDays } from '../services/snapshot.js';

const router = Router();
router.use(auth);

router.get('/dashboard', ah(async (req, res) => {
  const companyId = req.user.companyId;

  const [kpis, series, topProducts, categories, lowStock, expiring, recentSales, deadStock] = await Promise.all([
    query(
      `select
         (select count(*)::int from products where company_id = $1 and is_active) as product_count,
         (select coalesce(sum(stock_qty * cost_price),0) from products where company_id = $1 and is_active) as stock_value,
         (select count(*)::int from products where company_id = $1 and is_active and stock_qty <= reorder_level) as low_stock_count,
         (select coalesce(sum(total),0) from sales where company_id = $1 and created_at >= current_date) as sales_today,
         (select coalesce(sum(total),0) from sales where company_id = $1 and created_at >= current_date - 7) as revenue_7d,
         (select coalesce(sum(total),0) from sales where company_id = $1 and created_at >= current_date - 30) as revenue_30d,
         (select coalesce(sum((si.unit_price - si.unit_cost) * si.qty),0)
            from sale_items si join sales s on s.id = si.sale_id
           where s.company_id = $1 and s.created_at >= current_date - 30) as profit_30d,
         (select count(*)::int from sales where company_id = $1 and created_at >= current_date - 30) as orders_30d,
         (select count(*)::int from product_batches b join products p on p.id = b.product_id
           where b.company_id = $1 and b.quantity > 0 and b.expiry_date is not null
             and b.expiry_date <= current_date + 30) as expiring_count,
         (select coalesce(sum(p.stock_qty * p.cost_price),0) from products p
           where p.company_id = $1 and p.stock_qty > 0
             and not exists (select 1 from sale_items si join sales s on s.id = si.sale_id
                             where si.product_id = p.id and s.created_at >= current_date - 60)) as dead_stock_value,
         (select count(*)::int from users where company_id = $1 and is_active) as staff_count`,
      [companyId],
    ),
    query(
      `select d::date as date,
              coalesce(sum(s.total),0) as revenue,
              count(s.id)::int as orders
       from generate_series(current_date - 29, current_date, interval '1 day') d
       left join sales s on s.company_id = $1
         and s.created_at >= d and s.created_at < d + interval '1 day'
       group by d order by d`,
      [companyId],
    ),
    query(
      `select si.name_snapshot as name, sum(si.qty)::int as units,
              round(sum(si.line_total),2) as revenue,
              round(sum((si.unit_price - si.unit_cost) * si.qty),2) as profit
       from sale_items si join sales s on s.id = si.sale_id
       where s.company_id = $1 and s.created_at >= current_date - 30
       group by si.name_snapshot order by revenue desc limit 6`,
      [companyId],
    ),
    query(
      `select category, count(*)::int as products, coalesce(sum(stock_qty),0)::int as units,
              round(coalesce(sum(stock_qty * cost_price),0),2) as value
       from products where company_id = $1 and is_active
       group by category order by value desc limit 8`,
      [companyId],
    ),
    query(
      `select id, name, sku, stock_qty, reorder_level, unit, price, cost_price
       from products where company_id = $1 and is_active and stock_qty <= reorder_level
       order by (stock_qty::float / greatest(reorder_level,1)) asc limit 8`,
      [companyId],
    ),
    query(
      `select b.id, b.batch_no, b.quantity, b.expiry_date,
              (b.expiry_date - current_date) as days_left,
              p.id as product_id, p.name, p.sku, p.price
       from product_batches b join products p on p.id = b.product_id
       where b.company_id = $1 and b.quantity > 0 and b.expiry_date is not null
         and b.expiry_date <= current_date + 30
       order by b.expiry_date asc limit 8`,
      [companyId],
    ),
    query(
      `select s.id, s.invoice_no, s.customer_name, s.total, s.payment_method, s.channel,
              s.created_at, u.name as sold_by_name,
              (select count(*)::int from sale_items si where si.sale_id = s.id) as item_count
       from sales s left join users u on u.id = s.sold_by
       where s.company_id = $1 order by s.created_at desc limit 6`,
      [companyId],
    ),
    query(
      `select p.id, p.name, p.sku, p.stock_qty, p.cost_price,
              round(p.stock_qty * p.cost_price,2) as capital
       from products p where p.company_id = $1 and p.stock_qty > 0
         and not exists (select 1 from sale_items si join sales s on s.id = si.sale_id
                         where si.product_id = p.id and s.created_at >= current_date - 60)
       order by capital desc limit 6`,
      [companyId],
    ),
  ]);

  res.json({
    kpis: kpis.rows[0],
    series: series.rows,
    topProducts: topProducts.rows,
    categories: categories.rows,
    lowStock: lowStock.rows,
    expiring: expiring.rows.map((b) => ({ ...b, suggested_discount: discountForDays(b.days_left) })),
    recentSales: recentSales.rows,
    deadStock: deadStock.rows,
  });
}));

router.get('/profit', ah(async (req, res) => {
  const { rows } = await query(
    `select p.id, p.name, p.sku, p.category, p.stock_qty, p.price, p.cost_price,
            round(((p.price - p.cost_price) / nullif(p.price,0)) * 100, 1) as margin_pct,
            coalesce(x.units,0)::int as units_30d,
            coalesce(x.revenue,0) as revenue_30d,
            coalesce(x.profit,0) as profit_30d
     from products p
     left join (
       select si.product_id, sum(si.qty) as units, sum(si.line_total) as revenue,
              sum((si.unit_price - si.unit_cost) * si.qty) as profit
       from sale_items si join sales s on s.id = si.sale_id
       where s.company_id = $1 and s.created_at >= current_date - 30
       group by si.product_id
     ) x on x.product_id = p.id
     where p.company_id = $1 and p.is_active
     order by coalesce(x.profit,0) desc, p.name`,
    [req.user.companyId],
  );
  res.json({ products: rows });
}));

router.get('/dead-stock', ah(async (req, res) => {
  const days = Math.min(Math.max(Number(req.query.days) || 60, 7), 365);
  const { rows } = await query(
    `select p.id, p.name, p.sku, p.category, p.stock_qty, p.cost_price, p.price,
            round(p.stock_qty * p.cost_price,2) as capital,
            (select max(s.created_at) from sale_items si join sales s on s.id = si.sale_id
              where si.product_id = p.id) as last_sold
     from products p
     where p.company_id = $1 and p.is_active and p.stock_qty > 0
       and not exists (select 1 from sale_items si join sales s on s.id = si.sale_id
                       where si.product_id = p.id and s.created_at >= current_date - ($2::int * interval '1 day'))
     order by capital desc`,
    [req.user.companyId, days],
  );
  const capital = rows.reduce((sum, r) => sum + Number(r.capital), 0);
  res.json({ products: rows, capital: Math.round(capital * 100) / 100, windowDays: days });
}));

router.get('/expiring', ah(async (req, res) => {
  const days = Math.min(Math.max(Number(req.query.days) || 30, 1), 180);
  const { rows } = await query(
    `select b.id, b.batch_no, b.quantity, b.expiry_date,
            (b.expiry_date - current_date) as days_left,
            p.id as product_id, p.name, p.sku, p.category, p.price, p.cost_price,
            br.name as branch_name
     from product_batches b
     join products p on p.id = b.product_id
     left join branches br on br.id = b.branch_id
     where b.company_id = $1 and b.quantity > 0 and b.expiry_date is not null
       and b.expiry_date <= current_date + ($2::int * interval '1 day')
     order by b.expiry_date asc`,
    [req.user.companyId, days],
  );
  res.json({
    batches: rows.map((b) => ({
      ...b,
      suggested_discount: discountForDays(b.days_left),
      at_risk_value: Math.round(b.price * b.quantity * 100) / 100,
    })),
    windowDays: days,
  });
}));

router.get('/weekly', ah(async (req, res) => {
  const { rows } = await query(
    `select * from reports where company_id = $1 and kind = 'weekly'
     order by created_at desc limit 1`,
    [req.user.companyId],
  );
  res.json({ report: rows[0] || null });
}));

router.post('/weekly', ah(async (req, res) => {
  const report = await buildWeeklyReport(req.user.companyId);
  res.status(201).json({ report });
}));

/* ---------------- CSV export ---------------- */

const escapeCsv = (value) => {
  const text = value === null || value === undefined ? '' : String(value);
  return /[",\n]/.test(text) ? `"${text.replace(/"/g, '""')}"` : text;
};

function toCsv(rows, columns) {
  const head = columns.map((c) => escapeCsv(c.label)).join(',');
  const body = rows.map((row) => columns.map((c) => escapeCsv(typeof c.value === 'function' ? c.value(row) : row[c.key])).join(','));
  return `\uFEFF${[head, ...body].join('\r\n')}`;
}

router.get('/export', ah(async (req, res) => {
  const type = String(req.query.type || 'products');
  let rows;
  let columns;
  let filename;

  if (type === 'sales') {
    rows = (await query(
      `select s.invoice_no, s.created_at, s.customer_name, s.customer_phone, s.channel,
              s.payment_method, s.status, s.subtotal, s.discount, s.tax, s.total,
              u.name as sold_by, b.name as branch_name,
              (select count(*)::int from sale_items si where si.sale_id = s.id) as items
       from sales s left join users u on u.id = s.sold_by
       left join branches b on b.id = s.branch_id
       where s.company_id = $1 order by s.created_at desc limit 5000`,
      [req.user.companyId],
    )).rows;
    columns = [
      { key: 'invoice_no', label: 'Invoice' },
      { key: 'created_at', label: 'Date', value: (r) => new Date(r.created_at).toISOString() },
      { key: 'customer_name', label: 'Customer' },
      { key: 'customer_phone', label: 'Phone' },
      { key: 'channel', label: 'Channel' },
      { key: 'payment_method', label: 'Payment' },
      { key: 'status', label: 'Status' },
      { key: 'items', label: 'Items' },
      { key: 'subtotal', label: 'Subtotal' },
      { key: 'discount', label: 'Discount' },
      { key: 'tax', label: 'Tax' },
      { key: 'total', label: 'Total' },
      { key: 'sold_by', label: 'Sold by' },
      { key: 'branch_name', label: 'Branch' },
    ];
    filename = 'veltory-sales.csv';
  } else if (type === 'movements') {
    rows = (await query(
      `select sm.created_at, p.name as product, p.sku, sm.type, sm.qty, sm.reference,
              b.name as branch_name, u.name as user_name, sm.note
       from stock_movements sm
       join products p on p.id = sm.product_id
       left join branches b on b.id = sm.branch_id
       left join users u on u.id = sm.user_id
       where sm.company_id = $1 order by sm.created_at desc limit 5000`,
      [req.user.companyId],
    )).rows;
    columns = [
      { key: 'created_at', label: 'Date', value: (r) => new Date(r.created_at).toISOString() },
      { key: 'product', label: 'Product' },
      { key: 'sku', label: 'SKU' },
      { key: 'type', label: 'Type' },
      { key: 'qty', label: 'Qty' },
      { key: 'branch_name', label: 'Branch' },
      { key: 'reference', label: 'Reference' },
      { key: 'user_name', label: 'User' },
      { key: 'note', label: 'Note' },
    ];
    filename = 'veltory-stock-movements.csv';
  } else if (type === 'incidents') {
    rows = (await query(
      `select i.created_at, p.name as product, p.sku, i.type, i.qty, i.reason,
              i.refund_amount, b.name as branch_name, u.name as user_name
       from incidents i
       left join products p on p.id = i.product_id
       left join branches b on b.id = i.branch_id
       left join users u on u.id = i.user_id
       where i.company_id = $1 order by i.created_at desc limit 5000`,
      [req.user.companyId],
    )).rows;
    columns = [
      { key: 'created_at', label: 'Date', value: (r) => new Date(r.created_at).toISOString() },
      { key: 'product', label: 'Product' },
      { key: 'sku', label: 'SKU' },
      { key: 'type', label: 'Type' },
      { key: 'qty', label: 'Qty' },
      { key: 'reason', label: 'Reason' },
      { key: 'refund_amount', label: 'Refund' },
      { key: 'branch_name', label: 'Branch' },
      { key: 'user_name', label: 'User' },
    ];
    filename = 'veltory-incidents.csv';
  } else {
    rows = (await query(
      `select p.sku, p.name, p.category, p.unit, p.stock_qty, p.reorder_level,
              p.cost_price, p.price, p.barcode, p.expiry_tracked,
              round(p.stock_qty * p.cost_price,2) as stock_value,
              round(((p.price - p.cost_price) / nullif(p.price,0)) * 100,1) as margin_pct,
              (select min(b.expiry_date) from product_batches b
                where b.product_id = p.id and b.quantity > 0) as nearest_expiry,
              s.name as supplier_name
       from products p left join suppliers s on s.id = p.supplier_id
       where p.company_id = $1 and p.is_active order by p.name`,
      [req.user.companyId],
    )).rows;
    columns = [
      { key: 'sku', label: 'SKU' },
      { key: 'name', label: 'Name' },
      { key: 'category', label: 'Category' },
      { key: 'unit', label: 'Unit' },
      { key: 'stock_qty', label: 'Stock' },
      { key: 'reorder_level', label: 'Reorder level' },
      { key: 'cost_price', label: 'Cost price' },
      { key: 'price', label: 'Selling price' },
      { key: 'margin_pct', label: 'Margin %' },
      { key: 'stock_value', label: 'Stock value' },
      { key: 'nearest_expiry', label: 'Nearest expiry' },
      { key: 'barcode', label: 'Barcode' },
      { key: 'supplier_name', label: 'Supplier' },
    ];
    filename = 'veltory-products.csv';
  }

  res.setHeader('Content-Type', 'text/csv; charset=utf-8');
  res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
  res.send(toCsv(rows, columns));
}));

export default router;
```

## `backend\src\routes\ai.js`

```javascript
import { Router } from 'express';
import { query } from '../db.js';
import { auth } from '../middleware/auth.js';
import { ah } from '../utils/async.js';
import { getSnapshot, formatMoney, discountForDays } from '../services/snapshot.js';
import { forecastProduct, totalForecast } from '../services/forecast.js';
import { answerQuestion } from '../services/ai.js';
import { z } from 'zod';

const router = Router();
router.use(auth);

router.post('/chat', ah(async (req, res) => {
  const body = z.object({ message: z.string().trim().min(1).max(1000) }).parse(req.body);
  const company = await query('select currency from companies where id = $1', [req.user.companyId]);
  const result = await answerQuestion({
    companyId: req.user.companyId,
    message: body.message,
    currency: company.rows[0]?.currency || 'BDT',
  });
  res.json({
    answer: result.answer,
    source: result.source,
    suggestions: [
      'What should I reorder this week?',
      'Which products expire soon?',
      'What are my top sellers?',
      'How much capital is stuck in dead stock?',
    ],
  });
}));

router.get('/insights', ah(async (req, res) => {
  const snapshot = await getSnapshot(req.user.companyId);
  const currency = (await query('select currency from companies where id = $1', [req.user.companyId])).rows[0]?.currency || 'BDT';

  const expiring = snapshot.expiring.map((b) => ({
    ...b,
    suggested_discount: discountForDays(b.days_left),
    potential_recovery: Math.round(b.price * b.quantity * (1 - discountForDays(b.days_left) / 100) * 100) / 100,
  }));

  const margins = snapshot.products
    .filter((p) => p.margin_pct != null)
    .sort((a, b) => b.margin_pct - a.margin_pct);

  const actions = [];
  if (snapshot.lowStock.length) {
    actions.push(`Restock ${snapshot.lowStock.slice(0, 3).map((p) => p.name).join(', ')} before the weekend.`);
  }
  if (expiring.length) {
    actions.push(`Apply ${expiring[0].suggested_discount}% off ${expiring[0].name} — ${expiring[0].quantity} units expire in ${expiring[0].days_left} days.`);
  }
  if (snapshot.deadStock.length) {
    actions.push(`Clear ${snapshot.deadStock[0].name}: ${formatMoney(snapshot.deadStock[0].capital, currency)} tied up with no sales in 60 days.`);
  }
  if (margins.length) {
    actions.push(`Push ${margins[0].name} — your best margin at ${margins[0].margin_pct}%.`);
  }

  res.json({
    currency,
    kpis: snapshot.totals,
    expiring,
    lowStock: snapshot.lowStock,
    deadStock: snapshot.deadStock,
    topProducts: snapshot.topProducts,
    margins: { best: margins.slice(0, 3), worst: margins.slice(-3).reverse() },
    actions,
  });
}));

router.get('/forecast/:productId', ah(async (req, res) => {
  const horizon = Math.min(Math.max(Number(req.query.horizon) || 14, 7), 60);
  const productRes = await query(
    'select * from products where id = $1 and company_id = $2',
    [req.params.productId, req.user.companyId],
  );
  if (!productRes.rowCount) return res.status(404).json({ error: 'Product not found' });
  const product = productRes.rows[0];

  const result = await forecastProduct(req.user.companyId, product.id, horizon);
  const demand = totalForecast(result.forecast);
  const suggestedQty = Math.max(0, Math.ceil(demand + product.reorder_level - product.stock_qty));

  res.json({
    product: {
      id: product.id,
      name: product.name,
      sku: product.sku,
      stockQty: product.stock_qty,
      reorderLevel: product.reorder_level,
      unit: product.unit,
    },
    horizon,
    history: result.history,
    forecast: result.forecast,
    method: result.method,
    source: result.source,
    projectedDemand: demand,
    suggestedQty,
  });
}));

export default router;
```

## `backend\src\routes\ops.js`

```javascript
import { Router } from 'express';
import { z } from 'zod';
import { query, tx } from '../db.js';
import { auth, adminOnly } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { logActivity } from '../services/activity.js';
import { sendEmail, sendWhatsApp } from '../services/notify.js';

const router = Router();
router.use(auth);

/* ---------------- Activity history ---------------- */

router.get('/activity', ah(async (req, res) => {
  const limit = Math.min(Number(req.query.limit) || 80, 300);
  const { rows } = await query(
    `select a.*, u.name as user_name, u.avatar_color
     from activity_log a left join users u on u.id = a.user_id
     where a.company_id = $1 order by a.created_at desc limit $2`,
    [req.user.companyId, limit],
  );
  res.json({ activity: rows });
}));

/* ---------------- Damaged & returned stock ---------------- */

router.get('/incidents', ah(async (req, res) => {
  const { rows } = await query(
    `select i.*, p.name as product_name, p.sku, p.unit, u.name as user_name, b.name as branch_name
     from incidents i
     left join products p on p.id = i.product_id
     left join users u on u.id = i.user_id
     left join branches b on b.id = i.branch_id
     where i.company_id = $1 order by i.created_at desc limit 200`,
    [req.user.companyId],
  );
  res.json({ incidents: rows });
}));

router.post('/incidents', ah(async (req, res) => {
  const body = z.object({
    productId: z.string().uuid(),
    type: z.enum(['damage', 'return']),
    qty: z.coerce.number().int().positive(),
    reason: z.string().trim().max(300).optional().nullable(),
    refundAmount: z.coerce.number().min(0).default(0),
  }).parse(req.body);

  const incident = await tx(async (client) => {
    const productRes = await client.query(
      'select * from products where id = $1 and company_id = $2 for update',
      [body.productId, req.user.companyId],
    );
    if (!productRes.rowCount) throw new HttpError(404, 'Product not found');
    const product = productRes.rows[0];
    if (body.type === 'damage' && product.stock_qty < body.qty) {
      throw new HttpError(400, `Only ${product.stock_qty} ${product.unit} available to write off`);
    }

    const delta = body.type === 'damage' ? -body.qty : body.qty;
    await client.query(
      'update products set stock_qty = stock_qty + $1, updated_at = now() where id = $2',
      [delta, product.id],
    );

    const branchId = req.user.branchId || null;

    if (delta < 0) {
      let remaining = body.qty;
      const batches = await client.query(
        `select * from product_batches where product_id = $1 and quantity > 0
         order by expiry_date nulls last, received_at for update`,
        [product.id],
      );
      for (const batch of batches.rows) {
        if (remaining <= 0) break;
        const take = Math.min(batch.quantity, remaining);
        await client.query('update product_batches set quantity = quantity - $1 where id = $2', [take, batch.id]);
        remaining -= take;
      }
    } else {
      await client.query(
        `insert into product_batches (company_id, product_id, branch_id, batch_no, quantity, expiry_date)
         values ($1,$2,$3,$4,$5,null)`,
        [req.user.companyId, product.id, branchId, `RET-${Date.now().toString(36).toUpperCase()}`, body.qty],
      );
    }

    await client.query(
      `insert into stock_movements (company_id, product_id, branch_id, type, qty, reference, note, user_id)
       values ($1,$2,$3,$4,$5,'INCIDENT',$6,$7)`,
      [req.user.companyId, product.id, branchId, body.type, delta, body.reason || null, req.user.id],
    );

    const row = (await client.query(
      `insert into incidents (company_id, product_id, branch_id, type, qty, reason, refund_amount, user_id)
       values ($1,$2,$3,$4,$5,$6,$7,$8) returning *`,
      [req.user.companyId, product.id, branchId, body.type, body.qty, body.reason || null, body.refundAmount, req.user.id],
    )).rows[0];

    await logActivity(client, {
      companyId: req.user.companyId,
      userId: req.user.id,
      action: `incident.${body.type}`,
      entity: 'product',
      entityId: product.id,
      meta: { name: product.name, qty: body.qty, refund: body.refundAmount },
    });

    return row;
  });

  res.status(201).json({ incident });
}));

/* ---------------- Notification outbox ---------------- */

router.get('/notifications', ah(async (req, res) => {
  const { rows } = await query(
    `select * from notifications where company_id = $1 order by created_at desc limit 60`,
    [req.user.companyId],
  );
  res.json({ notifications: rows });
}));

router.post('/notifications/send', adminOnly, ah(async (req, res) => {
  const body = z.object({
    channel: z.enum(['email', 'whatsapp']),
    to: z.string().trim().min(3).max(160),
    subject: z.string().trim().max(160).optional(),
    message: z.string().trim().min(1).max(2000),
  }).parse(req.body);

  const result = body.channel === 'email'
    ? await sendEmail({ companyId: req.user.companyId, to: body.to, subject: body.subject, body: body.message })
    : await sendWhatsApp({ companyId: req.user.companyId, to: body.to, body: body.message });

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'notification.sent',
    entity: 'notification',
    meta: { channel: body.channel, to: body.to, status: result.status },
  });

  res.status(201).json({ result });
}));

export default router;
```

## `backend\src\routes\integrations.js`

```javascript
import { Router } from 'express';
import crypto from 'node:crypto';
import { z } from 'zod';
import { query } from '../db.js';
import { auth, adminOnly } from '../middleware/auth.js';
import { ah, HttpError } from '../utils/async.js';
import { createSale } from '../services/sales.js';
import { logActivity } from '../services/activity.js';

const router = Router();
router.use(auth);

const withWebhookUrl = (req, integration) => ({
  ...integration,
  webhook_url: `${req.protocol}://${req.get('host')}/api/webhooks/orders/${integration.api_key}`,
});

router.get('/', ah(async (req, res) => {
  const { rows } = await query(
    'select * from integrations where company_id = $1 order by created_at desc',
    [req.user.companyId],
  );
  res.json({ integrations: rows.map((row) => withWebhookUrl(req, row)) });
}));

router.post('/', adminOnly, ah(async (req, res) => {
  const body = z.object({
    name: z.string().trim().min(2).max(80),
    channel: z.enum(['shopify', 'woocommerce', 'custom']).default('custom'),
  }).parse(req.body);

  const apiKey = `vt_live_${crypto.randomBytes(18).toString('hex')}`;
  const { rows } = await query(
    `insert into integrations (company_id, name, channel, api_key)
     values ($1,$2,$3,$4) returning *`,
    [req.user.companyId, body.name, body.channel, apiKey],
  );

  await logActivity(query, {
    companyId: req.user.companyId,
    userId: req.user.id,
    action: 'integration.created',
    entity: 'integration',
    entityId: rows[0].id,
    meta: { name: body.name, channel: body.channel },
  });

  res.status(201).json({ integration: withWebhookUrl(req, rows[0]) });
}));

router.patch('/:id', adminOnly, ah(async (req, res) => {
  const body = z.object({ isActive: z.boolean() }).parse(req.body);
  const { rows } = await query(
    `update integrations set is_active = $3 where id = $1 and company_id = $2 returning *`,
    [req.params.id, req.user.companyId, body.isActive],
  );
  if (!rows.length) throw new HttpError(404, 'Integration not found');
  res.json({ integration: withWebhookUrl(req, rows[0]) });
}));

router.delete('/:id', adminOnly, ah(async (req, res) => {
  const { rowCount } = await query(
    'delete from integrations where id = $1 and company_id = $2',
    [req.params.id, req.user.companyId],
  );
  if (!rowCount) throw new HttpError(404, 'Integration not found');
  res.json({ ok: true });
}));

export default router;

/* ================= Public storefront webhook ================= */

export const webhookRouter = Router();

webhookRouter.post('/orders/:apiKey', ah(async (req, res) => {
  const { rows } = await query(
    'select * from integrations where api_key = $1 and is_active = true',
    [req.params.apiKey],
  );
  if (!rows.length) throw new HttpError(401, 'Invalid or inactive storefront key');
  const integration = rows[0];

  const body = z.object({
    externalId: z.string().trim().max(120).optional().nullable(),
    items: z.array(z.object({
      sku: z.string().trim().min(1).max(80),
      qty: z.coerce.number().int().positive(),
      price: z.coerce.number().min(0).optional().nullable(),
    })).min(1),
    customer: z.object({
      name: z.string().trim().max(120).optional(),
      phone: z.string().trim().max(30).optional(),
    }).optional(),
    discount: z.coerce.number().min(0).default(0),
    paymentMethod: z.string().trim().max(30).default('online'),
  }).parse(req.body);

  const items = [];
  const missing = [];
  for (const line of body.items) {
    const product = await query(
      `select * from products
       where company_id = $1 and is_active = true
         and (lower(sku) = lower($2) or barcode = $2)
       limit 1`,
      [integration.company_id, line.sku],
    );
    if (!product.rowCount) {
      missing.push(line.sku);
      continue;
    }
    items.push({
      productId: product.rows[0].id,
      qty: line.qty,
      price: line.price ?? product.rows[0].price,
    });
  }

  if (missing.length) {
    throw new HttpError(400, `Unknown SKU(s): ${missing.join(', ')}. Create them in Veltory first.`);
  }

  const branch = await query(
    'select id from branches where company_id = $1 order by is_default desc, created_at limit 1',
    [integration.company_id],
  );

  const result = await createSale({
    companyId: integration.company_id,
    branchId: branch.rows[0]?.id || null,
    userId: null,
    items,
    discount: body.discount,
    paymentMethod: body.paymentMethod,
    customerName: body.customer?.name || 'Online customer',
    customerPhone: body.customer?.phone || null,
    channel: 'online',
    clientRef: body.externalId ? `ext:${integration.id}:${body.externalId}` : null,
    note: `Storefront: ${integration.name}`,
  });

  await query('update integrations set last_sync_at = now() where id = $1', [integration.id]);
  await logActivity(query, {
    companyId: integration.company_id,
    userId: null,
    action: 'webhook.sale',
    entity: 'sale',
    entityId: result.sale.id,
    meta: { integration: integration.name, externalId: body.externalId || null, duplicate: result.duplicate },
  });

  res.status(201).json({
    ok: true,
    duplicate: result.duplicate,
    invoiceNo: result.sale.invoice_no,
    total: result.sale.total,
    saleId: result.sale.id,
  });
}));
```

## `backend\src\routes\jobs.js`

```javascript
import { Router } from 'express';
import { query } from '../db.js';
import { config } from '../config.js';
import { ah, HttpError } from '../utils/async.js';
import { buildWeeklyReport } from '../services/report.js';
import { sendEmail } from '../services/notify.js';

const router = Router();

/**
 * Called by a scheduler (Render Cron Job / GitHub Action / cron):
 *   curl -X POST https://api.example.com/api/jobs/weekly-report -H "x-job-secret: ..."
 */
router.post('/weekly-report', ah(async (req, res) => {
  if (req.headers['x-job-secret'] !== config.jobSecret) {
    throw new HttpError(401, 'Invalid job secret');
  }

  const companies = await query(
    `select id, name from companies
     where coalesce((settings->>'weeklyReport')::boolean, true) = true`,
  );

  const results = [];
  for (const company of companies.rows) {
    const report = await buildWeeklyReport(company.id);
    const admins = await query(
      `select name, email from users where company_id = $1 and role = 'admin' and is_active = true`,
      [company.id],
    );

    const body = [
      report.payload.narrative,
      '',
      'Restock priorities:',
      ...(report.payload.restock.length
        ? report.payload.restock.slice(0, 8).map((p) => `• ${p.name} — order ${p.suggested_qty} ${p.unit} (${p.stock_qty} left)`)
        : ['• Nothing urgent']),
      '',
      `Stock value: ${report.payload.summary.stockValue} · Low stock: ${report.payload.summary.lowStockCount} · Expiring: ${report.payload.summary.expiringCount}`,
      '',
      'Open Veltory for the full report and charts.',
    ].join('\n');

    let emailed = 0;
    for (const admin of admins.rows) {
      const result = await sendEmail({
        companyId: company.id,
        to: admin.email,
        subject: `Veltory weekly report · ${company.name}`,
        body,
      });
      if (result.status !== 'failed') emailed += 1;
    }

    results.push({ companyId: company.id, reportId: report.id, emailed });
  }

  res.json({ ok: true, companies: results.length, results });
}));

export default router;
```

## `backend\src\scripts\setup-db.js`

```javascript
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { pool } from '../db.js';

const here = path.dirname(fileURLToPath(import.meta.url));
const dbDir = path.resolve(here, '../../../db');
const withSeed = process.argv.includes('--seed');

try {
  const schema = await fs.readFile(path.join(dbDir, 'schema.sql'), 'utf8');
  await pool.query(schema);
  console.log('✓ Schema applied');

  if (withSeed) {
    const seed = await fs.readFile(path.join(dbDir, 'seed.sql'), 'utf8');
    await pool.query(seed);
    console.log('✓ Demo data seeded');
    console.log('  admin@veltory.app / Admin@123');
    console.log('  staff@veltory.app / Staff@123');
  }
} catch (err) {
  console.error('✗ Database setup failed:', err.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
```

## `forecasting\package.json`

```json
{
  "name": "veltory-forecasting",
  "private": true,
  "version": "1.0.0",
  "description": "Python demand-forecasting service for Veltory",
  "scripts": {
    "dev": "python -m uvicorn app:app --host 0.0.0.0 --port 8000 --reload",
    "start": "python -m uvicorn app:app --host 0.0.0.0 --port 8000",
    "install:deps": "python -m pip install -r requirements.txt"
  }
}
```

## `forecasting\requirements.txt`

```text
fastapi==0.115.6
uvicorn[standard]==0.34.0
pandas==2.2.3
numpy==2.2.1
statsmodels==0.14.4
pydantic==2.10.4
```

## `forecasting\app.py`

```python
"""
Veltory forecasting service.

Run locally:
    python -m uvicorn app:app --host 0.0.0.0 --port 8000 --reload

POST /forecast
{
  "series": [{ "date": "2026-11-01", "value": 12 }, ...],
  "horizon": 14
}

Response:
{
  "forecast": [{ "date": "2026-11-29", "value": 13.4 }, ...],
  "method": "holt-winters-additive",
  "points": 90,
  "meanDaily": 11.7
}
"""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from model import forecast_series

app = FastAPI(
    title="Veltory Forecasting Service",
    version="1.0.0",
    description="Holt-Winters demand forecasting for Veltory inventory.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


class Point(BaseModel):
    date: str
    value: float = 0


class ForecastRequest(BaseModel):
    series: list[Point] = Field(default_factory=list)
    horizon: int = Field(default=14, ge=1, le=120)


@app.get("/health")
def health() -> dict:
    return {"ok": True, "service": "veltory-forecast", "model": "holt-winters"}


@app.post("/forecast")
def forecast(payload: ForecastRequest) -> dict:
    result = forecast_series(
        [point.model_dump() for point in payload.series],
        payload.horizon,
    )
    return {"ok": True, **result}
```

## `forecasting\model.py`

```python
"""
Veltory demand-forecasting models.

The backend sends a daily units-sold series and a horizon; this module returns
a forecast. Holt-Winters (statsmodels) is used when there is enough history,
with a seasonal moving-average fallback so the endpoint never 500s.
"""

from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Iterable

import numpy as np
import pandas as pd

MIN_POINTS_FOR_HOLT_WINTERS = 21
SEASON_LENGTH = 7


def _to_frame(series: Iterable[dict]) -> pd.DataFrame:
    rows = []
    for point in series:
        raw_date = point.get("date")
        if isinstance(raw_date, (datetime, date)):
            day = pd.Timestamp(raw_date).normalize()
        else:
            day = pd.Timestamp(str(raw_date)).normalize()
        rows.append({"date": day, "value": max(0.0, float(point.get("value") or 0))})

    if not rows:
        return pd.DataFrame(columns=["date", "value"])

    frame = pd.DataFrame(rows).groupby("date", as_index=False)["value"].sum()
    full_index = pd.date_range(frame["date"].min(), frame["date"].max(), freq="D")
    frame = frame.set_index("date").reindex(full_index, fill_value=0.0)
    frame.index.name = "date"
    return frame.reset_index()


def _future_dates(last_date: pd.Timestamp, horizon: int) -> list[pd.Timestamp]:
    return [last_date + timedelta(days=offset) for offset in range(1, horizon + 1)]


def _seasonal_moving_average(values: np.ndarray, horizon: int, last_date: pd.Timestamp) -> list[dict]:
    recent = values[-14:] if len(values) >= 14 else values
    mean = float(np.mean(recent)) if len(recent) else 0.0

    last7 = values[-7:]
    prev7 = values[-14:-7]
    trend = 0.0
    if len(last7) == 7 and len(prev7) == 7:
        trend = (float(np.sum(last7)) - float(np.sum(prev7))) / 7.0

    weekday_totals = np.zeros(SEASON_LENGTH)
    weekday_counts = np.zeros(SEASON_LENGTH)
    for index, value in enumerate(values):
        weekday = (last_date - timedelta(days=len(values) - 1 - index)).weekday()
        weekday_totals[weekday] += float(value)
        weekday_counts[weekday] += 1

    global_mean = float(np.mean(values)) if len(values) else 0.0
    forecast = []
    for step, day in enumerate(_future_dates(last_date, horizon), start=1):
        seasonal = 1.0
        if global_mean > 0 and weekday_counts[day.weekday()] >= 2:
            seasonal = (weekday_totals[day.weekday()] / weekday_counts[day.weekday()]) / global_mean
        raw = (mean + trend * step * 0.35) * seasonal
        forecast.append({"date": day.strftime("%Y-%m-%d"), "value": round(max(0.0, raw), 1)})
    return forecast


def _holt_winters(values: np.ndarray, horizon: int, last_date: pd.Timestamp) -> list[dict] | None:
    try:
        from statsmodels.tsa.holtwinters import ExponentialSmoothing
    except Exception:  # statsmodels not installed
        return None

    if len(values) < MIN_POINTS_FOR_HOLT_WINTERS:
        return None

    # A zero-variance series has nothing to model.
    if float(np.std(values)) < 1e-9:
        return [
            {"date": day.strftime("%Y-%m-%d"), "value": round(max(0.0, float(values[-1])), 1)}
            for day in _future_dates(last_date, horizon)
        ]

    for seasonal in ("add", "mul"):
        for damped in (True, False):
            try:
                model = ExponentialSmoothing(
                    values,
                    trend="add",
                    seasonal=seasonal,
                    seasonal_periods=SEASON_LENGTH,
                    damped_trend=damped,
                    initialization_method="estimated",
                )
                fitted = model.fit(optimized=True, use_brute=False)
                predicted = np.asarray(fitted.forecast(horizon), dtype=float)
                if not np.all(np.isfinite(predicted)):
                    continue
                return [
                    {"date": day.strftime("%Y-%m-%d"), "value": round(max(0.0, float(value)), 1)}
                    for day, value in zip(_future_dates(last_date, horizon), predicted)
                ]
            except Exception:
                continue

    return None


def forecast_series(series: Iterable[dict], horizon: int = 14) -> dict:
    horizon = max(1, min(int(horizon or 14), 120))
    frame = _to_frame(series)

    if frame.empty:
        today = pd.Timestamp.utcnow().normalize()
        return {
            "forecast": [{"date": day.strftime("%Y-%m-%d"), "value": 0.0} for day in _future_dates(today, horizon)],
            "method": "empty-series",
            "points": 0,
        }

    values = frame["value"].to_numpy(dtype=float)
    last_date = pd.Timestamp(frame["date"].iloc[-1])

    predicted = _holt_winters(values, horizon, last_date)
    method = "holt-winters-additive"
    if predicted is None:
        predicted = _seasonal_moving_average(values, horizon, last_date)
        method = "seasonal-moving-average"

    return {
        "forecast": predicted,
        "method": method,
        "points": int(len(values)),
        "meanDaily": round(float(np.mean(values)), 2),
    }
```

## `frontend\package.json`

```json
{
  "name": "veltory-web",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview --port 4173"
  },
  "dependencies": {
    "html5-qrcode": "^2.3.8",
    "lucide-react": "^0.451.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "react-router-dom": "^6.26.2",
    "recharts": "^2.12.7"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.1",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.47",
    "tailwindcss": "^3.4.13",
    "vite": "^5.4.8"
  }
}
```

## `frontend\.env.example`

```ini
VITE_API_URL=http://localhost:4000/api
VITE_FACEBOOK_APP_ID=
```

## `frontend\vite.config.js`

```javascript
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    host: true,
  },
  build: {
    outDir: 'dist',
    sourcemap: false,
  },
});
```

## `frontend\tailwind.config.js`

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Inter', 'Hind Siliguri', 'Segoe UI', 'system-ui', 'sans-serif'],
        display: ['Space Grotesk', 'Inter', 'Segoe UI', 'sans-serif'],
      },
      colors: {
        ink: {
          950: '#05070f',
          900: '#080c18',
          800: '#0b1226',
          700: '#111a33',
        },
        accent: {
          300: '#a5b4fc',
          400: '#818cf8',
          500: '#6366f1',
        },
      },
      boxShadow: {
        glow: '0 20px 60px -24px rgba(99,102,241,0.55)',
        lift: '0 30px 80px -40px rgba(0,0,0,0.8)',
      },
      keyframes: {
        drift: {
          '0%': { transform: 'translate3d(-4%, -2%, 0) scale(1)' },
          '100%': { transform: 'translate3d(6%, 4%, 0) scale(1.12)' },
        },
        floaty: {
          '0%, 100%': { transform: 'translateY(0)' },
          '50%': { transform: 'translateY(-10px)' },
        },
        fadeUp: {
          '0%': { opacity: '0', transform: 'translateY(14px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        shimmer: {
          '0%': { backgroundPosition: '-200% 0' },
          '100%': { backgroundPosition: '200% 0' },
        },
        pulseSoft: {
          '0%, 100%': { opacity: '0.55' },
          '50%': { opacity: '1' },
        },
      },
      animation: {
        drift: 'drift 18s ease-in-out infinite alternate',
        floaty: 'floaty 6s ease-in-out infinite',
        'fade-up': 'fadeUp 0.5s ease both',
        shimmer: 'shimmer 2.4s linear infinite',
        'pulse-soft': 'pulseSoft 2.6s ease-in-out infinite',
      },
    },
  },
  plugins: [],
};
```

## `frontend\postcss.config.js`

```javascript
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
```

## `frontend\index.html`

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover" />
    <meta name="theme-color" content="#05070f" />
    <meta name="description" content="Veltory — AI inventory, POS and demand forecasting for small businesses. Track stock, expiry, profit and reorder smarter." />
    <meta property="og:title" content="Veltory · AI Inventory OS" />
    <meta property="og:description" content="Smart stock. Sharper decisions. AI-powered inventory, POS and forecasting for growing shops." />
    <meta property="og:image" content="/logo-wordmark.png" />
    <link rel="icon" type="image/png" href="/favicon.png" />
    <link rel="apple-touch-icon" href="/logo.png" />
    <link rel="manifest" href="/manifest.webmanifest" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Space+Grotesk:wght@500;600;700&family=Hind+Siliguri:wght@400;500;600;700&display=swap"
      rel="stylesheet"
    />
    <title>Veltory · AI Inventory OS</title>
    <script>
      try {
        if (localStorage.getItem('veltory_theme') === 'light') {
          document.documentElement.classList.add('light');
          document.querySelector('meta[name="theme-color"]').setAttribute('content', '#eef2fb');
        }
      } catch (e) {}
    </script>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
```

## `frontend\vercel.json`

```json
{
  "$schema": "https://openapi.vercel.sh/vercel.json",
  "rewrites": [
    { "source": "/(.*)", "destination": "/index.html" }
  ]
}
```

## `frontend\public\logo.svg`

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" role="img" aria-label="Veltory">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#041224"/>
      <stop offset="1" stop-color="#0b2f5e"/>
    </linearGradient>
    <linearGradient id="navy" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#123a72"/>
      <stop offset="1" stop-color="#0a1f44"/>
    </linearGradient>
    <linearGradient id="blue" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0a3f78"/>
      <stop offset="0.55" stop-color="#0d7490"/>
      <stop offset="1" stop-color="#10b981"/>
    </linearGradient>
    <linearGradient id="green" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0e7490"/>
      <stop offset="0.5" stop-color="#10b981"/>
      <stop offset="1" stop-color="#28d394"/>
    </linearGradient>
  </defs>

  <rect width="512" height="512" rx="112" fill="url(#bg)"/>

  <g transform="translate(256 256) scale(1.12) translate(-210 -230)">
    <path d="M56 92 H158 L260 324 L206 388 Z" fill="url(#navy)"/>
    <path d="M158 92 L218 92 L276 222 L228 270 Z" fill="url(#blue)" opacity="0.95"/>
    <path d="M168 384 L224 328 L320 140 L266 118 Z" fill="url(#blue)"/>
    <path d="M214 330 L300 200 L286 252 L336 210 L364 72 L252 112 L296 140 Z" fill="url(#green)"/>
  </g>
</svg>
```

## `frontend\public\logo-wordmark.svg`

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 980 300" role="img" aria-label="Veltory — Intelligent Inventory. Smarter Business.">
  <defs>
    <linearGradient id="navy" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#123a72"/>
      <stop offset="1" stop-color="#0a1f44"/>
    </linearGradient>
    <linearGradient id="blue" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0a3f78"/>
      <stop offset="0.55" stop-color="#0d7490"/>
      <stop offset="1" stop-color="#10b981"/>
    </linearGradient>
    <linearGradient id="green" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0e7490"/>
      <stop offset="0.5" stop-color="#10b981"/>
      <stop offset="1" stop-color="#28d394"/>
    </linearGradient>
    <linearGradient id="rule" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#e2e8f0"/>
      <stop offset="0.5" stop-color="#10b981"/>
      <stop offset="1" stop-color="#e2e8f0"/>
    </linearGradient>
  </defs>

  <rect width="980" height="300" rx="26" fill="#ffffff"/>

  <g transform="translate(34 36) scale(0.38) translate(-56 -72)">
    <path d="M56 92 H158 L260 324 L206 388 Z" fill="url(#navy)"/>
    <path d="M158 92 L218 92 L276 222 L228 270 Z" fill="url(#blue)" opacity="0.95"/>
    <path d="M168 384 L224 328 L320 140 L266 118 Z" fill="url(#blue)"/>
    <path d="M214 330 L300 200 L286 252 L336 210 L364 72 L252 112 L296 140 Z" fill="url(#green)"/>
  </g>

  <rect x="192" y="66" width="3" height="118" rx="1.5" fill="#cbd5e1"/>

  <text x="228" y="166" font-family="Inter, 'Segoe UI', Arial, sans-serif" font-size="132" font-weight="800" letter-spacing="-4" fill="#0b2d5c">Veltory</text>

  <text x="230" y="226" font-family="Inter, 'Segoe UI', Arial, sans-serif" font-size="34" font-weight="600" fill="#1e3a5f">Intelligent Inventory. <tspan fill="#059669" font-weight="700">Smarter Business.</tspan></text>

  <rect x="230" y="244" width="624" height="5" rx="2.5" fill="url(#rule)"/>
</svg>
```

## `frontend\public\favicon.svg`

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" role="img" aria-label="Veltory">
  <defs>
    <linearGradient id="navy" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#123a72"/>
      <stop offset="1" stop-color="#0a1f44"/>
    </linearGradient>
    <linearGradient id="blue" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0a3f78"/>
      <stop offset="0.55" stop-color="#0d7490"/>
      <stop offset="1" stop-color="#10b981"/>
    </linearGradient>
    <linearGradient id="green" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#0e7490"/>
      <stop offset="0.5" stop-color="#10b981"/>
      <stop offset="1" stop-color="#28d394"/>
    </linearGradient>
  </defs>
  <rect width="64" height="64" rx="14" fill="#ffffff"/>
  <g transform="translate(32 32) scale(0.152) translate(-210 -230)">
    <path d="M56 92 H158 L260 324 L206 388 Z" fill="url(#navy)"/>
    <path d="M158 92 L218 92 L276 222 L228 270 Z" fill="url(#blue)" opacity="0.95"/>
    <path d="M168 384 L224 328 L320 140 L266 118 Z" fill="url(#blue)"/>
    <path d="M214 330 L300 200 L286 252 L336 210 L364 72 L252 112 L296 140 Z" fill="url(#green)"/>
  </g>
</svg>
```

## `frontend\public\manifest.webmanifest`

```json
{
  "name": "Veltory — AI Inventory OS",
  "short_name": "Veltory",
  "description": "AI inventory, POS and demand forecasting for small businesses.",
  "start_url": "/",
  "scope": "/",
  "display": "standalone",
  "orientation": "portrait-primary",
  "background_color": "#05070f",
  "theme_color": "#05070f",
  "categories": ["business", "productivity", "finance"],
  "icons": [
    {
      "src": "/logo.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "any"
    },
    {
      "src": "/logo.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "maskable"
    }
  ],
  "shortcuts": [
    { "name": "New sale", "url": "/pos" },
    { "name": "Products", "url": "/products" },
    { "name": "AI assistant", "url": "/assistant" }
  ]
}
```

## `frontend\public\sw.js`

```javascript
/* Veltory service worker — app shell + stale-while-revalidate assets.
   API calls are never cached: inventory data must stay fresh. */
const CACHE = 'veltory-v1';
const SHELL = ['/', '/index.html', '/logo.svg', '/favicon.svg', '/manifest.webmanifest'];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(SHELL)).then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname.startsWith('/api')) return;

  if (request.mode === 'navigate') {
    event.respondWith(fetch(request).catch(() => caches.match('/index.html')));
    return;
  }

  event.respondWith(
    caches.match(request).then((cached) => {
      const network = fetch(request)
        .then((response) => {
          if (response.ok) {
            const copy = response.clone();
            caches.open(CACHE).then((cache) => cache.put(request, copy));
          }
          return response;
        })
        .catch(() => cached);
      return cached || network;
    }),
  );
});
```

## `frontend\src\main.jsx`

```jsx
import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App.jsx';
import './index.css';
import { AuthProvider } from './context/AuthContext.jsx';
import { ThemeProvider } from './context/ThemeContext.jsx';
import { I18nProvider } from './context/I18nContext.jsx';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <BrowserRouter>
      <ThemeProvider>
        <I18nProvider>
          <AuthProvider>
            <App />
          </AuthProvider>
        </I18nProvider>
      </ThemeProvider>
    </BrowserRouter>
  </React.StrictMode>,
);

if ('serviceWorker' in navigator && import.meta.env.PROD) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js').catch(() => {});
  });
}
```

## `frontend\src\App.jsx`

```jsx
import { Navigate, Route, Routes } from 'react-router-dom';
import { useAuth } from './context/AuthContext.jsx';
import Layout from './components/Layout.jsx';
import Login from './pages/Login.jsx';
import Register from './pages/Register.jsx';
import Dashboard from './pages/Dashboard.jsx';
import Products from './pages/Products.jsx';
import POS from './pages/POS.jsx';
import Suppliers from './pages/Suppliers.jsx';
import Branches from './pages/Branches.jsx';
import Reports from './pages/Reports.jsx';
import Assistant from './pages/Assistant.jsx';
import ActivityPage from './pages/Activity.jsx';
import Settings from './pages/Settings.jsx';

function Splash() {
  return (
    <div className="grid min-h-screen place-items-center">
      <div className="flex flex-col items-center gap-4">
        <img src="/logo.png" alt="Veltory" className="h-16 w-16 animate-pulse-soft rounded-2xl" />
        <p className="text-[10px] font-semibold uppercase tracking-[0.3em] muted">Loading Veltory</p>
      </div>
    </div>
  );
}

function Protected() {
  const { user, loading } = useAuth();
  if (loading) return <Splash />;
  if (!user) return <Navigate to="/login" replace />;
  return <Layout />;
}

function PublicOnly({ children }) {
  const { user, loading } = useAuth();
  if (loading) return <Splash />;
  if (user) return <Navigate to="/dashboard" replace />;
  return children;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<PublicOnly><Login /></PublicOnly>} />
      <Route path="/register" element={<PublicOnly><Register /></PublicOnly>} />

      <Route element={<Protected />}>
        <Route path="/dashboard" element={<Dashboard />} />
        <Route path="/products" element={<Products />} />
        <Route path="/pos" element={<POS />} />
        <Route path="/suppliers" element={<Suppliers />} />
        <Route path="/branches" element={<Branches />} />
        <Route path="/reports" element={<Reports />} />
        <Route path="/assistant" element={<Assistant />} />
        <Route path="/activity" element={<ActivityPage />} />
        <Route path="/settings" element={<Settings />} />
      </Route>

      <Route path="/" element={<Navigate to="/dashboard" replace />} />
      <Route path="*" element={<Navigate to="/dashboard" replace />} />
    </Routes>
  );
}
```

## `frontend\src\index.css`

```css
@tailwind base;
@tailwind components;
@tailwind utilities;

/* ================= Design tokens ================= */
:root {
  color-scheme: dark;
  --bg: #05070f;
  --bg-soft: #080c18;
  --panel: rgba(255, 255, 255, 0.045);
  --panel-strong: rgba(255, 255, 255, 0.075);
  --border: rgba(255, 255, 255, 0.09);
  --border-strong: rgba(255, 255, 255, 0.16);
  --text: #e9edf8;
  --muted: #93a0bd;
  --grid: rgba(120, 150, 255, 0.075);
  --grid-strong: rgba(120, 150, 255, 0.12);
  --shadow: 0 24px 70px -30px rgba(0, 0, 0, 0.85);
  --input-bg: rgba(255, 255, 255, 0.04);
}

html.light {
  color-scheme: light;
  --bg: #eef2fb;
  --bg-soft: #f7f9ff;
  --panel: rgba(255, 255, 255, 0.74);
  --panel-strong: rgba(255, 255, 255, 0.94);
  --border: rgba(15, 23, 42, 0.09);
  --border-strong: rgba(15, 23, 42, 0.16);
  --text: #0e1729;
  --muted: #5a6885;
  --grid: rgba(37, 99, 235, 0.07);
  --grid-strong: rgba(37, 99, 235, 0.11);
  --shadow: 0 26px 70px -34px rgba(30, 64, 175, 0.32);
  --input-bg: #ffffff;
}

html,
body,
#root {
  min-height: 100%;
}

body {
  background: var(--bg);
  color: var(--text);
  font-family: 'Inter', 'Hind Siliguri', 'Segoe UI', system-ui, sans-serif;
  -webkit-font-smoothing: antialiased;
  text-rendering: optimizeLegibility;
  overflow-x: hidden;
}

::selection {
  background: rgba(129, 140, 248, 0.35);
  color: #fff;
}

*:focus-visible {
  outline: 2px solid rgba(129, 140, 248, 0.7);
  outline-offset: 2px;
}

/* ================= Ambient background ================= */
.app-bg {
  position: fixed;
  inset: 0;
  z-index: -1;
  overflow: hidden;
  background-color: var(--bg);
}

.app-bg::before {
  content: '';
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(to right, var(--grid) 1px, transparent 1px),
    linear-gradient(to bottom, var(--grid) 1px, transparent 1px),
    linear-gradient(to right, var(--grid-strong) 1px, transparent 1px),
    linear-gradient(to bottom, var(--grid-strong) 1px, transparent 1px);
  background-size: 24px 24px, 24px 24px, 120px 120px, 120px 120px;
  -webkit-mask-image: radial-gradient(ellipse 90% 70% at 50% 0%, #000 35%, transparent 100%);
  mask-image: radial-gradient(ellipse 90% 70% at 50% 0%, #000 35%, transparent 100%);
}

.app-bg::after {
  content: '';
  position: absolute;
  inset: 0;
  opacity: 0.3;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='180' height='180'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.82' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='0.5'/%3E%3C/svg%3E");
  mix-blend-mode: overlay;
  pointer-events: none;
}

.aurora {
  position: absolute;
  border-radius: 999px;
  filter: blur(100px);
  pointer-events: none;
}

/* ================= Components ================= */
@layer components {
  .card {
    background: var(--panel);
    border: 1px solid var(--border);
    border-radius: 1.25rem;
    box-shadow: var(--shadow), inset 0 1px 0 rgba(255, 255, 255, 0.06);
    -webkit-backdrop-filter: blur(18px);
    backdrop-filter: blur(18px);
  }

  html.light .card {
    box-shadow: var(--shadow), inset 0 1px 0 rgba(255, 255, 255, 0.85);
  }

  .card-hover {
    transition: border-color 0.25s ease, background 0.25s ease, transform 0.25s ease;
  }
  .card-hover:hover {
    border-color: var(--border-strong);
    background: var(--panel-strong);
  }

  .muted {
    color: var(--muted);
  }

  .btn {
    @apply inline-flex items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition-all duration-200;
    border: 1px solid transparent;
    cursor: pointer;
    white-space: nowrap;
  }
  .btn:disabled {
    opacity: 0.5;
    cursor: not-allowed;
  }
  .btn-primary {
    background: linear-gradient(110deg, #7dd3fc, #818cf8 48%, #c084fc);
    color: #070b16;
    box-shadow: 0 14px 34px -14px rgba(129, 140, 248, 0.75);
  }
  .btn-primary:hover:not(:disabled) {
    filter: brightness(1.07);
    transform: translateY(-1px);
  }
  .btn-ghost {
    background: var(--panel);
    border-color: var(--border);
    color: var(--text);
  }
  .btn-ghost:hover:not(:disabled) {
    background: var(--panel-strong);
    border-color: var(--border-strong);
  }
  .btn-danger {
    background: rgba(244, 63, 94, 0.12);
    border-color: rgba(244, 63, 94, 0.32);
    color: #fb7185;
  }
  .btn-danger:hover:not(:disabled) {
    background: rgba(244, 63, 94, 0.2);
  }
  .btn-sm {
    @apply rounded-lg px-3 py-1.5 text-xs;
  }

  .input {
    @apply w-full rounded-xl px-3.5 py-2.5 text-sm outline-none transition-all duration-200;
    background: var(--input-bg);
    border: 1px solid var(--border);
    color: var(--text);
  }
  .input::placeholder {
    color: var(--muted);
    opacity: 0.75;
  }
  .input:focus {
    border-color: rgba(129, 140, 248, 0.65);
    box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.16);
  }
  select.input option {
    background: #0b1226;
    color: #e9edf8;
  }
  html.light select.input option {
    background: #ffffff;
    color: #0e1729;
  }

  .label {
    @apply mb-1.5 block text-[11px] font-semibold uppercase tracking-[0.14em];
    color: var(--muted);
  }

  .badge {
    @apply inline-flex items-center gap-1 rounded-full border px-2.5 py-1 text-[11px] font-semibold;
    white-space: nowrap;
  }
  .badge-ok {
    color: #34d399;
    background: rgba(52, 211, 153, 0.1);
    border-color: rgba(52, 211, 153, 0.28);
  }
  .badge-warn {
    color: #fbbf24;
    background: rgba(251, 191, 36, 0.1);
    border-color: rgba(251, 191, 36, 0.28);
  }
  .badge-danger {
    color: #fb7185;
    background: rgba(251, 113, 133, 0.1);
    border-color: rgba(251, 113, 133, 0.28);
  }
  .badge-info {
    color: #a5b4fc;
    background: rgba(129, 140, 248, 0.12);
    border-color: rgba(129, 140, 248, 0.3);
  }
  html.light .badge-ok { color: #047857; background: #ecfdf5; border-color: #a7f3d0; }
  html.light .badge-warn { color: #b45309; background: #fffbeb; border-color: #fde68a; }
  html.light .badge-danger { color: #be123c; background: #fff1f2; border-color: #fecdd3; }
  html.light .badge-info { color: #4338ca; background: #eef2ff; border-color: #c7d2fe; }

  .nav-link {
    @apply relative flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-all duration-200;
    color: var(--muted);
  }
  .nav-link:hover {
    color: var(--text);
    background: rgba(129, 140, 248, 0.08);
  }
  .nav-link-active {
    color: var(--text);
    background: linear-gradient(100deg, rgba(129, 140, 248, 0.18), rgba(192, 132, 252, 0.08));
    border: 1px solid rgba(129, 140, 248, 0.22);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.08);
  }
  .nav-link-active::before {
    content: '';
    position: absolute;
    left: -1px;
    top: 22%;
    height: 56%;
    width: 3px;
    border-radius: 4px;
    background: linear-gradient(180deg, #7dd3fc, #c084fc);
  }

  .table-wrap {
    @apply w-full overflow-x-auto;
  }
  table.data {
    width: 100%;
    border-collapse: separate;
    border-spacing: 0;
    font-size: 0.875rem;
  }
  .data th {
    text-align: left;
    font-size: 0.66rem;
    letter-spacing: 0.13em;
    text-transform: uppercase;
    color: var(--muted);
    font-weight: 600;
    padding: 0.8rem 1rem;
    border-bottom: 1px solid var(--border);
    white-space: nowrap;
  }
  .data td {
    padding: 0.85rem 1rem;
    border-bottom: 1px solid var(--border);
    vertical-align: middle;
  }
  .data tbody tr:last-child td {
    border-bottom: none;
  }
  .data tbody tr {
    transition: background 0.15s ease;
  }
  .data tbody tr:hover {
    background: rgba(129, 140, 248, 0.055);
  }

  .chip {
    @apply inline-flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-xs font-medium transition-all;
    border-color: var(--border);
    background: var(--panel);
    color: var(--muted);
    cursor: pointer;
  }
  .chip:hover {
    border-color: var(--border-strong);
    color: var(--text);
  }
  .chip-active {
    color: #c7d2fe;
    border-color: rgba(129, 140, 248, 0.45);
    background: rgba(129, 140, 248, 0.14);
  }
  html.light .chip-active {
    color: #3730a3;
    background: #eef2ff;
    border-color: #c7d2fe;
  }

  .text-gradient {
    background: linear-gradient(100deg, #7dd3fc, #a5b4fc 45%, #e9d5ff);
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
  }
  html.light .text-gradient {
    background: linear-gradient(100deg, #0369a1, #4f46e5 48%, #7e22ce);
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
  }

  .section-title {
    @apply text-sm font-semibold tracking-tight;
  }

  .blueprint {
    background-image:
      linear-gradient(to right, var(--grid) 1px, transparent 1px),
      linear-gradient(to bottom, var(--grid) 1px, transparent 1px),
      linear-gradient(to right, var(--grid-strong) 1px, transparent 1px),
      linear-gradient(to bottom, var(--grid-strong) 1px, transparent 1px);
    background-size: 24px 24px, 24px 24px, 120px 120px, 120px 120px;
  }
}

/* ================= Utilities ================= */
/* Light-mode readability: components are authored dark-first, so map the
   common translucent-white utilities and pale accent text to ink equivalents. */
html.light .text-slate-100,
html.light .text-slate-200 {
  color: #1e293b;
}
html.light .text-slate-300 {
  color: #334155;
}
html.light .text-slate-400 {
  color: #475569;
}
html.light .text-slate-500 {
  color: #64748b;
}
html.light .text-slate-600 {
  color: #94a3b8;
}
html.light .text-indigo-200 {
  color: #3730a3;
}
html.light .text-indigo-300 {
  color: #4338ca;
}
html.light .text-indigo-300\/80 {
  color: rgba(67, 56, 202, 0.85);
}
html.light .text-cyan-300 {
  color: #0e7490;
}
html.light .text-emerald-300 {
  color: #047857;
}
html.light .text-amber-300 {
  color: #b45309;
}
html.light .text-rose-300 {
  color: #be123c;
}
html.light .text-violet-300 {
  color: #6d28d9;
}
html.light .text-sky-300 {
  color: #0369a1;
}

html.light .border-white\/10 {
  border-color: rgba(15, 23, 42, 0.1);
}
html.light .border-white\/15 {
  border-color: rgba(15, 23, 42, 0.14);
}
html.light .border-white\/20 {
  border-color: rgba(15, 23, 42, 0.18);
}
html.light .divide-white\/5 > :not([hidden]) ~ :not([hidden]) {
  border-color: rgba(15, 23, 42, 0.08);
}
html.light .bg-white\/\[0\.02\],
html.light .bg-white\/\[0\.03\],
html.light .bg-white\/\[0\.04\],
html.light .bg-white\/\[0\.06\] {
  background-color: rgba(15, 23, 42, 0.035);
}
html.light .bg-white\/5 {
  background-color: rgba(15, 23, 42, 0.05);
}
html.light .hover\:bg-white\/5:hover,
html.light .hover\:bg-white\/10:hover {
  background-color: rgba(15, 23, 42, 0.07);
}

.tilt {
  transform-style: preserve-3d;
  transition: transform 0.35s cubic-bezier(0.2, 0.8, 0.2, 1);
  will-change: transform;
}

.no-scrollbar::-webkit-scrollbar {
  display: none;
}
.no-scrollbar {
  -ms-overflow-style: none;
  scrollbar-width: none;
}

::-webkit-scrollbar {
  width: 10px;
  height: 10px;
}
::-webkit-scrollbar-track {
  background: transparent;
}
::-webkit-scrollbar-thumb {
  background: rgba(148, 163, 184, 0.25);
  border-radius: 999px;
  border: 2px solid transparent;
  background-clip: content-box;
}
::-webkit-scrollbar-thumb:hover {
  background: rgba(148, 163, 184, 0.4);
  background-clip: content-box;
}

.animate-delay-1 { animation-delay: 0.06s; }
.animate-delay-2 { animation-delay: 0.12s; }
.animate-delay-3 { animation-delay: 0.18s; }
.animate-delay-4 { animation-delay: 0.24s; }

@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

## `frontend\src\i18n\en.js`

```javascript
export default {
  'app.name': 'Veltory',
  'app.tagline': 'AI Inventory OS',

  'nav.workspace': 'Workspace',
  'nav.intelligence': 'Intelligence',
  'nav.dashboard': 'Dashboard',
  'nav.products': 'Products',
  'nav.pos': 'POS / Sell',
  'nav.suppliers': 'Suppliers',
  'nav.branches': 'Branches',
  'nav.reports': 'Reports',
  'nav.assistant': 'AI Assistant',
  'nav.activity': 'Activity',
  'nav.settings': 'Settings',
  'nav.logout': 'Sign out',
  'nav.copilot': 'AI copilot',
  'nav.copilotSub': 'Ask about any product',
  'nav.openCopilot': 'Open assistant',

  'common.search': 'Search',
  'common.save': 'Save',
  'common.saving': 'Saving…',
  'common.cancel': 'Cancel',
  'common.add': 'Add',
  'common.edit': 'Edit',
  'common.delete': 'Delete',
  'common.close': 'Close',
  'common.loading': 'Loading…',
  'common.export': 'Export CSV',
  'common.viewAll': 'View all',
  'common.name': 'Name',
  'common.email': 'Email',
  'common.phone': 'Phone',
  'common.address': 'Address',
  'common.status': 'Status',
  'common.actions': 'Actions',
  'common.qty': 'Qty',
  'common.price': 'Price',
  'common.total': 'Total',
  'common.category': 'Category',
  'common.sku': 'SKU',
  'common.stock': 'Stock',
  'common.notes': 'Notes',
  'common.optional': 'optional',
  'common.unit': 'Unit',
  'common.date': 'Date',
  'common.all': 'All',
  'common.today': 'Today',
  'common.none': 'None',
  'common.retry': 'Retry',
  'common.new': 'New',
  'common.open': 'Open',
  'common.copy': 'Copy',
  'common.copied': 'Copied',
  'common.error': 'Something went wrong',
  'common.saved': 'Saved',
  'common.required': 'Required',
  'common.currency': 'Currency',
  'common.noData': 'Nothing here yet',

  'auth.welcomeBack': 'Welcome back',
  'auth.signInSub': 'Sign in to see what your stock is doing.',
  'auth.email': 'Work email',
  'auth.password': 'Password',
  'auth.signIn': 'Sign in',
  'auth.signingIn': 'Signing in…',
  'auth.createAccount': 'Create your workspace',
  'auth.createSub': 'Set up your company in under a minute. No card needed.',
  'auth.companyName': 'Company / shop name',
  'auth.fullName': 'Your full name',
  'auth.haveAccount': 'Already have an account?',
  'auth.noAccount': 'New to Veltory?',
  'auth.signUp': 'Create account',
  'auth.demoTitle': 'Try the demo workspace',
  'auth.demoHint': 'admin@veltory.app · Admin@123',
  'auth.useDemo': 'Fill demo credentials',
  'auth.or': 'or',
  'auth.facebook': 'Continue with Facebook',
  'auth.brandLine1': 'Stock that',
  'auth.brandLine2': 'thinks ahead.',
  'auth.brandSub': 'AI inventory, POS and demand forecasting built for shops that cannot afford to guess.',
  'auth.point1': 'Forecast demand before you run out',
  'auth.point2': 'Catch expiry risk and dead stock early',
  'auth.point3': 'Sell, scan and invoice from any device',
  'auth.trusted': 'Built for grocery, pharmacy, retail & wholesale',
  'auth.passwordHint': 'At least 8 characters',
  'auth.fbUnavailable': 'Facebook login needs FACEBOOK_APP_ID configured on the server.',
  'auth.accountCreated': 'Workspace ready',

  'dash.hello': 'Good to see you',
  'dash.subtitle': 'Here is the pulse of your inventory today.',
  'dash.stockValue': 'Stock value',
  'dash.revenue30': 'Revenue · 30 days',
  'dash.profit30': 'Profit · 30 days',
  'dash.lowStock': 'Low stock items',
  'dash.salesTrend': 'Sales trend',
  'dash.last30': 'Last 30 days',
  'dash.topProducts': 'Top products',
  'dash.byRevenue': 'By revenue',
  'dash.categoryMix': 'Category mix',
  'dash.lowStockTitle': 'Needs restocking',
  'dash.expiringTitle': 'Expiring soon',
  'dash.aiTitle': 'AI action plan',
  'dash.aiSub': 'Generated from your live stock and sales',
  'dash.recentSales': 'Recent sales',
  'dash.viewReports': 'View reports',
  'dash.noSales': 'No sales recorded yet.',
  'dash.restock': 'restock',
  'dash.expires': 'expires',
  'dash.orders': 'orders',
  'dash.units': 'units',
  'dash.askAi': 'Ask the assistant',
  'dash.salesToday': 'Sales today',
  'dash.deadStock': 'Dead stock capital',

  'products.title': 'Products',
  'products.subtitle': 'Every SKU, batch, price and expiry in one place.',
  'products.add': 'Add product',
  'products.search': 'Search name, SKU or barcode…',
  'products.lowOnly': 'Low stock only',
  'products.allCategories': 'All categories',
  'products.margin': 'Margin',
  'products.nearestExpiry': 'Nearest expiry',
  'products.empty': 'No products match this view.',
  'products.emptySub': 'Add your first product or clear the filters.',
  'products.new': 'New product',
  'products.edit': 'Edit product',
  'products.adjust': 'Adjust stock',
  'products.barcode': 'Barcode',
  'products.reorder': 'Reorder level',
  'products.cost': 'Cost price',
  'products.selling': 'Selling price',
  'products.openingQty': 'Opening quantity',
  'products.expiryTracked': 'Track expiry',
  'products.expiryDate': 'Expiry date',
  'products.supplier': 'Supplier',
  'products.imageUrl': 'Image URL',
  'products.deleteConfirm': 'Archive this product? History is kept.',
  'products.adjustTitle': 'Stock movement',
  'products.adjustSub': 'Record stock in, out, damage, returns or a recount.',
  'products.type': 'Movement type',
  'products.typeIn': 'Stock in',
  'products.typeOut': 'Stock out',
  'products.typeAdjust': 'Recount / set exact',
  'products.typeDamage': 'Damaged',
  'products.typeReturn': 'Returned',
  'products.note': 'Note',
  'products.batchNo': 'Batch number',
  'products.export': 'Export products',
  'products.count': 'products',
  'products.scanTitle': 'Scan barcode',
  'products.scanHint': 'Point the camera at a barcode or type the code.',
  'products.manualCode': 'Enter barcode / SKU',
  'products.found': 'Product found',
  'products.notFound': 'No product matches that code.',
  'products.scan': 'Scan',
  'products.unitPlaceholder': 'pcs, kg, box…',
  'products.skuHint': 'Leave blank to auto-generate',

  'pos.title': 'Point of sale',
  'pos.subtitle': 'Scan, sell and send a PDF receipt in seconds.',
  'pos.search': 'Search or scan a product…',
  'pos.all': 'All',
  'pos.cart': 'Current cart',
  'pos.empty': 'Cart is empty',
  'pos.emptySub': 'Tap a product to start a sale.',
  'pos.subtotal': 'Subtotal',
  'pos.discount': 'Discount',
  'pos.tax': 'Tax',
  'pos.total': 'Total',
  'pos.payment': 'Payment method',
  'pos.cash': 'Cash',
  'pos.card': 'Card',
  'pos.bkash': 'bKash',
  'pos.customer': 'Customer name',
  'pos.walkIn': 'Walk-in customer',
  'pos.checkout': 'Complete sale',
  'pos.selling': 'Processing…',
  'pos.invoiceTitle': 'Sale complete',
  'pos.invoiceSub': 'Stock has been updated and the ledger is written.',
  'pos.download': 'Download PDF invoice',
  'pos.newSale': 'New sale',
  'pos.offline': 'Offline',
  'pos.online': 'Live',
  'pos.queued': 'Sale saved offline — it will sync automatically.',
  'pos.queue': 'queued',
  'pos.synced': 'Offline sales synced',
  'pos.scan': 'Scan',
  'pos.added': 'Added to cart',
  'pos.recent': 'Recent sales',
  'pos.noSales': 'No sales yet today.',
  'pos.outOfStock': 'Out of stock',
  'pos.clear': 'Clear cart',
  'pos.taxRate': 'Tax rate',
  'pos.stockLeft': 'left',
  'pos.phone': 'Phone',
  'pos.items': 'items',

  'sup.title': 'Suppliers & purchasing',
  'sup.subtitle': 'Know who to call, what to order, and when it lands.',
  'sup.add': 'Add supplier',
  'sup.reorderTitle': 'Reorder suggestions',
  'sup.reorderSub': 'Based on stock level, reorder point and lead time.',
  'sup.suggested': 'Suggested qty',
  'sup.order': 'Create PO',
  'sup.directory': 'Supplier directory',
  'sup.products': 'products',
  'sup.low': 'low stock',
  'sup.empty': 'No suppliers yet.',
  'sup.new': 'New supplier',
  'sup.contact': 'Contact person',
  'sup.leadTime': 'Lead time (days)',
  'sup.whatsapp': 'WhatsApp',
  'sup.poTitle': 'Purchase orders',
  'sup.poSub': 'Receiving an order adds stock and batches automatically.',
  'sup.createPo': 'New purchase order',
  'sup.receive': 'Receive',
  'sup.received': 'Received',
  'sup.pending': 'Pending',
  'sup.noPo': 'No purchase orders yet.',
  'sup.selectSupplier': 'Select supplier',
  'sup.expected': 'Expected date',
  'sup.orderQty': 'Order quantity',
  'sup.unitCost': 'Unit cost',
  'sup.poCreated': 'Purchase order created',
  'sup.poTotal': 'Order total',
  'sup.items': 'items',

  'br.title': 'Branches & transfers',
  'br.subtitle': 'One company, many counters — stock always accounted for.',
  'br.add': 'Add branch',
  'br.units': 'Units on hand',
  'br.products': 'Products',
  'br.staff': 'Staff',
  'br.transferTitle': 'Transfer stock',
  'br.transferSub': 'Move batches between branches without losing expiry dates.',
  'br.from': 'From branch',
  'br.to': 'To branch',
  'br.product': 'Product',
  'br.qty': 'Quantity',
  'br.note': 'Note',
  'br.create': 'Create transfer',
  'br.transfers': 'Transfer history',
  'br.status': 'Status',
  'br.complete': 'Complete',
  'br.cancel': 'Cancel',
  'br.pending': 'Pending',
  'br.completed': 'Completed',
  'br.cancelled': 'Cancelled',
  'br.noTransfers': 'No transfers yet.',
  'br.default': 'Default',
  'br.new': 'New branch',
  'br.name': 'Branch name',
  'br.address': 'Address',
  'br.phone': 'Phone',

  'rep.title': 'Reports & intelligence',
  'rep.subtitle': 'Your weekly AI briefing, margins and slow movers.',
  'rep.weekly': 'Weekly AI report',
  'rep.generate': 'Generate report',
  'rep.generating': 'Generating…',
  'rep.latest': 'Latest briefing',
  'rep.narrative': 'What the numbers say',
  'rep.revenue': 'Revenue',
  'rep.profit': 'Profit',
  'rep.orders': 'Orders',
  'rep.units': 'Units sold',
  'rep.stockValue': 'Stock value',
  'rep.restock': 'Restock priorities',
  'rep.expiring': 'Expiring batches',
  'rep.deadStock': 'Dead stock',
  'rep.deadSub': 'No sales in the last 60 days',
  'rep.profitTitle': 'Profit margin by product',
  'rep.profitSub': 'Last 30 days of sales',
  'rep.margin': 'Margin',
  'rep.units30': 'Units 30d',
  'rep.revenue30': 'Revenue 30d',
  'rep.profit30': 'Profit 30d',
  'rep.capital': 'Capital tied up',
  'rep.lastSold': 'Last sold',
  'rep.days': 'days',
  'rep.discount': 'Suggested discount',
  'rep.exportProducts': 'Products',
  'rep.exportSales': 'Sales',
  'rep.exportMovements': 'Stock ledger',
  'rep.noReport': 'No report generated yet',
  'rep.noReportSub': 'Generate your first AI briefing — it takes a few seconds.',
  'rep.period': 'Period',
  'rep.change': 'vs last week',
  'rep.topProducts': 'Top products this week',
  'rep.suggest': 'Apply discount',
  'rep.exportTitle': 'Export data',
  'rep.exportSub': 'CSV files open in Excel, Sheets or your accountant’s tool.',

  'chat.title': 'Veltory assistant',
  'chat.subtitle': 'Ask about stock, expiry, margins or what to order next.',
  'chat.placeholder': 'Ask anything about your inventory…',
  'chat.send': 'Send',
  'chat.voice': 'Voice',
  'chat.listening': 'Listening…',
  'chat.thinking': 'Thinking…',
  'chat.quick1': 'What should I reorder this week?',
  'chat.quick2': 'Which products expire soon?',
  'chat.quick3': 'What are my top sellers?',
  'chat.quick4': 'How much capital is stuck in dead stock?',
  'chat.welcome': 'Your inventory copilot',
  'chat.welcomeSub': 'I can read your live stock, sales and expiry data. Try one of the prompts below.',
  'chat.sourceOpenai': 'OpenAI',
  'chat.sourceRules': 'On-device rules',
  'chat.disclaimer': 'Answers use your live inventory data. Always verify before ordering.',
  'chat.voiceUnsupported': 'Voice input is not supported in this browser.',
  'chat.voiceHint': 'Speak your question',

  'set.title': 'Settings',
  'set.subtitle': 'Company, team, integrations and preferences.',
  'set.company': 'Company',
  'set.team': 'Team',
  'set.integrations': 'Integrations',
  'set.notifications': 'Notifications',
  'set.preferences': 'Preferences',
  'set.companyName': 'Company name',
  'set.currency': 'Currency code',
  'set.taxRate': 'Default tax rate (%)',
  'set.language': 'Language',
  'set.alerts': 'Low stock alerts',
  'set.weekly': 'Weekly AI report email',
  'set.save': 'Save changes',
  'set.staff': 'Team members',
  'set.addStaff': 'Add team member',
  'set.role': 'Role',
  'set.branch': 'Branch',
  'set.active': 'Active',
  'set.inactive': 'Inactive',
  'set.remove': 'Deactivate',
  'set.newStaff': 'New team member',
  'set.password': 'Temporary password',
  'set.admin': 'Admin',
  'set.staffRole': 'Staff',
  'set.integrationTitle': 'Connect your selling websites',
  'set.integrationSub': 'Send orders from Shopify, WooCommerce or a custom storefront straight into inventory.',
  'set.addIntegration': 'Add integration',
  'set.webhook': 'Webhook URL',
  'set.copy': 'Copy URL',
  'set.apiKey': 'API key',
  'set.channel': 'Channel',
  'set.activeToggle': 'Active',
  'set.noIntegrations': 'No storefront connected yet.',
  'set.testTitle': 'Send a test notification',
  'set.testSub': 'Uses your configured SMTP or Twilio account; otherwise messages are queued in the outbox.',
  'set.channelEmail': 'Email',
  'set.channelWhatsapp': 'WhatsApp',
  'set.recipient': 'Recipient',
  'set.message': 'Message',
  'set.sendTest': 'Send test',
  'set.theme': 'Theme',
  'set.dark': 'Dark',
  'set.light': 'Light',
  'set.english': 'English',
  'set.bangla': 'বাংলা',
  'set.companyInfo': 'Business details',
  'set.staffSub': 'Admins manage everything. Staff can sell and adjust stock.',
  'set.outbox': 'Recent notifications',
  'set.noOutbox': 'Nothing sent yet.',
  'set.integrationCreated': 'Integration created',
  'set.integrationHint': 'POST orders to this URL with your SKUs. Stock is deducted and an invoice number is returned.',
  'set.branchOptional': 'Optional',

  'act.title': 'Activity history',
  'act.subtitle': 'Every sale, stock change and admin action, in order.',
  'act.empty': 'No activity recorded yet.',
  'act.by': 'by',

  'status.queued': 'Queued',
  'status.sent': 'Sent',
  'status.failed': 'Failed',
  'status.paid': 'Paid',
  'status.due': 'Due',
  'status.refunded': 'Refunded',
};
```

## `frontend\src\i18n\bn.js`

```javascript
export default {
  'app.name': 'ভেল্টরি',
  'app.tagline': 'এআই ইনভেন্টরি ওএস',

  'nav.workspace': 'ওয়ার্কস্পেস',
  'nav.intelligence': 'বুদ্ধিমত্তা',
  'nav.dashboard': 'ড্যাশবোর্ড',
  'nav.products': 'পণ্যসমূহ',
  'nav.pos': 'বিক্রয় (POS)',
  'nav.suppliers': 'সরবরাহকারী',
  'nav.branches': 'শাখা',
  'nav.reports': 'রিপোর্ট',
  'nav.assistant': 'এআই সহকারী',
  'nav.activity': 'কার্যক্রম',
  'nav.settings': 'সেটিংস',
  'nav.logout': 'সাইন আউট',
  'nav.copilot': 'এআই কোপাইলট',
  'nav.copilotSub': 'যেকোনো পণ্য সম্পর্কে জিজ্ঞাসা করুন',
  'nav.openCopilot': 'সহকারী খুলুন',

  'common.search': 'খুঁজুন',
  'common.save': 'সংরক্ষণ',
  'common.saving': 'সংরক্ষণ হচ্ছে…',
  'common.cancel': 'বাতিল',
  'common.add': 'যোগ করুন',
  'common.edit': 'সম্পাদনা',
  'common.delete': 'মুছুন',
  'common.close': 'বন্ধ',
  'common.loading': 'লোড হচ্ছে…',
  'common.export': 'CSV ডাউনলোড',
  'common.viewAll': 'সব দেখুন',
  'common.name': 'নাম',
  'common.email': 'ইমেইল',
  'common.phone': 'ফোন',
  'common.address': 'ঠিকানা',
  'common.status': 'অবস্থা',
  'common.actions': 'কাজ',
  'common.qty': 'পরিমাণ',
  'common.price': 'মূল্য',
  'common.total': 'মোট',
  'common.category': 'বিভাগ',
  'common.sku': 'এসকেইউ',
  'common.stock': 'স্টক',
  'common.notes': 'নোট',
  'common.optional': 'ঐচ্ছিক',
  'common.unit': 'একক',
  'common.date': 'তারিখ',
  'common.all': 'সব',
  'common.today': 'আজ',
  'common.none': 'কিছু নেই',
  'common.retry': 'আবার চেষ্টা করুন',
  'common.new': 'নতুন',
  'common.open': 'খুলুন',
  'common.copy': 'কপি',
  'common.copied': 'কপি হয়েছে',
  'common.error': 'কিছু একটা সমস্যা হয়েছে',
  'common.saved': 'সংরক্ষিত',
  'common.required': 'আবশ্যক',
  'common.currency': 'মুদ্রা',
  'common.noData': 'এখনও কোনো তথ্য নেই',

  'auth.welcomeBack': 'স্বাগতম',
  'auth.signInSub': 'আপনার স্টকের অবস্থা দেখতে সাইন ইন করুন।',
  'auth.email': 'ইমেইল',
  'auth.password': 'পাসওয়ার্ড',
  'auth.signIn': 'সাইন ইন',
  'auth.signingIn': 'সাইন ইন হচ্ছে…',
  'auth.createAccount': 'আপনার ওয়ার্কস্পেস তৈরি করুন',
  'auth.createSub': 'এক মিনিটেই প্রতিষ্ঠান সেট করুন। কোনো কার্ড লাগবে না।',
  'auth.companyName': 'প্রতিষ্ঠান / দোকানের নাম',
  'auth.fullName': 'আপনার পূর্ণ নাম',
  'auth.haveAccount': 'আগেই অ্যাকাউন্ট আছে?',
  'auth.noAccount': 'ভেল্টরিতে নতুন?',
  'auth.signUp': 'অ্যাকাউন্ট তৈরি করুন',
  'auth.demoTitle': 'ডেমো ওয়ার্কস্পেস দেখুন',
  'auth.demoHint': 'admin@veltory.app · Admin@123',
  'auth.useDemo': 'ডেমো তথ্য বসান',
  'auth.or': 'অথবা',
  'auth.facebook': 'ফেসবুক দিয়ে চালিয়ে যান',
  'auth.brandLine1': 'স্টক যা',
  'auth.brandLine2': 'আগেই ভেবে রাখে।',
  'auth.brandSub': 'ছোট ব্যবসার জন্য এআই ইনভেন্টরি, বিক্রয় ও চাহিদার পূর্বাভাস।',
  'auth.point1': 'শেষ হওয়ার আগেই চাহিদার পূর্বাভাস',
  'auth.point2': 'মেয়াদ ও মৃত স্টক আগেই শনাক্ত',
  'auth.point3': 'যেকোনো ডিভাইস থেকে বিক্রয়, স্ক্যান ও ইনভয়েস',
  'auth.trusted': 'মুদি দোকান, ফার্মেসি, খুচরা ও পাইকারির জন্য তৈরি',
  'auth.passwordHint': 'কমপক্ষে ৮ অক্ষর',
  'auth.fbUnavailable': 'ফেসবুক লগইনের জন্য সার্ভারে FACEBOOK_APP_ID সেট করতে হবে।',
  'auth.accountCreated': 'ওয়ার্কস্পেস তৈরি হয়েছে',

  'dash.hello': 'আবারও স্বাগতম',
  'dash.subtitle': 'আজ আপনার ইনভেন্টরির সারসংক্ষেপ।',
  'dash.stockValue': 'স্টকের মূল্য',
  'dash.revenue30': 'আয় · ৩০ দিন',
  'dash.profit30': 'লাভ · ৩০ দিন',
  'dash.lowStock': 'কম স্টকের পণ্য',
  'dash.salesTrend': 'বিক্রয়ের প্রবণতা',
  'dash.last30': 'গত ৩০ দিন',
  'dash.topProducts': 'সর্বাধিক বিক্রীত',
  'dash.byRevenue': 'আয় অনুযায়ী',
  'dash.categoryMix': 'বিভাগীয় বিন্যাস',
  'dash.lowStockTitle': 'রিস্টক প্রয়োজন',
  'dash.expiringTitle': 'শীঘ্রই মেয়াদ শেষ',
  'dash.aiTitle': 'এআই অ্যাকশন প্ল্যান',
  'dash.aiSub': 'আপনার লাইভ স্টক ও বিক্রয় থেকে তৈরি',
  'dash.recentSales': 'সাম্প্রতিক বিক্রয়',
  'dash.viewReports': 'রিপোর্ট দেখুন',
  'dash.noSales': 'এখনও কোনো বিক্রয় নেই।',
  'dash.restock': 'রিস্টক',
  'dash.expires': 'মেয়াদ',
  'dash.orders': 'অর্ডার',
  'dash.units': 'একক',
  'dash.askAi': 'সহকারীকে জিজ্ঞাসা করুন',
  'dash.salesToday': 'আজকের বিক্রয়',
  'dash.deadStock': 'মৃত স্টকে বাঁধা মূলধন',

  'products.title': 'পণ্যসমূহ',
  'products.subtitle': 'প্রতিটি পণ্য, ব্যাচ, মূল্য ও মেয়াদ এক জায়গায়।',
  'products.add': 'পণ্য যোগ করুন',
  'products.search': 'নাম, এসকেইউ বা বারকোড খুঁজুন…',
  'products.lowOnly': 'শুধু কম স্টক',
  'products.allCategories': 'সব বিভাগ',
  'products.margin': 'মার্জিন',
  'products.nearestExpiry': 'নিকটতম মেয়াদ',
  'products.empty': 'এই তালিকায় কোনো পণ্য নেই।',
  'products.emptySub': 'প্রথম পণ্য যোগ করুন বা ফিল্টার মুছুন।',
  'products.new': 'নতুন পণ্য',
  'products.edit': 'পণ্য সম্পাদনা',
  'products.adjust': 'স্টক সমন্বয়',
  'products.barcode': 'বারকোড',
  'products.reorder': 'রিস্টক লেভেল',
  'products.cost': 'ক্রয়মূল্য',
  'products.selling': 'বিক্রয়মূল্য',
  'products.openingQty': 'প্রারম্ভিক পরিমাণ',
  'products.expiryTracked': 'মেয়াদ ট্র্যাক করুন',
  'products.expiryDate': 'মেয়াদ শেষের তারিখ',
  'products.supplier': 'সরবরাহকারী',
  'products.imageUrl': 'ছবির লিংক',
  'products.deleteConfirm': 'এই পণ্যটি আর্কাইভ করবেন? ইতিহাস থেকে যাবে।',
  'products.adjustTitle': 'স্টক মুভমেন্ট',
  'products.adjustSub': 'স্টক ইন, আউট, ক্ষতি, ফেরত বা পুনঃগণনা লিপিবদ্ধ করুন।',
  'products.type': 'মুভমেন্টের ধরন',
  'products.typeIn': 'স্টক ইন',
  'products.typeOut': 'স্টক আউট',
  'products.typeAdjust': 'পুনঃগণনা / নির্দিষ্ট মান',
  'products.typeDamage': 'ক্ষতিগ্রস্ত',
  'products.typeReturn': 'ফেরত',
  'products.note': 'নোট',
  'products.batchNo': 'ব্যাচ নম্বর',
  'products.export': 'পণ্য এক্সপোর্ট',
  'products.count': 'পণ্য',
  'products.scanTitle': 'বারকোড স্ক্যান',
  'products.scanHint': 'ক্যামেরা বারকোডের দিকে ধরুন বা কোড লিখুন।',
  'products.manualCode': 'বারকোড / এসকেইউ লিখুন',
  'products.found': 'পণ্য পাওয়া গেছে',
  'products.notFound': 'এই কোডে কোনো পণ্য নেই।',
  'products.scan': 'স্ক্যান',
  'products.unitPlaceholder': 'পিস, কেজি, বক্স…',
  'products.skuHint': 'খালি রাখলে স্বয়ংক্রিয়ভাবে তৈরি হবে',

  'pos.title': 'বিক্রয় কেন্দ্র',
  'pos.subtitle': 'স্ক্যান করুন, বিক্রি করুন, সেকেন্ডে পিডিএফ রসিদ দিন।',
  'pos.search': 'পণ্য খুঁজুন বা স্ক্যান করুন…',
  'pos.all': 'সব',
  'pos.cart': 'বর্তমান কার্ট',
  'pos.empty': 'কার্ট খালি',
  'pos.emptySub': 'বিক্রয় শুরু করতে একটি পণ্যে ট্যাপ করুন।',
  'pos.subtotal': 'উপমোট',
  'pos.discount': 'ছাড়',
  'pos.tax': 'কর',
  'pos.total': 'মোট',
  'pos.payment': 'পেমেন্ট মাধ্যম',
  'pos.cash': 'নগদ',
  'pos.card': 'কার্ড',
  'pos.bkash': 'বিকাশ',
  'pos.customer': 'গ্রাহকের নাম',
  'pos.walkIn': 'সাধারণ গ্রাহক',
  'pos.checkout': 'বিক্রয় সম্পন্ন করুন',
  'pos.selling': 'প্রক্রিয়া চলছে…',
  'pos.invoiceTitle': 'বিক্রয় সম্পন্ন',
  'pos.invoiceSub': 'স্টক হালনাগাদ হয়েছে এবং লেজার লেখা হয়েছে।',
  'pos.download': 'পিডিএফ ইনভয়েস ডাউনলোড',
  'pos.newSale': 'নতুন বিক্রয়',
  'pos.offline': 'অফলাইন',
  'pos.online': 'লাইভ',
  'pos.queued': 'বিক্রয় অফলাইনে সংরক্ষিত — স্বয়ংক্রিয়ভাবে সিঙ্ক হবে।',
  'pos.queue': 'সারিতে',
  'pos.synced': 'অফলাইন বিক্রয় সিঙ্ক হয়েছে',
  'pos.scan': 'স্ক্যান',
  'pos.added': 'কার্টে যোগ হয়েছে',
  'pos.recent': 'সাম্প্রতিক বিক্রয়',
  'pos.noSales': 'আজ এখনও কোনো বিক্রয় নেই।',
  'pos.outOfStock': 'স্টক নেই',
  'pos.clear': 'কার্ট খালি করুন',
  'pos.taxRate': 'করের হার',
  'pos.stockLeft': 'বাকি',
  'pos.phone': 'ফোন',
  'pos.items': 'আইটেম',

  'sup.title': 'সরবরাহকারী ও ক্রয়',
  'sup.subtitle': 'কাকে কল করবেন, কী অর্ডার করবেন, কখন আসবে — সব জানুন।',
  'sup.add': 'সরবরাহকারী যোগ করুন',
  'sup.reorderTitle': 'রিস্টক পরামর্শ',
  'sup.reorderSub': 'স্টক, রিস্টক পয়েন্ট ও লিড টাইমের ভিত্তিতে।',
  'sup.suggested': 'প্রস্তাবিত পরিমাণ',
  'sup.order': 'পিও তৈরি',
  'sup.directory': 'সরবরাহকারী তালিকা',
  'sup.products': 'পণ্য',
  'sup.low': 'কম স্টক',
  'sup.empty': 'এখনও কোনো সরবরাহকারী নেই।',
  'sup.new': 'নতুন সরবরাহকারী',
  'sup.contact': 'যোগাযোগ ব্যক্তি',
  'sup.leadTime': 'লিড টাইম (দিন)',
  'sup.whatsapp': 'হোয়াটসঅ্যাপ',
  'sup.poTitle': 'ক্রয় আদেশ',
  'sup.poSub': 'অর্ডার গ্রহণ করলে স্টক ও ব্যাচ স্বয়ংক্রিয়ভাবে যোগ হয়।',
  'sup.createPo': 'নতুন ক্রয় আদেশ',
  'sup.receive': 'গ্রহণ করুন',
  'sup.received': 'গৃহীত',
  'sup.pending': 'অপেক্ষমাণ',
  'sup.noPo': 'এখনও কোনো ক্রয় আদেশ নেই।',
  'sup.selectSupplier': 'সরবরাহকারী নির্বাচন',
  'sup.expected': 'প্রত্যাশিত তারিখ',
  'sup.orderQty': 'অর্ডার পরিমাণ',
  'sup.unitCost': 'একক ক্রয়মূল্য',
  'sup.poCreated': 'ক্রয় আদেশ তৈরি হয়েছে',
  'sup.poTotal': 'অর্ডার মোট',
  'sup.items': 'আইটেম',

  'br.title': 'শাখা ও স্থানান্তর',
  'br.subtitle': 'এক প্রতিষ্ঠান, অনেক কাউন্টার — স্টকের হিসাব সবসময় ঠিক।',
  'br.add': 'শাখা যোগ করুন',
  'br.units': 'হাতে থাকা একক',
  'br.products': 'পণ্য',
  'br.staff': 'কর্মী',
  'br.transferTitle': 'স্টক স্থানান্তর',
  'br.transferSub': 'মেয়াদ না হারিয়ে শাখার মধ্যে ব্যাচ সরান।',
  'br.from': 'যে শাখা থেকে',
  'br.to': 'যে শাখায়',
  'br.product': 'পণ্য',
  'br.qty': 'পরিমাণ',
  'br.note': 'নোট',
  'br.create': 'স্থানান্তর তৈরি',
  'br.transfers': 'স্থানান্তরের ইতিহাস',
  'br.status': 'অবস্থা',
  'br.complete': 'সম্পন্ন করুন',
  'br.cancel': 'বাতিল',
  'br.pending': 'অপেক্ষমাণ',
  'br.completed': 'সম্পন্ন',
  'br.cancelled': 'বাতিল',
  'br.noTransfers': 'এখনও কোনো স্থানান্তর নেই।',
  'br.default': 'ডিফল্ট',
  'br.new': 'নতুন শাখা',
  'br.name': 'শাখার নাম',
  'br.address': 'ঠিকানা',
  'br.phone': 'ফোন',

  'rep.title': 'রিপোর্ট ও বুদ্ধিমত্তা',
  'rep.subtitle': 'সাপ্তাহিক এআই ব্রিফিং, মার্জিন ও ধীরগতির পণ্য।',
  'rep.weekly': 'সাপ্তাহিক এআই রিপোর্ট',
  'rep.generate': 'রিপোর্ট তৈরি করুন',
  'rep.generating': 'তৈরি হচ্ছে…',
  'rep.latest': 'সর্বশেষ ব্রিফিং',
  'rep.narrative': 'সংখ্যাগুলো যা বলছে',
  'rep.revenue': 'আয়',
  'rep.profit': 'লাভ',
  'rep.orders': 'অর্ডার',
  'rep.units': 'বিক্রীত একক',
  'rep.stockValue': 'স্টকের মূল্য',
  'rep.restock': 'রিস্টক অগ্রাধিকার',
  'rep.expiring': 'মেয়াদ শেষ হওয়া ব্যাচ',
  'rep.deadStock': 'মৃত স্টক',
  'rep.deadSub': 'গত ৬০ দিনে কোনো বিক্রয় নেই',
  'rep.profitTitle': 'পণ্যভিত্তিক লাভের মার্জিন',
  'rep.profitSub': 'গত ৩০ দিনের বিক্রয়',
  'rep.margin': 'মার্জিন',
  'rep.units30': 'একক ৩০ দিন',
  'rep.revenue30': 'আয় ৩০ দিন',
  'rep.profit30': 'লাভ ৩০ দিন',
  'rep.capital': 'বাঁধা মূলধন',
  'rep.lastSold': 'সর্বশেষ বিক্রয়',
  'rep.days': 'দিন',
  'rep.discount': 'প্রস্তাবিত ছাড়',
  'rep.exportProducts': 'পণ্য',
  'rep.exportSales': 'বিক্রয়',
  'rep.exportMovements': 'স্টক লেজার',
  'rep.noReport': 'এখনও কোনো রিপোর্ট তৈরি হয়নি',
  'rep.noReportSub': 'প্রথম এআই ব্রিফিং তৈরি করুন — কয়েক সেকেন্ড লাগবে।',
  'rep.period': 'সময়কাল',
  'rep.change': 'গত সপ্তাহের তুলনায়',
  'rep.topProducts': 'এই সপ্তাহের সেরা পণ্য',
  'rep.suggest': 'ছাড় প্রয়োগ',
  'rep.exportTitle': 'ডেটা এক্সপোর্ট',
  'rep.exportSub': 'CSV ফাইল Excel, Sheets বা হিসাবরক্ষকের টুলে খোলে।',

  'chat.title': 'ভেল্টরি সহকারী',
  'chat.subtitle': 'স্টক, মেয়াদ, মার্জিন বা পরবর্তী অর্ডার নিয়ে জিজ্ঞাসা করুন।',
  'chat.placeholder': 'আপনার ইনভেন্টরি নিয়ে যা খুশি জিজ্ঞাসা করুন…',
  'chat.send': 'পাঠান',
  'chat.voice': 'ভয়েস',
  'chat.listening': 'শুনছে…',
  'chat.thinking': 'ভাবছে…',
  'chat.quick1': 'এই সপ্তাহে কী রিস্টক করব?',
  'chat.quick2': 'কোন পণ্যের মেয়াদ শীঘ্রই শেষ?',
  'chat.quick3': 'আমার সেরা বিক্রীত পণ্য কোনগুলো?',
  'chat.quick4': 'মৃত স্টকে কত মূলধন বাঁধা?',
  'chat.welcome': 'আপনার ইনভেন্টরি কোপাইলট',
  'chat.welcomeSub': 'আমি আপনার লাইভ স্টক, বিক্রয় ও মেয়াদের তথ্য পড়তে পারি। নিচের প্রম্পট ব্যবহার করুন।',
  'chat.sourceOpenai': 'ওপেনএআই',
  'chat.sourceRules': 'স্থানীয় নিয়ম',
  'chat.disclaimer': 'উত্তরগুলো আপনার লাইভ ইনভেন্টরি ডেটা ব্যবহার করে। অর্ডারের আগে যাচাই করুন।',
  'chat.voiceUnsupported': 'এই ব্রাউজারে ভয়েস ইনপুট সমর্থিত নয়।',
  'chat.voiceHint': 'আপনার প্রশ্ন বলুন',

  'set.title': 'সেটিংস',
  'set.subtitle': 'প্রতিষ্ঠান, দল, ইন্টিগ্রেশন ও পছন্দসমূহ।',
  'set.company': 'প্রতিষ্ঠান',
  'set.team': 'দল',
  'set.integrations': 'ইন্টিগ্রেশন',
  'set.notifications': 'বিজ্ঞপ্তি',
  'set.preferences': 'পছন্দসমূহ',
  'set.companyName': 'প্রতিষ্ঠানের নাম',
  'set.currency': 'মুদ্রা কোড',
  'set.taxRate': 'ডিফল্ট করহার (%)',
  'set.language': 'ভাষা',
  'set.alerts': 'কম স্টক সতর্কতা',
  'set.weekly': 'সাপ্তাহিক এআই রিপোর্ট ইমেইল',
  'set.save': 'পরিবর্তন সংরক্ষণ',
  'set.staff': 'দলের সদস্য',
  'set.addStaff': 'সদস্য যোগ করুন',
  'set.role': 'ভূমিকা',
  'set.branch': 'শাখা',
  'set.active': 'সক্রিয়',
  'set.inactive': 'নিষ্ক্রিয়',
  'set.remove': 'নিষ্ক্রিয় করুন',
  'set.newStaff': 'নতুন সদস্য',
  'set.password': 'অস্থায়ী পাসওয়ার্ড',
  'set.admin': 'অ্যাডমিন',
  'set.staffRole': 'কর্মী',
  'set.integrationTitle': 'আপনার বিক্রয় ওয়েবসাইট সংযুক্ত করুন',
  'set.integrationSub': 'Shopify, WooCommerce বা কাস্টম স্টোর থেকে অর্ডার সরাসরি ইনভেন্টরিতে পাঠান।',
  'set.addIntegration': 'ইন্টিগ্রেশন যোগ করুন',
  'set.webhook': 'ওয়েবহুক URL',
  'set.copy': 'URL কপি',
  'set.apiKey': 'এপিআই কী',
  'set.channel': 'চ্যানেল',
  'set.activeToggle': 'সক্রিয়',
  'set.noIntegrations': 'এখনও কোনো স্টোর সংযুক্ত নেই।',
  'set.testTitle': 'পরীক্ষামূলক বিজ্ঞপ্তি পাঠান',
  'set.testSub': 'আপনার SMTP বা Twilio অ্যাকাউন্ট ব্যবহার করে; না থাকলে আউটবক্সে জমা হবে।',
  'set.channelEmail': 'ইমেইল',
  'set.channelWhatsapp': 'হোয়াটসঅ্যাপ',
  'set.recipient': 'প্রাপক',
  'set.message': 'বার্তা',
  'set.sendTest': 'পরীক্ষা পাঠান',
  'set.theme': 'থিম',
  'set.dark': 'ডার্ক',
  'set.light': 'লাইট',
  'set.english': 'English',
  'set.bangla': 'বাংলা',
  'set.companyInfo': 'ব্যবসার তথ্য',
  'set.staffSub': 'অ্যাডমিন সব কিছু চালান। কর্মী বিক্রয় ও স্টক সমন্বয় করতে পারেন।',
  'set.outbox': 'সাম্প্রতিক বিজ্ঞপ্তি',
  'set.noOutbox': 'এখনও কিছু পাঠানো হয়নি।',
  'set.integrationCreated': 'ইন্টিগ্রেশন তৈরি হয়েছে',
  'set.integrationHint': 'আপনার এসকেইউসহ এই URL-এ অর্ডার POST করুন। স্টক কমে যাবে এবং ইনভয়েস নম্বর ফিরে আসবে।',
  'set.branchOptional': 'ঐচ্ছিক',

  'act.title': 'কার্যক্রমের ইতিহাস',
  'act.subtitle': 'প্রতিটি বিক্রয়, স্টক পরিবর্তন ও অ্যাডমিন কাজ ক্রমানুসারে।',
  'act.empty': 'এখনও কোনো কার্যক্রম নেই।',
  'act.by': 'সম্পাদনকারী',

  'status.queued': 'সারিতে',
  'status.sent': 'পাঠানো হয়েছে',
  'status.failed': 'ব্যর্থ',
  'status.paid': 'পরিশোধিত',
  'status.due': 'বাকি',
  'status.refunded': 'ফেরত',
};
```

## `frontend\src\context\AuthContext.jsx`

```jsx
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { api, getToken, setToken } from '../lib/api.js';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    if (!getToken()) {
      setLoading(false);
      return undefined;
    }
    api.get('/auth/me')
      .then((data) => {
        if (active) setUser(data.user);
      })
      .catch(() => {
        setToken(null);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const login = useCallback(async (email, password) => {
    const data = await api.post('/auth/login', { email, password });
    setToken(data.token);
    setUser(data.user);
    return data.user;
  }, []);

  const register = useCallback(async (payload) => {
    const data = await api.post('/auth/register', payload);
    setToken(data.token);
    setUser(data.user);
    return data.user;
  }, []);

  const facebookLogin = useCallback(async (payload) => {
    const data = await api.post('/auth/facebook', payload);
    setToken(data.token);
    setUser(data.user);
    return data.user;
  }, []);

  const logout = useCallback(() => {
    setToken(null);
    setUser(null);
  }, []);

  const value = useMemo(
    () => ({ user, setUser, loading, login, register, facebookLogin, logout }),
    [user, loading, login, register, facebookLogin, logout],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export const useAuth = () => useContext(AuthContext);
```

## `frontend\src\context\ThemeContext.jsx`

```jsx
import { createContext, useContext, useEffect, useState } from 'react';

const ThemeContext = createContext(null);

export function ThemeProvider({ children }) {
  const [theme, setTheme] = useState(() => {
    try {
      return localStorage.getItem('veltory_theme') || 'dark';
    } catch {
      return 'dark';
    }
  });

  useEffect(() => {
    document.documentElement.classList.toggle('light', theme === 'light');
    try {
      localStorage.setItem('veltory_theme', theme);
    } catch {
      /* private mode */
    }
    const meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', theme === 'light' ? '#eef2fb' : '#05070f');
  }, [theme]);

  const toggle = () => setTheme((current) => (current === 'dark' ? 'light' : 'dark'));

  return (
    <ThemeContext.Provider value={{ theme, setTheme, toggle }}>
      {children}
    </ThemeContext.Provider>
  );
}

export const useTheme = () => useContext(ThemeContext);
```

## `frontend\src\context\I18nContext.jsx`

```jsx
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import en from '../i18n/en.js';
import bn from '../i18n/bn.js';

const dictionaries = { en, bn };
const I18nContext = createContext(null);

export function I18nProvider({ children }) {
  const [lang, setLang] = useState(() => {
    try {
      return localStorage.getItem('veltory_lang') || 'en';
    } catch {
      return 'en';
    }
  });

  useEffect(() => {
    try {
      localStorage.setItem('veltory_lang', lang);
    } catch {
      /* ignore */
    }
    document.documentElement.lang = lang;
  }, [lang]);

  const t = useCallback((key, vars) => {
    const table = dictionaries[lang] || en;
    let text = table[key] ?? en[key] ?? key;
    if (vars) {
      for (const [name, value] of Object.entries(vars)) {
        text = text.split(`{${name}}`).join(String(value));
      }
    }
    return text;
  }, [lang]);

  const toggle = () => setLang((current) => (current === 'en' ? 'bn' : 'en'));

  const value = useMemo(() => ({ lang, setLang, toggle, t }), [lang, t]);

  return <I18nContext.Provider value={value}>{children}</I18nContext.Provider>;
}

export const useI18n = () => useContext(I18nContext);
```

## `frontend\src\lib\api.js`

```javascript
const BASE = import.meta.env.VITE_API_URL || 'http://localhost:4000/api';
const TOKEN_KEY = 'veltory_token';
const QUEUE_KEY = 'veltory_sales_queue';

export const getToken = () => localStorage.getItem(TOKEN_KEY);
export const setToken = (token) => {
  if (token) localStorage.setItem(TOKEN_KEY, token);
  else localStorage.removeItem(TOKEN_KEY);
};

export class ApiError extends Error {
  constructor(message, status = 0, details = null) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.details = details;
  }
}

async function request(path, { method = 'GET', body, headers = {} } = {}) {
  const options = { method, headers: { ...headers } };
  if (body !== undefined) {
    options.headers['Content-Type'] = 'application/json';
    options.body = JSON.stringify(body);
  }
  const token = getToken();
  if (token) options.headers.Authorization = `Bearer ${token}`;

  let response;
  try {
    response = await fetch(`${BASE}${path}`, options);
  } catch {
    if (path === '/sales' && method === 'POST' && body?.clientRef) {
      enqueueSale(body);
      return { queued: true, offline: true };
    }
    throw new ApiError('You appear to be offline. Please check your connection.', 0);
  }

  if (!response.ok) {
    let payload = {};
    try {
      payload = await response.json();
    } catch {
      /* non-JSON error body */
    }
    throw new ApiError(payload.error || `Request failed (${response.status})`, response.status, payload.details);
  }

  if (response.status === 204) return null;
  return response.json();
}

export const api = {
  get: (path) => request(path),
  post: (path, body) => request(path, { method: 'POST', body }),
  patch: (path, body) => request(path, { method: 'PATCH', body }),
  del: (path) => request(path, { method: 'DELETE' }),
};

export async function download(path, filename) {
  const token = getToken();
  const response = await fetch(`${BASE}${path}`, {
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  });
  if (!response.ok) throw new ApiError('Download failed', response.status);
  const blob = await response.blob();
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = url;
  anchor.download = filename;
  document.body.appendChild(anchor);
  anchor.click();
  anchor.remove();
  URL.revokeObjectURL(url);
}

/* ---------------- Offline POS queue ---------------- */

export function getQueue() {
  try {
    return JSON.parse(localStorage.getItem(QUEUE_KEY) || '[]');
  } catch {
    return [];
  }
}

function persistQueue(queue) {
  localStorage.setItem(QUEUE_KEY, JSON.stringify(queue));
  window.dispatchEvent(new Event('veltory:queue'));
}

export function enqueueSale(payload) {
  const queue = getQueue();
  queue.push({
    ...payload,
    clientRef: payload.clientRef || `offline-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
  });
  persistQueue(queue);
}

export async function flushQueue() {
  const queue = getQueue();
  if (!queue.length) return { flushed: 0, remaining: 0 };

  const remaining = [];
  let flushed = 0;
  const token = getToken();

  for (const sale of queue) {
    try {
      const response = await fetch(`${BASE}/sales`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
        body: JSON.stringify(sale),
      });
      if (response.ok) flushed += 1;
      else if (response.status >= 500) remaining.push(sale);
      // 4xx means the payload can never succeed — drop it rather than loop forever.
    } catch {
      remaining.push(sale);
    }
  }

  persistQueue(remaining);
  if (flushed) window.dispatchEvent(new CustomEvent('veltory:synced', { detail: { flushed } }));
  return { flushed, remaining: remaining.length };
}

window.addEventListener('online', () => {
  flushQueue().catch(() => {});
});
```

## `frontend\src\lib\format.js`

```javascript
export const money = (value, currency = 'BDT') => {
  const number = Number(value || 0);
  return `${currency} ${number.toLocaleString('en-US', {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  })}`;
};

export const compactMoney = (value, currency = 'BDT') => {
  const number = Number(value || 0);
  if (Math.abs(number) >= 1_000_000) return `${currency} ${(number / 1_000_000).toFixed(1)}M`;
  if (Math.abs(number) >= 1_000) return `${currency} ${(number / 1_000).toFixed(1)}k`;
  return money(number, currency);
};

export const number = (value) => Number(value || 0).toLocaleString('en-US');

export const dateShort = (value) =>
  value
    ? new Date(value).toLocaleDateString('en-GB', { day: '2-digit', month: 'short' })
    : '—';

export const dateTime = (value) =>
  value
    ? new Date(value).toLocaleString('en-GB', {
        day: '2-digit',
        month: 'short',
        hour: '2-digit',
        minute: '2-digit',
      })
    : '—';

export const daysLeft = (value) => {
  if (!value) return null;
  const diff = new Date(value).setHours(0, 0, 0, 0) - new Date().setHours(0, 0, 0, 0);
  return Math.round(diff / 86_400_000);
};

export const stockTone = (stock, reorder) => {
  if (Number(stock) <= 0) return 'danger';
  if (Number(stock) <= Number(reorder)) return 'warn';
  return 'ok';
};

export const initials = (name = '') =>
  name
    .split(' ')
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join('');

export const classList = (...parts) => parts.filter(Boolean).join(' ');

export const percent = (value) => `${Number(value || 0).toFixed(1)}%`;

export const todayISO = () => new Date().toISOString().slice(0, 10);

export const addDaysISO = (days) => {
  const date = new Date();
  date.setDate(date.getDate() + days);
  return date.toISOString().slice(0, 10);
};
```

## `frontend\src\lib\useApi.js`

```javascript
import { useCallback, useEffect, useRef, useState } from 'react';
import { api } from './api.js';

/** Tiny data hook with reload + request cancellation on unmount. */
export function useApi(path, { enabled = true } = {}) {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(Boolean(path && enabled));
  const [error, setError] = useState(null);
  const alive = useRef(true);

  useEffect(() => {
    alive.current = true;
    return () => {
      alive.current = false;
    };
  }, []);

  const reload = useCallback(async () => {
    if (!path || !enabled) return;
    setLoading(true);
    setError(null);
    try {
      const result = await api.get(path);
      if (alive.current) setData(result);
    } catch (err) {
      if (alive.current) setError(err.message);
    } finally {
      if (alive.current) setLoading(false);
    }
  }, [path, enabled]);

  useEffect(() => {
    reload();
  }, [reload]);

  return { data, loading, error, reload, setData };
}

/** Debounced value for search inputs. */
export function useDebounced(value, delay = 300) {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const timer = setTimeout(() => setDebounced(value), delay);
    return () => clearTimeout(timer);
  }, [value, delay]);
  return debounced;
}
```

## `frontend\src\lib\useTilt.js`

```javascript
import { useEffect, useRef } from 'react';

/** Subtle pointer-tracked 3D tilt for glass panels. */
export function useTilt(strength = 6) {
  const ref = useRef(null);

  useEffect(() => {
    const element = ref.current;
    if (!element || !strength) return undefined;

    const handleMove = (event) => {
      const rect = element.getBoundingClientRect();
      const x = (event.clientX - rect.left) / rect.width - 0.5;
      const y = (event.clientY - rect.top) / rect.height - 0.5;
      element.style.transform = `perspective(1000px) rotateX(${(-y * strength).toFixed(2)}deg) rotateY(${(x * strength).toFixed(2)}deg)`;
    };

    const handleLeave = () => {
      element.style.transform = 'perspective(1000px) rotateX(0deg) rotateY(0deg)';
    };

    element.addEventListener('pointermove', handleMove);
    element.addEventListener('pointerleave', handleLeave);
    return () => {
      element.removeEventListener('pointermove', handleMove);
      element.removeEventListener('pointerleave', handleLeave);
    };
  }, [strength]);

  return ref;
}
```

## `frontend\src\components\Logo.jsx`

```jsx
import { Link } from 'react-router-dom';

export default function Logo({ size = 40, compact = false, to = '/' }) {
  return (
    <Link to={to} className="group flex items-center gap-3" aria-label="Veltory home">
      <img
        src="/logo-mark.png"
        alt="Veltory"
        style={{ width: size, height: Math.round(size * 0.85) }}
        className="rounded-xl bg-white/95 p-1.5 shadow-glow transition-transform duration-300 group-hover:scale-105"
      />
      {!compact && (
        <span className="leading-none">
          <span className="block font-display text-[19px] font-bold tracking-tight">Veltory</span>
          <span className="mt-1.5 block text-[9px] font-medium uppercase tracking-[0.2em] muted">
            Intelligent Inventory
          </span>
        </span>
      )}
    </Link>
  );
}
```

## `frontend\src\components\GlassCard.jsx`

```jsx
import { useTilt } from '../lib/useTilt.js';

export default function GlassCard({ children, className = '', tilt = 0, as: Tag = 'div', ...rest }) {
  const ref = useTilt(tilt);
  return (
    <Tag
      ref={tilt ? ref : undefined}
      className={`card ${tilt ? 'tilt' : ''} ${className}`}
      {...rest}
    >
      {children}
    </Tag>
  );
}
```

## `frontend\src\components\StatCard.jsx`

```jsx
const TONES = {
  indigo: 'text-indigo-300 bg-indigo-500/10 border-indigo-400/20',
  emerald: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20',
  amber: 'text-amber-300 bg-amber-500/10 border-amber-400/20',
  rose: 'text-rose-300 bg-rose-500/10 border-rose-400/20',
  violet: 'text-violet-300 bg-violet-500/10 border-violet-400/20',
  cyan: 'text-cyan-300 bg-cyan-500/10 border-cyan-400/20',
};

export default function StatCard({ icon: Icon, label, value, hint, tone = 'indigo', delay = 0 }) {
  return (
    <div
      className="card card-hover animate-fade-up p-5"
      style={{ animationDelay: `${delay}ms` }}
    >
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="truncate text-[10px] font-semibold uppercase tracking-[0.16em] muted">{label}</p>
          <p className="mt-2 font-display text-[26px] font-bold leading-none tracking-tight">{value}</p>
          {hint && <p className="mt-2 text-[11px] muted">{hint}</p>}
        </div>
        {Icon && (
          <div className={`grid h-11 w-11 shrink-0 place-items-center rounded-xl border ${TONES[tone] || TONES.indigo}`}>
            <Icon size={19} strokeWidth={1.8} />
          </div>
        )}
      </div>
    </div>
  );
}
```

## `frontend\src\components\Badge.jsx`

```jsx
const TONE_MAP = { ok: 'badge-ok', warn: 'badge-warn', danger: 'badge-danger', info: 'badge-info' };

export default function Badge({ tone = 'info', children, className = '' }) {
  return <span className={`badge ${TONE_MAP[tone] || TONE_MAP.info} ${className}`}>{children}</span>;
}

export function StockBadge({ stock, reorder }) {
  const quantity = Number(stock);
  if (quantity <= 0) return <Badge tone="danger">Out of stock</Badge>;
  if (quantity <= Number(reorder)) return <Badge tone="warn">{quantity} left</Badge>;
  return <Badge tone="ok">{quantity} in stock</Badge>;
}
```

## `frontend\src\components\Modal.jsx`

```jsx
import { useEffect } from 'react';
import { createPortal } from 'react-dom';
import { X } from 'lucide-react';

export default function Modal({ open, onClose, title, subtitle, children, wide = false, footer = null }) {
  useEffect(() => {
    if (!open) return undefined;
    const onKey = (event) => {
      if (event.key === 'Escape') onClose?.();
    };
    document.addEventListener('keydown', onKey);
    const previous = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', onKey);
      document.body.style.overflow = previous;
    };
  }, [open, onClose]);

  if (!open) return null;

  return createPortal(
    <div className="fixed inset-0 z-[80] flex items-end justify-center sm:items-center sm:p-6">
      <div className="absolute inset-0 bg-slate-950/75 backdrop-blur-sm" onClick={onClose} aria-hidden="true" />
      <div
        role="dialog"
        aria-modal="true"
        aria-label={typeof title === 'string' ? title : 'Dialog'}
        className={`relative max-h-[92vh] w-full overflow-y-auto rounded-t-2xl border border-white/10 shadow-2xl sm:rounded-2xl ${
          wide ? 'sm:max-w-3xl' : 'sm:max-w-lg'
        }`}
        style={{ background: 'var(--bg-soft)', color: 'var(--text)' }}
      >
        <div
          className="sticky top-0 z-10 flex items-start justify-between gap-4 border-b px-5 py-4 backdrop-blur-xl sm:px-6"
          style={{ borderColor: 'var(--border)', background: 'var(--bg-soft)' }}
        >
          <div>
            <h2 className="font-display text-lg font-bold tracking-tight">{title}</h2>
            {subtitle && <p className="mt-0.5 text-xs muted">{subtitle}</p>}
          </div>
          <button
            type="button"
            onClick={onClose}
            className="grid h-9 w-9 shrink-0 place-items-center rounded-lg border border-white/10 text-slate-300 transition hover:bg-white/10"
            aria-label="Close dialog"
          >
            <X size={16} />
          </button>
        </div>

        <div className="px-5 py-5 sm:px-6">{children}</div>

        {footer && (
          <div
            className="sticky bottom-0 border-t px-5 py-4 sm:px-6"
            style={{ borderColor: 'var(--border)', background: 'var(--bg-soft)' }}
          >
            {footer}
          </div>
        )}
      </div>
    </div>,
    document.body,
  );
}
```

## `frontend\src\components\PageHeader.jsx`

```jsx
export default function PageHeader({ title, subtitle, actions, eyebrow }) {
  return (
    <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div className="min-w-0">
        {eyebrow && (
          <p className="mb-1.5 text-[10px] font-semibold uppercase tracking-[0.24em] text-indigo-300/80">
            {eyebrow}
          </p>
        )}
        <h1 className="font-display text-[26px] font-bold leading-tight tracking-tight sm:text-[30px]">{title}</h1>
        {subtitle && <p className="mt-1.5 max-w-2xl text-sm leading-relaxed muted">{subtitle}</p>}
      </div>
      {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
    </div>
  );
}
```

## `frontend\src\components\EmptyState.jsx`

```jsx
import { PackageOpen } from 'lucide-react';

export default function EmptyState({ icon: Icon = PackageOpen, title, subtitle, action }) {
  return (
    <div className="flex flex-col items-center justify-center px-6 py-14 text-center">
      <div className="grid h-14 w-14 place-items-center rounded-2xl border border-white/10 bg-white/[0.04] text-slate-400">
        <Icon size={22} strokeWidth={1.6} />
      </div>
      <p className="mt-4 font-display text-base font-semibold">{title}</p>
      {subtitle && <p className="mt-1 max-w-sm text-xs leading-relaxed muted">{subtitle}</p>}
      {action && <div className="mt-4">{action}</div>}
    </div>
  );
}
```

## `frontend\src\components\Loader.jsx`

```jsx
export function Loader({ label = 'Loading…', className = '' }) {
  return (
    <div className={`flex items-center justify-center gap-3 py-12 ${className}`}>
      <span className="relative flex h-8 w-8 items-center justify-center">
        <span className="absolute inset-0 animate-ping rounded-full bg-indigo-400/20" />
        <span className="h-5 w-5 animate-spin rounded-full border-2 border-indigo-400/30 border-t-indigo-300" />
      </span>
      <span className="text-xs font-medium uppercase tracking-[0.18em] muted">{label}</span>
    </div>
  );
}

export function Skeleton({ className = '' }) {
  return (
    <div
      className={`animate-pulse rounded-xl bg-white/[0.06] ${className}`}
      style={{ backgroundImage: 'linear-gradient(90deg, transparent, rgba(255,255,255,0.05), transparent)' }}
    />
  );
}

export function ErrorNote({ message, onRetry }) {
  if (!message) return null;
  return (
    <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-rose-400/25 bg-rose-500/10 px-4 py-3 text-xs text-rose-200">
      <span>{message}</span>
      {onRetry && (
        <button type="button" onClick={onRetry} className="font-semibold underline underline-offset-4">
          Retry
        </button>
      )}
    </div>
  );
}
```

## `frontend\src\components\Charts.jsx`

```jsx
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';

export const PALETTE = ['#818cf8', '#22d3ee', '#c084fc', '#34d399', '#fbbf24', '#fb7185', '#60a5fa', '#f472b6'];

const axisProps = {
  stroke: 'var(--muted)',
  fontSize: 10,
  tickLine: false,
  axisLine: false,
  tick: { fill: 'var(--muted)' },
};

function ChartTip({ active, payload, label, formatter }) {
  if (!active || !payload?.length) return null;
  return (
    <div className="rounded-xl border border-white/10 bg-[#0b1226]/95 px-3 py-2 text-[11px] text-[#e2e8f0] shadow-2xl backdrop-blur">
      {label && <p className="mb-1 font-semibold text-white">{label}</p>}
      {payload.map((entry) => (
        <div key={entry.dataKey || entry.name} className="flex items-center gap-2">
          <span className="h-2 w-2 rounded-full" style={{ background: entry.color || entry.fill }} />
          <span className="text-[#94a3b8]">{entry.name}</span>
          <span className="ml-auto font-semibold text-white">
            {formatter ? formatter(entry.value) : Number(entry.value).toLocaleString()}
          </span>
        </div>
      ))}
    </div>
  );
}

export function RevenueChart({ data = [], height = 260, formatter }) {
  return (
    <div style={{ height }}>
      <ResponsiveContainer width="100%" height="100%">
        <AreaChart data={data} margin={{ top: 8, right: 8, left: -18, bottom: 0 }}>
          <defs>
            <linearGradient id="revenueFill" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor="#818cf8" stopOpacity={0.42} />
              <stop offset="100%" stopColor="#818cf8" stopOpacity={0.02} />
            </linearGradient>
          </defs>
          <CartesianGrid stroke="var(--border)" strokeDasharray="3 6" vertical={false} />
          <XAxis
            dataKey="date"
            {...axisProps}
            tickFormatter={(value) => String(value).slice(5)}
            minTickGap={24}
          />
          <YAxis {...axisProps} width={52} tickFormatter={(value) => (value >= 1000 ? `${Math.round(value / 1000)}k` : value)} />
          <Tooltip content={<ChartTip formatter={formatter} />} cursor={{ stroke: 'rgba(129,140,248,0.3)' }} />
          <Area
            type="monotone"
            dataKey="revenue"
            name="Revenue"
            stroke="#818cf8"
            strokeWidth={2.4}
            fill="url(#revenueFill)"
            activeDot={{ r: 4, strokeWidth: 0 }}
          />
        </AreaChart>
      </ResponsiveContainer>
    </div>
  );
}

export function TopProductsChart({ data = [], height = 250, formatter }) {
  const rows = data.map((item) => ({
    ...item,
    short: item.name.length > 18 ? `${item.name.slice(0, 17)}…` : item.name,
  }));
  return (
    <div style={{ height }}>
      <ResponsiveContainer width="100%" height="100%">
        <BarChart data={rows} layout="vertical" margin={{ top: 4, right: 12, left: 4, bottom: 0 }}>
          <CartesianGrid stroke="var(--border)" strokeDasharray="3 6" horizontal={false} />
          <XAxis type="number" {...axisProps} tickFormatter={(value) => (value >= 1000 ? `${Math.round(value / 1000)}k` : value)} />
          <YAxis type="category" dataKey="short" {...axisProps} width={112} />
          <Tooltip content={<ChartTip formatter={formatter} />} cursor={{ fill: 'rgba(129,140,248,0.06)' }} />
          <Bar dataKey="revenue" name="Revenue" radius={[0, 6, 6, 0]} barSize={14}>
            {rows.map((entry, index) => (
              <Cell key={entry.name} fill={PALETTE[index % PALETTE.length]} />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}

export function CategoryDonut({ data = [], height = 230, formatter }) {
  const rows = data.map((item) => ({ ...item, name: item.category, value: Number(item.value) }));
  return (
    <div style={{ height }}>
      <ResponsiveContainer width="100%" height="100%">
        <PieChart>
          <Tooltip content={<ChartTip formatter={formatter} />} />
          <Pie
            data={rows}
            dataKey="value"
            nameKey="name"
            innerRadius="58%"
            outerRadius="82%"
            paddingAngle={3}
            stroke="none"
          >
            {rows.map((entry, index) => (
              <Cell key={entry.name} fill={PALETTE[index % PALETTE.length]} />
            ))}
          </Pie>
        </PieChart>
      </ResponsiveContainer>
    </div>
  );
}

export function ForecastChart({ history = [], forecast = [], height = 240 }) {
  const actual = history.slice(-30).map((point) => ({ date: point.date, actual: point.value }));
  const predicted = forecast.map((point) => ({ date: point.date, predicted: point.value }));
  const merged = [...actual, ...predicted];

  return (
    <div style={{ height }}>
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={merged} margin={{ top: 8, right: 8, left: -22, bottom: 0 }}>
          <CartesianGrid stroke="var(--border)" strokeDasharray="3 6" vertical={false} />
          <XAxis dataKey="date" {...axisProps} tickFormatter={(value) => String(value).slice(5)} minTickGap={28} />
          <YAxis {...axisProps} width={46} />
          <Tooltip content={<ChartTip />} />
          <Line type="monotone" dataKey="actual" name="Actual" stroke="#22d3ee" strokeWidth={2.2} dot={false} connectNulls />
          <Line
            type="monotone"
            dataKey="predicted"
            name="Forecast"
            stroke="#c084fc"
            strokeWidth={2.2}
            strokeDasharray="5 5"
            dot={false}
            connectNulls
          />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}
```

## `frontend\src\components\BarcodeScanner.jsx`

```jsx
import { useEffect, useId, useRef, useState } from 'react';
import { Camera, CameraOff, Keyboard } from 'lucide-react';

/**
 * Camera barcode/QR scanner (html5-qrcode) with manual fallback.
 * Requires HTTPS or localhost for camera access.
 */
export default function BarcodeScanner({ onDetected }) {
  const rawId = useId();
  const elementId = `scanner-${rawId.replace(/[^a-zA-Z0-9]/g, '')}`;
  const [error, setError] = useState('');
  const [manual, setManual] = useState('');
  const scannerRef = useRef(null);
  const doneRef = useRef(false);
  const onDetectedRef = useRef(onDetected);

  useEffect(() => {
    onDetectedRef.current = onDetected;
  }, [onDetected]);

  useEffect(() => {
    let disposed = false;
    let scanner = null;

    (async () => {
      try {
        const { Html5Qrcode } = await import('html5-qrcode');
        if (disposed) return;
        scanner = new Html5Qrcode(elementId, { verbose: false });
        scannerRef.current = scanner;
        await scanner.start(
          { facingMode: 'environment' },
          { fps: 10, qrbox: { width: 250, height: 170 } },
          (text) => {
            if (doneRef.current) return;
            doneRef.current = true;
            onDetectedRef.current(String(text).trim());
            scanner.stop().catch(() => {});
          },
          () => {},
        );
      } catch (err) {
        if (!disposed) {
          setError(err?.message || 'Camera unavailable. Enter the code manually below.');
        }
      }
    })();

    return () => {
      disposed = true;
      const active = scannerRef.current;
      if (active) {
        active.stop().then(() => active.clear()).catch(() => {});
      }
    };
  }, [elementId]);

  return (
    <div className="space-y-4">
      <div className="relative overflow-hidden rounded-2xl border border-white/10 bg-black/40">
        <div id={elementId} className="min-h-[220px] w-full [&_video]:w-full" />
        <div className="pointer-events-none absolute inset-0 grid place-items-center">
          <div className="h-[150px] w-[240px] rounded-xl border-2 border-cyan-300/60 shadow-[0_0_40px_rgba(34,211,238,0.25)]">
            <div className="mx-auto mt-[72px] h-0.5 w-[200px] animate-pulse-soft bg-cyan-300/70" />
          </div>
        </div>
      </div>

      {error ? (
        <p className="flex items-start gap-2 rounded-xl border border-amber-400/25 bg-amber-500/10 px-3 py-2.5 text-xs text-amber-200">
          <CameraOff size={15} className="mt-0.5 shrink-0" />
          {error}
        </p>
      ) : (
        <p className="flex items-center gap-2 text-xs muted">
          <Camera size={14} /> Point the camera at a barcode or QR code.
        </p>
      )}

      <form
        className="flex gap-2"
        onSubmit={(event) => {
          event.preventDefault();
          if (manual.trim()) onDetected(manual.trim());
        }}
      >
        <div className="relative flex-1">
          <Keyboard size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-500" />
          <input
            className="input pl-9"
            placeholder="Enter barcode / SKU"
            value={manual}
            onChange={(event) => setManual(event.target.value)}
            autoFocus
          />
        </div>
        <button type="submit" className="btn btn-ghost" disabled={!manual.trim()}>
          Use
        </button>
      </form>
    </div>
  );
}
```

## `frontend\src\components\AuthShell.jsx`

```jsx
import { Check, Languages, Moon, ScanLine, Sparkles, Sun, TrendingUp } from 'lucide-react';
import { useI18n } from '../context/I18nContext.jsx';
import { useTheme } from '../context/ThemeContext.jsx';
import Logo from './Logo.jsx';

const BARS = [34, 46, 40, 58, 52, 66, 61, 74, 70, 84, 80, 92];

export default function AuthShell({ children }) {
  const { t, lang, toggle: toggleLang } = useI18n();
  const { theme, toggle: toggleTheme } = useTheme();

  const points = [t('auth.point1'), t('auth.point2'), t('auth.point3')];

  return (
    <div className="relative min-h-screen overflow-hidden">
      <div className="app-bg" aria-hidden="true">
        <div
          className="aurora animate-drift"
          style={{ width: 620, height: 620, left: '-12%', top: '-16%', background: 'radial-gradient(circle, rgba(56,189,248,0.26), transparent 65%)' }}
        />
        <div
          className="aurora animate-drift"
          style={{ width: 680, height: 680, right: '-18%', top: '10%', background: 'radial-gradient(circle, rgba(168,85,247,0.22), transparent 65%)', animationDelay: '-7s' }}
        />
      </div>

      <div className="absolute right-4 top-4 z-20 flex items-center gap-2 sm:right-6 sm:top-6">
        <button
          type="button"
          onClick={toggleLang}
          className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 bg-white/5 px-2.5 text-[11px] font-semibold text-slate-300 backdrop-blur transition hover:bg-white/10"
        >
          <Languages size={14} /> {lang === 'en' ? 'EN' : 'বাং'}
        </button>
        <button
          type="button"
          onClick={toggleTheme}
          className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 bg-white/5 text-slate-300 backdrop-blur transition hover:bg-white/10"
          aria-label="Toggle theme"
        >
          {theme === 'dark' ? <Sun size={15} /> : <Moon size={15} />}
        </button>
      </div>

      <div className="relative mx-auto grid min-h-screen w-full max-w-7xl grid-cols-1 lg:grid-cols-[1.05fr_0.95fr]">
        <section className="relative hidden flex-col justify-between p-10 lg:flex xl:p-14">
          <Logo />

          <div className="max-w-lg">
            <span className="inline-flex items-center gap-2 rounded-full border border-indigo-400/25 bg-indigo-500/10 px-3 py-1.5 text-[10px] font-semibold uppercase tracking-[0.18em] text-indigo-200">
              <Sparkles size={12} /> Veltory Intelligence
            </span>

            <h1 className="mt-6 font-display text-[52px] font-bold leading-[1.04] tracking-tight xl:text-[62px]">
              {t('auth.brandLine1')}
              <br />
              <span className="text-gradient">{t('auth.brandLine2')}</span>
            </h1>

            <p className="mt-5 max-w-md text-sm leading-relaxed muted">{t('auth.brandSub')}</p>

            <ul className="mt-8 space-y-3">
              {points.map((point) => (
                <li key={point} className="flex items-start gap-2.5 text-sm text-slate-300">
                  <span className="mt-0.5 grid h-5 w-5 shrink-0 place-items-center rounded-full border border-emerald-400/25 bg-emerald-500/10 text-emerald-300">
                    <Check size={11} strokeWidth={3} />
                  </span>
                  {point}
                </li>
              ))}
            </ul>

            <div className="card mt-10 w-full max-w-[340px] animate-floaty p-4" style={{ transform: 'rotate(-2deg)' }}>
              <div className="flex items-center justify-between">
                <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold text-slate-300">
                  <TrendingUp size={13} className="text-cyan-300" /> Demand forecast
                </span>
                <span className="badge badge-ok">+18.4%</span>
              </div>
              <div className="mt-4 flex h-20 items-end gap-1.5">
                {BARS.map((height, index) => (
                  <div
                    key={index}
                    className="flex-1 rounded-t-[3px] bg-gradient-to-t from-indigo-500/25 to-cyan-300/80"
                    style={{ height: `${height}%`, opacity: 0.45 + index * 0.045 }}
                  />
                ))}
              </div>
              <div className="mt-3 flex items-center justify-between text-[10px] muted">
                <span>Next 14 days</span>
                <span className="inline-flex items-center gap-1 text-cyan-300">
                  <ScanLine size={11} /> AI modelled
                </span>
              </div>
            </div>
          </div>

          <p className="text-[11px] muted">{t('auth.trusted')}</p>
        </section>

        <section className="flex items-center justify-center px-4 py-10 sm:px-8">
          <div className="w-full max-w-md">
            <div className="mb-7 flex items-center justify-between lg:hidden">
              <Logo size={38} />
            </div>

            <div className="card p-6 animate-fade-up sm:p-8">{children}</div>

            <p className="mt-6 text-center text-[11px] muted">
              © {new Date().getFullYear()} Veltory · AI Inventory OS
            </p>
          </div>
        </section>
      </div>
    </div>
  );
}
```

## `frontend\src\components\Layout.jsx`

```jsx
import { useEffect, useRef, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import {
  Activity,
  ArrowRight,
  BarChart3,
  ChevronDown,
  GitBranch,
  History,
  Languages,
  LayoutDashboard,
  LogOut,
  Menu,
  Moon,
  Package,
  ScanLine,
  Settings,
  Sparkles,
  Sun,
  Truck,
  Wifi,
  WifiOff,
  X,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext.jsx';
import { useTheme } from '../context/ThemeContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { flushQueue, getQueue } from '../lib/api.js';
import { initials } from '../lib/format.js';
import Logo from './Logo.jsx';

const WORKSPACE = [
  { to: '/dashboard', key: 'nav.dashboard', icon: LayoutDashboard, end: true },
  { to: '/products', key: 'nav.products', icon: Package },
  { to: '/pos', key: 'nav.pos', icon: ScanLine },
  { to: '/suppliers', key: 'nav.suppliers', icon: Truck },
  { to: '/branches', key: 'nav.branches', icon: GitBranch },
];

const INTELLIGENCE = [
  { to: '/reports', key: 'nav.reports', icon: BarChart3 },
  { to: '/assistant', key: 'nav.assistant', icon: Sparkles },
  { to: '/activity', key: 'nav.activity', icon: History },
];

const TITLES = {
  '/dashboard': 'nav.dashboard',
  '/products': 'nav.products',
  '/pos': 'nav.pos',
  '/suppliers': 'nav.suppliers',
  '/branches': 'nav.branches',
  '/reports': 'nav.reports',
  '/assistant': 'nav.assistant',
  '/activity': 'nav.activity',
  '/settings': 'nav.settings',
};

function NavItem({ item, onNavigate }) {
  const { t } = useI18n();
  const Icon = item.icon;
  return (
    <NavLink
      to={item.to}
      end={item.end}
      onClick={onNavigate}
      className={({ isActive }) => `nav-link ${isActive ? 'nav-link-active' : ''}`}
    >
      <Icon size={17} strokeWidth={1.9} />
      <span className="truncate">{t(item.key)}</span>
    </NavLink>
  );
}

function SidebarContent({ onNavigate }) {
  const { user, logout } = useAuth();
  const { t } = useI18n();

  return (
    <div className="no-scrollbar flex h-full flex-col gap-5 overflow-y-auto px-4 py-5">
      <div className="flex items-center justify-between">
        <Logo />
        <button
          type="button"
          onClick={onNavigate}
          className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 text-slate-300 lg:hidden"
          aria-label="Close menu"
        >
          <X size={16} />
        </button>
      </div>

      <div className="rounded-xl border border-white/10 bg-white/[0.03] px-3 py-2.5">
        <p className="text-[9px] font-semibold uppercase tracking-[0.2em] muted">{t('nav.workspace')}</p>
        <p className="mt-0.5 truncate text-sm font-semibold">{user?.companyName || 'Veltory'}</p>
      </div>

      <nav className="space-y-1" aria-label="Workspace">
        {WORKSPACE.map((item) => (
          <NavItem key={item.to} item={item} onNavigate={onNavigate} />
        ))}
      </nav>

      <div>
        <p className="px-3 text-[9px] font-semibold uppercase tracking-[0.2em] muted">{t('nav.intelligence')}</p>
        <nav className="mt-2 space-y-1" aria-label="Intelligence">
          {INTELLIGENCE.map((item) => (
            <NavItem key={item.to} item={item} onNavigate={onNavigate} />
          ))}
        </nav>
      </div>

      <div className="mt-auto space-y-2">
        <NavItem item={{ to: '/settings', key: 'nav.settings', icon: Settings }} onNavigate={onNavigate} />

        <div className="relative overflow-hidden rounded-2xl border border-indigo-400/25 bg-gradient-to-br from-indigo-500/15 via-violet-500/10 to-cyan-400/10 p-3.5">
          <div className="pointer-events-none absolute -right-8 -top-8 h-24 w-24 rounded-full bg-cyan-400/20 blur-2xl" />
          <Sparkles size={16} className="text-cyan-300" />
          <p className="mt-2 text-xs font-semibold">{t('nav.copilot')}</p>
          <p className="mt-0.5 text-[11px] leading-relaxed muted">{t('nav.copilotSub')}</p>
          <Link
            to="/assistant"
            onClick={onNavigate}
            className="mt-2.5 inline-flex items-center gap-1 text-[11px] font-semibold text-indigo-200 transition hover:text-white"
          >
            {t('nav.openCopilot')} <ArrowRight size={12} />
          </Link>
        </div>

        <div className="flex items-center gap-2.5 rounded-xl border border-white/10 bg-white/[0.03] px-3 py-2.5">
          <span
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full text-[11px] font-bold text-white"
            style={{ background: user?.avatarColor || '#6366f1' }}
          >
            {initials(user?.name || 'V')}
          </span>
          <div className="min-w-0 flex-1">
            <p className="truncate text-xs font-semibold">{user?.name}</p>
            <p className="truncate text-[10px] capitalize muted">{user?.role}</p>
          </div>
          <button
            type="button"
            onClick={logout}
            className="grid h-8 w-8 place-items-center rounded-lg text-slate-400 transition hover:bg-white/10 hover:text-rose-300"
            title={t('nav.logout')}
          >
            <LogOut size={14} />
          </button>
        </div>
      </div>
    </div>
  );
}

export default function Layout() {
  const { user, logout } = useAuth();
  const { theme, toggle: toggleTheme } = useTheme();
  const { lang, toggle: toggleLang, t } = useI18n();
  const location = useLocation();
  const navigate = useNavigate();

  const [mobileOpen, setMobileOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [online, setOnline] = useState(navigator.onLine);
  const [queued, setQueued] = useState(getQueue().length);
  const profileRef = useRef(null);

  useEffect(() => {
    const handleOnline = () => setOnline(true);
    const handleOffline = () => setOnline(false);
    const handleQueue = () => setQueued(getQueue().length);

    window.addEventListener('online', handleOnline);
    window.addEventListener('offline', handleOffline);
    window.addEventListener('veltory:queue', handleQueue);
    window.addEventListener('veltory:synced', handleQueue);

    if (navigator.onLine) flushQueue().catch(() => {});

    return () => {
      window.removeEventListener('online', handleOnline);
      window.removeEventListener('offline', handleOffline);
      window.removeEventListener('veltory:queue', handleQueue);
      window.removeEventListener('veltory:synced', handleQueue);
    };
  }, []);

  useEffect(() => {
    setMobileOpen(false);
    setProfileOpen(false);
  }, [location.pathname]);

  useEffect(() => {
    const handler = (event) => {
      if (profileRef.current && !profileRef.current.contains(event.target)) setProfileOpen(false);
    };
    document.addEventListener('mousedown', handler);
    return () => document.removeEventListener('mousedown', handler);
  }, []);

  const currentTitle = TITLES[location.pathname] ? t(TITLES[location.pathname]) : t('nav.dashboard');

  return (
    <div className="min-h-screen">
      <div className="app-bg" aria-hidden="true">
        <div
          className="aurora animate-drift"
          style={{ width: 540, height: 540, left: '-10%', top: '-14%', background: 'radial-gradient(circle, rgba(56,189,248,0.22), transparent 65%)' }}
        />
        <div
          className="aurora animate-drift"
          style={{ width: 620, height: 620, right: '-12%', top: '8%', background: 'radial-gradient(circle, rgba(168,85,247,0.18), transparent 65%)', animationDelay: '-6s' }}
        />
        <div
          className="aurora animate-drift"
          style={{ width: 520, height: 520, left: '30%', bottom: '-20%', background: 'radial-gradient(circle, rgba(99,102,241,0.16), transparent 65%)', animationDelay: '-11s' }}
        />
      </div>

      <aside
        className="fixed inset-y-0 left-0 z-40 hidden w-[272px] flex-col border-r lg:flex"
        style={{ borderColor: 'var(--border)', background: 'var(--bg-soft)' }}
      >
        <SidebarContent onNavigate={() => {}} />
      </aside>

      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden">
          <div
            className="absolute inset-0 bg-slate-950/70 backdrop-blur-sm"
            onClick={() => setMobileOpen(false)}
            aria-hidden="true"
          />
          <aside
            className="absolute inset-y-0 left-0 w-[284px] border-r shadow-2xl"
            style={{ borderColor: 'var(--border)', background: 'var(--bg-soft)' }}
          >
            <SidebarContent onNavigate={() => setMobileOpen(false)} />
          </aside>
        </div>
      )}

      <div className="lg:pl-[272px]">
        <header
          className="sticky top-0 z-30 border-b"
          style={{
            borderColor: 'var(--border)',
            background: 'color-mix(in srgb, var(--bg) 78%, transparent)',
            backdropFilter: 'blur(20px)',
            WebkitBackdropFilter: 'blur(20px)',
          }}
        >
          <div className="mx-auto flex h-[64px] w-full max-w-[1400px] items-center gap-3 px-4 sm:px-6 lg:px-8">
            <button
              type="button"
              onClick={() => setMobileOpen(true)}
              className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 text-slate-300 lg:hidden"
              aria-label="Open menu"
            >
              <Menu size={17} />
            </button>

            <div className="hidden min-w-0 items-center gap-2 text-xs sm:flex">
              <span className="muted">{t('app.name')}</span>
              <span className="text-slate-600">/</span>
              <span className="truncate font-semibold">{currentTitle}</span>
            </div>

            <div className="ml-auto flex items-center gap-1.5 sm:gap-2">
              <span
                className={`hidden items-center gap-1.5 rounded-full border px-2.5 py-1 text-[10px] font-semibold sm:inline-flex ${
                  online ? 'border-emerald-400/25 bg-emerald-500/10 text-emerald-300' : 'border-amber-400/25 bg-amber-500/10 text-amber-300'
                }`}
              >
                {online ? <Wifi size={11} /> : <WifiOff size={11} />}
                {online ? t('pos.online') : t('pos.offline')}
              </span>

              {queued > 0 && (
                <button
                  type="button"
                  onClick={() => navigate('/pos')}
                  className="inline-flex items-center gap-1 rounded-full border border-amber-400/30 bg-amber-500/10 px-2.5 py-1 text-[10px] font-semibold text-amber-300"
                  title="Offline sales waiting to sync"
                >
                  {queued} {t('pos.queue')}
                </button>
              )}

              <button
                type="button"
                onClick={toggleLang}
                className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 px-2.5 text-[11px] font-semibold text-slate-300 transition hover:bg-white/5"
                title="Switch language"
              >
                <Languages size={14} />
                {lang === 'en' ? 'EN' : 'বাং'}
              </button>

              <button
                type="button"
                onClick={toggleTheme}
                className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 text-slate-300 transition hover:bg-white/5"
                title="Toggle theme"
              >
                {theme === 'dark' ? <Sun size={15} /> : <Moon size={15} />}
              </button>

              <Link
                to="/activity"
                className="hidden h-9 w-9 place-items-center rounded-lg border border-white/10 text-slate-300 transition hover:bg-white/5 sm:grid"
                title={t('nav.activity')}
              >
                <Activity size={15} />
              </Link>

              <div className="relative" ref={profileRef}>
                <button
                  type="button"
                  onClick={() => setProfileOpen((open) => !open)}
                  className="flex items-center gap-2 rounded-lg border border-white/10 py-1 pl-1 pr-2 transition hover:bg-white/5"
                >
                  <span
                    className="grid h-7 w-7 place-items-center rounded-md text-[10px] font-bold text-white"
                    style={{ background: user?.avatarColor || '#6366f1' }}
                  >
                    {initials(user?.name || 'V')}
                  </span>
                  <span className="hidden max-w-[110px] truncate text-xs font-semibold md:block">{user?.name}</span>
                  <ChevronDown size={13} className="text-slate-400" />
                </button>

                {profileOpen && (
                  <div className="card absolute right-0 top-full z-50 mt-2 w-60 overflow-hidden p-2 animate-fade-up">
                    <div className="border-b border-white/10 px-2.5 pb-2.5 pt-1">
                      <p className="truncate text-sm font-semibold">{user?.name}</p>
                      <p className="truncate text-[11px] muted">{user?.email}</p>
                      <p className="mt-1.5 inline-flex rounded-full border border-indigo-400/25 bg-indigo-500/10 px-2 py-0.5 text-[10px] font-semibold capitalize text-indigo-300">
                        {user?.role} · {user?.companyName}
                      </p>
                    </div>
                    <Link to="/settings" className="mt-1 flex items-center gap-2 rounded-lg px-2.5 py-2 text-xs text-slate-300 transition hover:bg-white/5">
                      <Settings size={14} /> {t('nav.settings')}
                    </Link>
                    <button
                      type="button"
                      onClick={logout}
                      className="flex w-full items-center gap-2 rounded-lg px-2.5 py-2 text-xs text-rose-300 transition hover:bg-rose-500/10"
                    >
                      <LogOut size={14} /> {t('nav.logout')}
                    </button>
                  </div>
                )}
              </div>
            </div>
          </div>
        </header>

        <main className="mx-auto w-full max-w-[1400px] px-4 py-6 sm:px-6 lg:px-8 lg:py-8">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
```

## `frontend\src\pages\Login.jsx`

```jsx
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, Eye, EyeOff, Loader2, Lock, Mail } from 'lucide-react';
import AuthShell from '../components/AuthShell.jsx';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';

export default function Login() {
  const { login, facebookLogin } = useAuth();
  const { t } = useI18n();
  const navigate = useNavigate();

  const [form, setForm] = useState({ email: '', password: '' });
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const update = (field) => (event) => setForm((current) => ({ ...current, [field]: event.target.value }));

  const submit = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await login(form.email.trim(), form.password);
      navigate('/dashboard');
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const fillDemo = () => {
    setForm({ email: 'admin@veltory.app', password: 'Admin@123' });
    setError('');
  };

  const handleFacebook = async () => {
    const appId = import.meta.env.VITE_FACEBOOK_APP_ID;
    if (!appId) {
      setError(t('auth.fbUnavailable'));
      return;
    }
    try {
      setError('');
      if (!window.FB) {
        await new Promise((resolve, reject) => {
          const script = document.createElement('script');
          script.src = 'https://connect.facebook.net/en_US/sdk.js';
          script.async = true;
          script.onload = resolve;
          script.onerror = reject;
          document.body.appendChild(script);
        });
        window.FB.init({ appId, cookie: true, xfbml: false, version: 'v19.0' });
      }
      window.FB.login((response) => {
        if (response.authResponse?.accessToken) {
          facebookLogin({ accessToken: response.authResponse.accessToken })
            .then(() => navigate('/dashboard'))
            .catch((err) => setError(err.message));
        }
      }, { scope: 'email,public_profile' });
    } catch {
      setError(t('auth.fbUnavailable'));
    }
  };

  return (
    <AuthShell>
      <div>
        <p className="text-[10px] font-semibold uppercase tracking-[0.22em] text-indigo-300/80">
          {t('auth.welcomeBack')}
        </p>
        <h2 className="mt-2 font-display text-2xl font-bold tracking-tight">{t('auth.signIn')}</h2>
        <p className="mt-1.5 text-sm muted">{t('auth.signInSub')}</p>
      </div>

      {error && (
        <div className="mt-5 rounded-xl border border-rose-400/25 bg-rose-500/10 px-3.5 py-2.5 text-xs leading-relaxed text-rose-200">
          {error}
        </div>
      )}

      <form className="mt-6 space-y-4" onSubmit={submit}>
        <div>
          <label className="label" htmlFor="email">{t('auth.email')}</label>
          <div className="relative">
            <Mail size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="email"
              type="email"
              required
              autoComplete="email"
              className="input pl-10"
              placeholder="you@company.com"
              value={form.email}
              onChange={update('email')}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="password">{t('auth.password')}</label>
          <div className="relative">
            <Lock size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="password"
              type={showPassword ? 'text' : 'password'}
              required
              autoComplete="current-password"
              className="input px-10"
              placeholder="••••••••"
              value={form.password}
              onChange={update('password')}
            />
            <button
              type="button"
              onClick={() => setShowPassword((value) => !value)}
              className="absolute right-2.5 top-1/2 grid h-7 w-7 -translate-y-1/2 place-items-center rounded-md text-slate-500 transition hover:bg-white/10 hover:text-slate-300"
              aria-label={showPassword ? 'Hide password' : 'Show password'}
            >
              {showPassword ? <EyeOff size={15} /> : <Eye size={15} />}
            </button>
          </div>
        </div>

        <button type="submit" className="btn btn-primary w-full" disabled={busy}>
          {busy ? <Loader2 size={16} className="animate-spin" /> : null}
          {busy ? t('auth.signingIn') : t('auth.signIn')}
          {!busy && <ArrowRight size={16} />}
        </button>
      </form>

      <button
        type="button"
        onClick={fillDemo}
        className="mt-3 w-full rounded-xl border border-dashed border-white/15 bg-white/[0.02] px-4 py-2.5 text-left transition hover:border-indigo-400/40 hover:bg-indigo-500/5"
      >
        <span className="block text-[11px] font-semibold text-indigo-200">{t('auth.demoTitle')}</span>
        <span className="mt-0.5 block text-[10px] muted">{t('auth.demoHint')}</span>
      </button>

      <div className="my-5 flex items-center gap-3">
        <span className="h-px flex-1 bg-white/10" />
        <span className="text-[10px] font-medium uppercase tracking-[0.2em] muted">{t('auth.or')}</span>
        <span className="h-px flex-1 bg-white/10" />
      </div>

      <button type="button" onClick={handleFacebook} className="btn btn-ghost w-full">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="#1877F2" aria-hidden="true">
          <path d="M24 12.07C24 5.4 18.63 0 12 0S0 5.4 0 12.07C0 18.1 4.39 23.1 10.13 24v-8.44H7.08v-3.49h3.05V9.41c0-3.02 1.79-4.69 4.53-4.69 1.31 0 2.68.24 2.68.24v2.95h-1.51c-1.49 0-1.95.93-1.95 1.88v2.28h3.32l-.53 3.49h-2.79V24C19.61 23.1 24 18.1 24 12.07Z" />
        </svg>
        {t('auth.facebook')}
      </button>

      <p className="mt-6 text-center text-xs muted">
        {t('auth.noAccount')}{' '}
        <Link to="/register" className="font-semibold text-indigo-300 underline-offset-4 hover:underline">
          {t('auth.signUp')}
        </Link>
      </p>
    </AuthShell>
  );
}
```

## `frontend\src\pages\Register.jsx`

```jsx
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, Building2, Eye, EyeOff, Loader2, Lock, Mail, User } from 'lucide-react';
import AuthShell from '../components/AuthShell.jsx';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';

export default function Register() {
  const { register } = useAuth();
  const { t } = useI18n();
  const navigate = useNavigate();

  const [form, setForm] = useState({ companyName: '', name: '', email: '', password: '' });
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const update = (field) => (event) => setForm((current) => ({ ...current, [field]: event.target.value }));

  const submit = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await register({
        companyName: form.companyName.trim(),
        name: form.name.trim(),
        email: form.email.trim(),
        password: form.password,
      });
      navigate('/dashboard');
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  return (
    <AuthShell>
      <div>
        <p className="text-[10px] font-semibold uppercase tracking-[0.22em] text-indigo-300/80">
          {t('auth.accountCreated')}
        </p>
        <h2 className="mt-2 font-display text-2xl font-bold tracking-tight">{t('auth.createAccount')}</h2>
        <p className="mt-1.5 text-sm muted">{t('auth.createSub')}</p>
      </div>

      {error && (
        <div className="mt-5 rounded-xl border border-rose-400/25 bg-rose-500/10 px-3.5 py-2.5 text-xs leading-relaxed text-rose-200">
          {error}
        </div>
      )}

      <form className="mt-6 space-y-4" onSubmit={submit}>
        <div>
          <label className="label" htmlFor="companyName">{t('auth.companyName')}</label>
          <div className="relative">
            <Building2 size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="companyName"
              required
              minLength={2}
              className="input pl-10"
              placeholder="Rahman General Store"
              value={form.companyName}
              onChange={update('companyName')}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="name">{t('auth.fullName')}</label>
          <div className="relative">
            <User size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="name"
              required
              minLength={2}
              className="input pl-10"
              placeholder="Arif Rahman"
              value={form.name}
              onChange={update('name')}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="email">{t('auth.email')}</label>
          <div className="relative">
            <Mail size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="email"
              type="email"
              required
              autoComplete="email"
              className="input pl-10"
              placeholder="you@company.com"
              value={form.email}
              onChange={update('email')}
            />
          </div>
        </div>

        <div>
          <label className="label" htmlFor="password">{t('auth.password')}</label>
          <div className="relative">
            <Lock size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              id="password"
              type={showPassword ? 'text' : 'password'}
              required
              minLength={8}
              autoComplete="new-password"
              className="input px-10"
              placeholder={t('auth.passwordHint')}
              value={form.password}
              onChange={update('password')}
            />
            <button
              type="button"
              onClick={() => setShowPassword((value) => !value)}
              className="absolute right-2.5 top-1/2 grid h-7 w-7 -translate-y-1/2 place-items-center rounded-md text-slate-500 transition hover:bg-white/10 hover:text-slate-300"
              aria-label={showPassword ? 'Hide password' : 'Show password'}
            >
              {showPassword ? <EyeOff size={15} /> : <Eye size={15} />}
            </button>
          </div>
          <p className="mt-1.5 text-[10px] muted">{t('auth.passwordHint')}</p>
        </div>

        <button type="submit" className="btn btn-primary w-full" disabled={busy}>
          {busy ? <Loader2 size={16} className="animate-spin" /> : null}
          {busy ? t('common.saving') : t('auth.signUp')}
          {!busy && <ArrowRight size={16} />}
        </button>
      </form>

      <p className="mt-6 text-center text-xs muted">
        {t('auth.haveAccount')}{' '}
        <Link to="/login" className="font-semibold text-indigo-300 underline-offset-4 hover:underline">
          {t('auth.signIn')}
        </Link>
      </p>
    </AuthShell>
  );
}
```

## `frontend\src\pages\Dashboard.jsx`

```jsx
import { Link } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowRight,
  ArrowUpRight,
  Boxes,
  Clock3,
  ReceiptText,
  Sparkles,
  TrendingUp,
  Wallet,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import StatCard from '../components/StatCard.jsx';
import GlassCard from '../components/GlassCard.jsx';
import { CategoryDonut, PALETTE, RevenueChart, TopProductsChart } from '../components/Charts.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { compactMoney, daysLeft, dateTime, money, number } from '../lib/format.js';

export default function Dashboard() {
  const { user } = useAuth();
  const { t } = useI18n();
  const currency = user?.currency || 'BDT';
  const { data, loading, error, reload } = useApi('/reports/dashboard');
  const { data: insightData } = useApi('/ai/insights');

  const kpis = data?.kpis || {};
  const actions = insightData?.actions || [];

  if (loading) return <Loader label={t('common.loading')} />;

  return (
    <div className="space-y-6">
      <PageHeader
        eyebrow={new Date().toLocaleDateString('en-GB', { weekday: 'long', day: 'numeric', month: 'long' })}
        title={`${t('dash.hello')}, ${user?.name?.split(' ')[0] || ''}`}
        subtitle={t('dash.subtitle')}
        actions={
          <>
            <Link to="/reports" className="btn btn-ghost btn-sm">
              {t('dash.viewReports')} <ArrowUpRight size={14} />
            </Link>
            <Link to="/pos" className="btn btn-primary btn-sm">
              {t('pos.newSale')} <ArrowRight size={14} />
            </Link>
          </>
        }
      />

      <ErrorNote message={error} onRetry={reload} />

      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          icon={Boxes}
          label={t('dash.stockValue')}
          value={compactMoney(kpis.stock_value, currency)}
          hint={`${number(kpis.product_count)} ${t('products.count')}`}
          tone="indigo"
          delay={0}
        />
        <StatCard
          icon={TrendingUp}
          label={t('dash.revenue30')}
          value={compactMoney(kpis.revenue_30d, currency)}
          hint={`${number(kpis.orders_30d)} ${t('dash.orders')} · ${t('common.today')} ${compactMoney(kpis.sales_today, currency)}`}
          tone="cyan"
          delay={60}
        />
        <StatCard
          icon={Wallet}
          label={t('dash.profit30')}
          value={compactMoney(kpis.profit_30d, currency)}
          hint={`${number(kpis.orders_30d)} ${t('dash.orders')}`}
          tone="emerald"
          delay={120}
        />
        <StatCard
          icon={AlertTriangle}
          label={t('dash.lowStock')}
          value={number(kpis.low_stock_count)}
          hint={`${number(kpis.expiring_count)} ${t('dash.expires')}`}
          tone="amber"
          delay={180}
        />
      </div>

      <div className="grid gap-4 xl:grid-cols-[1.55fr_1fr]">
        <GlassCard className="p-5">
          <div className="flex flex-wrap items-start justify-between gap-2">
            <div>
              <h2 className="section-title">{t('dash.salesTrend')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('dash.last30')}</p>
            </div>
            <span className="badge badge-info">{compactMoney(kpis.revenue_30d, currency)}</span>
          </div>
          <div className="mt-4">
            <RevenueChart data={data?.series || []} formatter={(value) => money(value, currency)} />
          </div>
        </GlassCard>

        <GlassCard className="p-5">
          <h2 className="section-title">{t('dash.categoryMix')}</h2>
          <p className="mt-0.5 text-[11px] muted">{t('dash.stockValue')}</p>
          <div className="mt-2">
            <CategoryDonut data={data?.categories || []} formatter={(value) => money(value, currency)} />
          </div>
          <div className="mt-2 space-y-2">
            {(data?.categories || []).slice(0, 4).map((category, index) => (
              <div key={category.category} className="flex items-center gap-2 text-xs">
                <span className="h-2 w-2 rounded-full" style={{ background: PALETTE[index % PALETTE.length] }} />
                <span className="flex-1 truncate text-slate-300">{category.category}</span>
                <span className="font-semibold">{compactMoney(category.value, currency)}</span>
              </div>
            ))}
          </div>
        </GlassCard>
      </div>

      <div className="grid gap-4 xl:grid-cols-[1.55fr_1fr]">
        <GlassCard className="p-5">
          <div className="flex items-start justify-between">
            <div>
              <h2 className="section-title">{t('dash.topProducts')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('dash.byRevenue')} · {t('dash.last30')}</p>
            </div>
            <Link to="/reports" className="text-[11px] font-semibold text-indigo-300 hover:text-indigo-200">
              {t('common.viewAll')}
            </Link>
          </div>
          {data?.topProducts?.length ? (
            <div className="mt-3">
              <TopProductsChart data={data.topProducts} formatter={(value) => money(value, currency)} />
            </div>
          ) : (
            <EmptyState title={t('dash.noSales')} subtitle={t('pos.emptySub')} />
          )}
        </GlassCard>

        <GlassCard className="relative overflow-hidden p-5">
          <div className="pointer-events-none absolute -right-10 -top-10 h-36 w-36 rounded-full bg-indigo-500/20 blur-3xl" />
          <div className="flex items-center gap-2">
            <span className="grid h-8 w-8 place-items-center rounded-lg border border-indigo-400/25 bg-indigo-500/15 text-indigo-300">
              <Sparkles size={15} />
            </span>
            <div>
              <h2 className="section-title">{t('dash.aiTitle')}</h2>
              <p className="text-[10px] muted">{t('dash.aiSub')}</p>
            </div>
          </div>

          <ul className="mt-4 space-y-3">
            {(actions.length ? actions : [t('chat.welcomeSub')]).slice(0, 4).map((action, index) => (
              <li key={index} className="flex gap-2.5 text-xs leading-relaxed text-slate-300">
                <span className="mt-1 h-1.5 w-1.5 shrink-0 rounded-full bg-gradient-to-r from-cyan-300 to-indigo-400" />
                {action}
              </li>
            ))}
          </ul>

          <Link
            to="/assistant"
            className="mt-5 inline-flex items-center gap-1.5 text-[11px] font-semibold text-indigo-300 hover:text-indigo-200"
          >
            {t('dash.askAi')} <ArrowRight size={12} />
          </Link>
        </GlassCard>
      </div>

      <div className="grid gap-4 xl:grid-cols-2">
        <GlassCard className="overflow-hidden">
          <div className="flex items-center justify-between px-5 pt-5">
            <div>
              <h2 className="section-title">{t('dash.lowStockTitle')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('dash.restock')}</p>
            </div>
            <Link to="/products?low=1" className="text-[11px] font-semibold text-indigo-300 hover:text-indigo-200">
              {t('common.viewAll')}
            </Link>
          </div>
          {data?.lowStock?.length ? (
            <div className="mt-3 divide-y divide-white/5">
              {data.lowStock.map((product) => (
                <div key={product.id} className="flex items-center gap-3 px-5 py-3">
                  <span className="grid h-9 w-9 shrink-0 place-items-center rounded-lg border border-white/10 bg-white/[0.04] text-slate-300">
                    <Boxes size={15} />
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-xs font-semibold">{product.name}</p>
                    <p className="text-[10px] muted">{product.sku} · {t('products.reorder')} {product.reorder_level}</p>
                  </div>
                  <span className={`badge ${product.stock_qty <= 0 ? 'badge-danger' : 'badge-warn'}`}>
                    {product.stock_qty} {product.unit}
                  </span>
                </div>
              ))}
            </div>
          ) : (
            <EmptyState title={t('common.noData')} subtitle={t('dash.aiSub')} />
          )}
        </GlassCard>

        <GlassCard className="overflow-hidden">
          <div className="flex items-center justify-between px-5 pt-5">
            <div>
              <h2 className="section-title">{t('dash.expiringTitle')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('rep.days')} · 30</p>
            </div>
            <Link to="/reports" className="text-[11px] font-semibold text-indigo-300 hover:text-indigo-200">
              {t('common.viewAll')}
            </Link>
          </div>
          {data?.expiring?.length ? (
            <div className="mt-3 divide-y divide-white/5">
              {data.expiring.map((batch) => {
                const days = daysLeft(batch.expiry_date);
                return (
                  <div key={batch.id} className="flex items-center gap-3 px-5 py-3">
                    <span className="grid h-9 w-9 shrink-0 place-items-center rounded-lg border border-amber-400/20 bg-amber-500/10 text-amber-300">
                      <Clock3 size={15} />
                    </span>
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-xs font-semibold">{batch.name}</p>
                      <p className="text-[10px] muted">
                        {batch.quantity} units · {t('dash.expires')} {String(batch.expiry_date).slice(0, 10)}
                      </p>
                    </div>
                    <span className={`badge ${days <= 3 ? 'badge-danger' : 'badge-warn'}`}>{days}d</span>
                  </div>
                );
              })}
            </div>
          ) : (
            <EmptyState icon={Clock3} title={t('common.noData')} />
          )}
        </GlassCard>
      </div>

      <GlassCard className="overflow-hidden">
        <div className="flex items-center justify-between px-5 pt-5">
          <div className="flex items-center gap-2">
            <ReceiptText size={15} className="text-indigo-300" />
            <h2 className="section-title">{t('dash.recentSales')}</h2>
          </div>
          <Link to="/pos" className="text-[11px] font-semibold text-indigo-300 hover:text-indigo-200">
            {t('common.viewAll')}
          </Link>
        </div>

        {data?.recentSales?.length ? (
          <div className="table-wrap mt-3">
            <table className="data">
              <thead>
                <tr>
                  <th>Invoice</th>
                  <th>{t('common.date')}</th>
                  <th>{t('pos.customer')}</th>
                  <th>{t('pos.items')}</th>
                  <th className="text-right">{t('common.total')}</th>
                </tr>
              </thead>
              <tbody>
                {data.recentSales.map((sale) => (
                  <tr key={sale.id}>
                    <td className="font-mono text-[11px] text-slate-300">{sale.invoice_no}</td>
                    <td className="whitespace-nowrap text-xs muted">{dateTime(sale.created_at)}</td>
                    <td className="text-xs">{sale.customer_name}</td>
                    <td className="text-xs muted">{sale.item_count}</td>
                    <td className="text-right text-xs font-semibold">{money(sale.total, currency)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <EmptyState title={t('dash.noSales')} subtitle={t('pos.emptySub')} />
        )}
      </GlassCard>
    </div>
  );
}
```

## `frontend\src\pages\Products.jsx`

```jsx
import { useCallback, useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';
import {
  Barcode,
  Download,
  Package,
  Pencil,
  Plus,
  ScanLine,
  Search,
  SlidersHorizontal,
  Trash2,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Modal from '../components/Modal.jsx';
import Badge, { StockBadge } from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import BarcodeScanner from '../components/BarcodeScanner.jsx';
import { api, download } from '../lib/api.js';
import { useApi, useDebounced } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { daysLeft, money, number } from '../lib/format.js';

const EMPTY_FORM = {
  name: '',
  sku: '',
  category: 'General',
  unit: 'pcs',
  barcode: '',
  costPrice: '',
  price: '',
  stockQty: '',
  reorderLevel: '5',
  expiryTracked: true,
  expiryDate: '',
  supplierId: '',
};

const EMPTY_ADJUST = { type: 'in', qty: '', expiryDate: '', batchNo: '', note: '' };

export default function Products() {
  const { user } = useAuth();
  const { t } = useI18n();
  const location = useLocation();
  const currency = user?.currency || 'BDT';

  const [search, setSearch] = useState('');
  const debouncedSearch = useDebounced(search, 300);
  const [category, setCategory] = useState('');
  const [lowOnly, setLowOnly] = useState(new URLSearchParams(location.search).get('low') === '1');

  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const [categories, setCategories] = useState([]);
  const [suppliers, setSuppliers] = useState([]);

  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);
  const [formError, setFormError] = useState('');

  const [adjusting, setAdjusting] = useState(null);
  const [adjustForm, setAdjustForm] = useState(EMPTY_ADJUST);
  const [adjustError, setAdjustError] = useState('');

  const [scanOpen, setScanOpen] = useState(false);

  const { data: metaData } = useApi('/products/meta');
  const { data: supplierData } = useApi('/suppliers');

  useEffect(() => {
    if (metaData?.categories) setCategories(metaData.categories);
  }, [metaData]);

  useEffect(() => {
    if (supplierData?.suppliers) setSuppliers(supplierData.suppliers);
  }, [supplierData]);

  useEffect(() => {
    if (!notice) return undefined;
    const timer = setTimeout(() => setNotice(''), 3500);
    return () => clearTimeout(timer);
  }, [notice]);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const params = new URLSearchParams();
      if (debouncedSearch) params.set('search', debouncedSearch);
      if (category) params.set('category', category);
      if (lowOnly) params.set('low', '1');
      const data = await api.get(`/products?${params.toString()}`);
      setProducts(data.products);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  }, [debouncedSearch, category, lowOnly]);

  useEffect(() => {
    load();
  }, [load]);

  const openNew = () => {
    setEditing(null);
    setForm(EMPTY_FORM);
    setFormError('');
    setFormOpen(true);
  };

  const openEdit = (product) => {
    setEditing(product);
    setForm({
      name: product.name,
      sku: product.sku,
      category: product.category,
      unit: product.unit,
      barcode: product.barcode || '',
      costPrice: String(product.cost_price),
      price: String(product.price),
      stockQty: '',
      reorderLevel: String(product.reorder_level),
      expiryTracked: product.expiry_tracked,
      expiryDate: '',
      supplierId: product.supplier_id || '',
    });
    setFormError('');
    setFormOpen(true);
  };

  const saveProduct = async (event) => {
    event.preventDefault();
    setSaving(true);
    setFormError('');
    try {
      const payload = {
        name: form.name.trim(),
        sku: form.sku.trim() || undefined,
        category: form.category.trim() || 'General',
        unit: form.unit.trim() || 'pcs',
        barcode: form.barcode.trim() || null,
        costPrice: Number(form.costPrice) || 0,
        price: Number(form.price) || 0,
        reorderLevel: Number(form.reorderLevel) || 0,
        expiryTracked: form.expiryTracked,
        supplierId: form.supplierId || null,
      };

      if (editing) {
        await api.patch(`/products/${editing.id}`, payload);
      } else {
        await api.post('/products', {
          ...payload,
          stockQty: Number(form.stockQty) || 0,
          expiryDate: form.expiryDate || null,
        });
      }

      setFormOpen(false);
      setNotice(t('common.saved'));
      load();
    } catch (err) {
      setFormError(err.message);
    } finally {
      setSaving(false);
    }
  };

  const archive = async (product) => {
    if (!window.confirm(t('products.deleteConfirm'))) return;
    try {
      await api.del(`/products/${product.id}`);
      setNotice(t('common.saved'));
      load();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const openAdjust = (product, preset = {}) => {
    setAdjusting(product);
    setAdjustForm({ ...EMPTY_ADJUST, ...preset });
    setAdjustError('');
  };

  const saveAdjust = async (event) => {
    event.preventDefault();
    setSaving(true);
    setAdjustError('');
    try {
      await api.post(`/products/${adjusting.id}/adjust`, {
        type: adjustForm.type,
        qty: Number(adjustForm.qty) || 0,
        expiryDate: adjustForm.expiryDate || null,
        batchNo: adjustForm.batchNo || null,
        note: adjustForm.note || null,
      });
      setAdjusting(null);
      setNotice(t('common.saved'));
      load();
    } catch (err) {
      setAdjustError(err.message);
    } finally {
      setSaving(false);
    }
  };

  const handleScan = async (code) => {
    setScanOpen(false);
    try {
      const data = await api.get(`/products/barcode/${encodeURIComponent(code)}`);
      setNotice(`${t('products.found')}: ${data.product.name}`);
      openAdjust(data.product);
    } catch (err) {
      setNotice(err.message);
    }
  };

  const exportCsv = async () => {
    try {
      await download('/reports/export?type=products', 'veltory-products.csv');
    } catch (err) {
      setNotice(err.message);
    }
  };

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('products.title')}
        subtitle={t('products.subtitle')}
        actions={
          <>
            <button type="button" onClick={() => setScanOpen(true)} className="btn btn-ghost btn-sm">
              <ScanLine size={14} /> {t('products.scan')}
            </button>
            <button type="button" onClick={exportCsv} className="btn btn-ghost btn-sm">
              <Download size={14} /> {t('common.export')}
            </button>
            <button type="button" onClick={openNew} className="btn btn-primary btn-sm">
              <Plus size={15} /> {t('products.add')}
            </button>
          </>
        }
      />

      <ErrorNote message={error} onRetry={load} />

      <GlassCard className="p-4">
        <div className="flex flex-col gap-3 lg:flex-row lg:items-center">
          <div className="relative flex-1">
            <Search size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              className="input pl-10"
              placeholder={t('products.search')}
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <select className="input w-auto min-w-[150px]" value={category} onChange={(event) => setCategory(event.target.value)}>
              <option value="">{t('products.allCategories')}</option>
              {categories.map((item) => (
                <option key={item.category} value={item.category}>
                  {item.category} ({item.products})
                </option>
              ))}
            </select>

            <button
              type="button"
              onClick={() => setLowOnly((value) => !value)}
              className={`chip ${lowOnly ? 'chip-active' : ''}`}
            >
              <SlidersHorizontal size={13} /> {t('products.lowOnly')}
            </button>

            <span className="ml-auto text-[11px] muted">
              {number(products.length)} {t('products.count')}
            </span>
          </div>
        </div>
      </GlassCard>

      <GlassCard className="overflow-hidden">
        {loading ? (
          <Loader label={t('common.loading')} />
        ) : products.length === 0 ? (
          <EmptyState
            title={t('products.empty')}
            subtitle={t('products.emptySub')}
            action={<button type="button" onClick={openNew} className="btn btn-primary btn-sm"><Plus size={14} /> {t('products.add')}</button>}
          />
        ) : (
          <div className="table-wrap">
            <table className="data">
              <thead>
                <tr>
                  <th>{t('products.title')}</th>
                  <th>{t('common.category')}</th>
                  <th>{t('common.stock')}</th>
                  <th className="text-right">{t('products.selling')}</th>
                  <th className="text-right">{t('products.margin')}</th>
                  <th>{t('products.nearestExpiry')}</th>
                  <th className="text-right">{t('common.actions')}</th>
                </tr>
              </thead>
              <tbody>
                {products.map((product) => {
                  const expiryDays = daysLeft(product.nearest_expiry);
                  return (
                    <tr key={product.id}>
                      <td>
                        <div className="flex items-center gap-3">
                          <span className="grid h-9 w-9 shrink-0 place-items-center rounded-lg border border-white/10 bg-gradient-to-br from-indigo-500/15 to-cyan-400/10 text-indigo-300">
                            <Package size={15} />
                          </span>
                          <div className="min-w-0">
                            <p className="max-w-[240px] truncate text-xs font-semibold">{product.name}</p>
                            <p className="mt-0.5 font-mono text-[10px] muted">{product.sku}{product.barcode ? ` · ${product.barcode}` : ''}</p>
                          </div>
                        </div>
                      </td>
                      <td className="text-xs muted">{product.category}</td>
                      <td>
                        <div className="flex flex-col items-start gap-1">
                          <StockBadge stock={product.stock_qty} reorder={product.reorder_level} />
                          <span className="text-[10px] muted">{product.unit} · {t('products.reorder')} {product.reorder_level}</span>
                        </div>
                      </td>
                      <td className="text-right text-xs font-semibold">{money(product.price, currency)}</td>
                      <td className="text-right">
                        <Badge tone={Number(product.margin_pct) >= 25 ? 'ok' : Number(product.margin_pct) >= 10 ? 'warn' : 'danger'}>
                          {product.margin_pct == null ? '—' : `${product.margin_pct}%`}
                        </Badge>
                      </td>
                      <td className="whitespace-nowrap text-xs">
                        {product.nearest_expiry ? (
                          <span className={expiryDays <= 7 ? 'text-rose-300' : 'muted'}>
                            {String(product.nearest_expiry).slice(0, 10)}
                            <span className="ml-1 text-[10px]">({expiryDays}d)</span>
                          </span>
                        ) : (
                          <span className="muted">—</span>
                        )}
                      </td>
                      <td>
                        <div className="flex items-center justify-end gap-1">
                          <button type="button" onClick={() => openAdjust(product)} className="grid h-8 w-8 place-items-center rounded-lg border border-white/10 text-slate-300 transition hover:bg-white/10" title={t('products.adjust')}>
                            <SlidersHorizontal size={14} />
                          </button>
                          <button type="button" onClick={() => openEdit(product)} className="grid h-8 w-8 place-items-center rounded-lg border border-white/10 text-slate-300 transition hover:bg-white/10" title={t('common.edit')}>
                            <Pencil size={14} />
                          </button>
                          <button type="button" onClick={() => archive(product)} className="grid h-8 w-8 place-items-center rounded-lg border border-rose-400/20 text-rose-300 transition hover:bg-rose-500/10" title={t('common.delete')}>
                            <Trash2 size={14} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </GlassCard>

      {/* Create / edit product */}
      <Modal
        open={formOpen}
        onClose={() => setFormOpen(false)}
        title={editing ? t('products.edit') : t('products.new')}
        subtitle={t('products.subtitle')}
        wide
      >
        <form onSubmit={saveProduct} className="space-y-4">
          {formError && (
            <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{formError}</p>
          )}

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="sm:col-span-2">
              <label className="label">{t('common.name')}</label>
              <input required minLength={2} className="input" value={form.name} onChange={(event) => setForm({ ...form, name: event.target.value })} placeholder="Cold Brew Coffee 250ml" />
            </div>

            <div>
              <label className="label">{t('common.sku')}</label>
              <input className="input font-mono" value={form.sku} onChange={(event) => setForm({ ...form, sku: event.target.value })} placeholder="BEV-001" />
              <p className="mt-1 text-[10px] muted">{t('products.skuHint')}</p>
            </div>

            <div>
              <label className="label">{t('common.category')}</label>
              <input className="input" list="category-list" value={form.category} onChange={(event) => setForm({ ...form, category: event.target.value })} />
              <datalist id="category-list">
                {categories.map((item) => <option key={item.category} value={item.category} />)}
              </datalist>
            </div>

            <div>
              <label className="label">{t('common.unit')}</label>
              <input className="input" value={form.unit} onChange={(event) => setForm({ ...form, unit: event.target.value })} placeholder={t('products.unitPlaceholder')} />
            </div>

            <div>
              <label className="label">{t('products.barcode')}</label>
              <div className="relative">
                <Barcode size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
                <input className="input pl-10 font-mono" value={form.barcode} onChange={(event) => setForm({ ...form, barcode: event.target.value })} placeholder="8901234500011" />
              </div>
            </div>

            <div>
              <label className="label">{t('products.cost')} ({currency})</label>
              <input type="number" min="0" step="0.01" className="input" value={form.costPrice} onChange={(event) => setForm({ ...form, costPrice: event.target.value })} placeholder="0.00" />
            </div>

            <div>
              <label className="label">{t('products.selling')} ({currency})</label>
              <input type="number" min="0" step="0.01" className="input" value={form.price} onChange={(event) => setForm({ ...form, price: event.target.value })} placeholder="0.00" />
            </div>

            {!editing && (
              <div>
                <label className="label">{t('products.openingQty')}</label>
                <input type="number" min="0" step="1" className="input" value={form.stockQty} onChange={(event) => setForm({ ...form, stockQty: event.target.value })} placeholder="0" />
              </div>
            )}

            <div>
              <label className="label">{t('products.reorder')}</label>
              <input type="number" min="0" step="1" className="input" value={form.reorderLevel} onChange={(event) => setForm({ ...form, reorderLevel: event.target.value })} />
            </div>

            <div>
              <label className="label">{t('products.supplier')}</label>
              <select className="input" value={form.supplierId} onChange={(event) => setForm({ ...form, supplierId: event.target.value })}>
                <option value="">{t('common.none')}</option>
                {suppliers.map((supplier) => (
                  <option key={supplier.id} value={supplier.id}>{supplier.name}</option>
                ))}
              </select>
            </div>

            {!editing && (
              <div>
                <label className="label">{t('products.expiryDate')} <span className="normal-case">({t('common.optional')})</span></label>
                <input type="date" className="input" value={form.expiryDate} onChange={(event) => setForm({ ...form, expiryDate: event.target.value })} />
              </div>
            )}

            <label className="flex items-center gap-2.5 self-end rounded-xl border border-white/10 px-3.5 py-2.5 text-xs">
              <input
                type="checkbox"
                checked={form.expiryTracked}
                onChange={(event) => setForm({ ...form, expiryTracked: event.target.checked })}
                className="h-4 w-4 rounded border-white/20 bg-transparent accent-indigo-400"
              />
              {t('products.expiryTracked')}
            </label>
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button type="button" className="btn btn-ghost" onClick={() => setFormOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={saving}>
              {saving ? t('common.saving') : t('common.save')}
            </button>
          </div>
        </form>
      </Modal>

      {/* Stock adjustment */}
      <Modal
        open={Boolean(adjusting)}
        onClose={() => setAdjusting(null)}
        title={t('products.adjustTitle')}
        subtitle={adjusting ? `${adjusting.name} · ${adjusting.stock_qty} ${adjusting.unit} on hand` : ''}
      >
        {adjusting && (
          <form onSubmit={saveAdjust} className="space-y-4">
            {adjustError && (
              <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{adjustError}</p>
            )}

            <div>
              <label className="label">{t('products.type')}</label>
              <select className="input" value={adjustForm.type} onChange={(event) => setAdjustForm({ ...adjustForm, type: event.target.value })}>
                <option value="in">{t('products.typeIn')}</option>
                <option value="out">{t('products.typeOut')}</option>
                <option value="adjust">{t('products.typeAdjust')}</option>
                <option value="damage">{t('products.typeDamage')}</option>
                <option value="return">{t('products.typeReturn')}</option>
              </select>
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label className="label">{adjustForm.type === 'adjust' ? t('products.typeAdjust') : t('common.qty')}</label>
                <input required type="number" min="0" step="1" className="input" value={adjustForm.qty} onChange={(event) => setAdjustForm({ ...adjustForm, qty: event.target.value })} />
              </div>
              <div>
                <label className="label">{t('products.batchNo')}</label>
                <input className="input" value={adjustForm.batchNo} onChange={(event) => setAdjustForm({ ...adjustForm, batchNo: event.target.value })} placeholder="B-2026-01" />
              </div>
            </div>

            {(adjustForm.type === 'in' || adjustForm.type === 'return') && (
              <div>
                <label className="label">{t('products.expiryDate')} <span className="normal-case">({t('common.optional')})</span></label>
                <input type="date" className="input" value={adjustForm.expiryDate} onChange={(event) => setAdjustForm({ ...adjustForm, expiryDate: event.target.value })} />
              </div>
            )}

            <div>
              <label className="label">{t('products.note')}</label>
              <textarea rows={2} className="input resize-none" value={adjustForm.note} onChange={(event) => setAdjustForm({ ...adjustForm, note: event.target.value })} />
            </div>

            <div className="flex justify-end gap-2">
              <button type="button" className="btn btn-ghost" onClick={() => setAdjusting(null)}>{t('common.cancel')}</button>
              <button type="submit" className="btn btn-primary" disabled={saving}>{saving ? t('common.saving') : t('common.save')}</button>
            </div>
          </form>
        )}
      </Modal>

      {/* Scanner */}
      <Modal open={scanOpen} onClose={() => setScanOpen(false)} title={t('products.scanTitle')} subtitle={t('products.scanHint')}>
        <BarcodeScanner onDetected={handleScan} />
      </Modal>

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">
          {notice}
        </div>
      )}
    </div>
  );
}
```

## `frontend\src\pages\POS.jsx`

```jsx
import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Barcode,
  CheckCircle2,
  CloudOff,
  Download,
  Minus,
  Plus,
  ReceiptText,
  RefreshCw,
  ScanLine,
  Search,
  ShoppingCart,
  Trash2,
  Wifi,
  WifiOff,
  X,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Modal from '../components/Modal.jsx';
import Badge, { StockBadge } from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import BarcodeScanner from '../components/BarcodeScanner.jsx';
import { api, download, flushQueue, getQueue } from '../lib/api.js';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateTime, money } from '../lib/format.js';

const PAYMENTS = ['cash', 'card', 'bkash'];

export default function POS() {
  const { user } = useAuth();
  const { t } = useI18n();
  const currency = user?.currency || 'BDT';

  const { data: productData, loading, error, reload: reloadProducts } = useApi('/products');
  const { data: companyData } = useApi('/company');
  const { data: salesData, reload: reloadSales } = useApi('/sales?limit=8');

  const [query, setQuery] = useState('');
  const [category, setCategory] = useState('');
  const [cart, setCart] = useState([]);
  const [discount, setDiscount] = useState('');
  const [customer, setCustomer] = useState('');
  const [phone, setPhone] = useState('');
  const [payment, setPayment] = useState('cash');
  const [scanOpen, setScanOpen] = useState(false);
  const [receipt, setReceipt] = useState(null);
  const [busy, setBusy] = useState(false);
  const [checkoutError, setCheckoutError] = useState('');
  const [notice, setNotice] = useState('');
  const [online, setOnline] = useState(navigator.onLine);
  const [queued, setQueued] = useState(getQueue().length);

  const products = productData?.products || [];
  const taxRate = Number(companyData?.company?.settings?.taxRate || 0);

  useEffect(() => {
    const sync = () => setQueued(getQueue().length);
    const up = () => setOnline(true);
    const down = () => setOnline(false);
    window.addEventListener('veltory:queue', sync);
    window.addEventListener('veltory:synced', sync);
    window.addEventListener('online', up);
    window.addEventListener('offline', down);
    return () => {
      window.removeEventListener('veltory:queue', sync);
      window.removeEventListener('veltory:synced', sync);
      window.removeEventListener('online', up);
      window.removeEventListener('offline', down);
    };
  }, []);

  useEffect(() => {
    if (!notice) return undefined;
    const timer = setTimeout(() => setNotice(''), 3200);
    return () => clearTimeout(timer);
  }, [notice]);

  const categories = useMemo(
    () => [...new Set(products.map((product) => product.category))],
    [products],
  );

  const filtered = useMemo(() => {
    const term = query.trim().toLowerCase();
    return products.filter((product) => {
      const matchesTerm =
        !term ||
        product.name.toLowerCase().includes(term) ||
        product.sku.toLowerCase().includes(term) ||
        (product.barcode || '').toLowerCase().includes(term);
      const matchesCategory = !category || product.category === category;
      return matchesTerm && matchesCategory;
    });
  }, [products, query, category]);

  const addToCart = useCallback((product, qty = 1) => {
    if (Number(product.stock_qty) <= 0) {
      setNotice(`${product.name} · ${t('pos.outOfStock')}`);
      return;
    }
    setCart((current) => {
      const existing = current.find((item) => item.product.id === product.id);
      if (existing) {
        return current.map((item) =>
          item.product.id === product.id
            ? { ...item, qty: Math.min(item.qty + qty, Number(product.stock_qty)) }
            : item,
        );
      }
      return [...current, { product, qty: Math.min(qty, Number(product.stock_qty)) }];
    });
  }, [t]);

  const changeQty = (productId, nextQty) => {
    setCart((current) =>
      current
        .map((item) =>
          item.product.id === productId
            ? { ...item, qty: Math.max(0, Math.min(nextQty, Number(item.product.stock_qty))) }
            : item,
        )
        .filter((item) => item.qty > 0),
    );
  };

  const removeItem = (productId) => setCart((current) => current.filter((item) => item.product.id !== productId));

  const subtotal = cart.reduce((sum, item) => sum + item.qty * Number(item.product.price), 0);
  const discountValue = Math.min(Number(discount) || 0, subtotal);
  const tax = ((subtotal - discountValue) * taxRate) / 100;
  const total = subtotal - discountValue + tax;

  const handleScan = async (code) => {
    setScanOpen(false);
    const local = products.find(
      (product) =>
        (product.barcode || '').toLowerCase() === code.toLowerCase() ||
        product.sku.toLowerCase() === code.toLowerCase(),
    );
    if (local) {
      addToCart(local);
      setNotice(`${local.name} · ${t('pos.added')}`);
      return;
    }
    try {
      const data = await api.get(`/products/barcode/${encodeURIComponent(code)}`);
      addToCart(data.product);
      setNotice(`${data.product.name} · ${t('pos.added')}`);
    } catch (err) {
      setNotice(err.message);
    }
  };

  const checkout = async () => {
    if (!cart.length) return;
    setBusy(true);
    setCheckoutError('');
    try {
      const clientRef = typeof crypto !== 'undefined' && crypto.randomUUID
        ? crypto.randomUUID()
        : `sale-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;

      const result = await api.post('/sales', {
        items: cart.map((item) => ({
          productId: item.product.id,
          qty: item.qty,
          price: Number(item.product.price),
        })),
        discount: discountValue,
        taxRate,
        paymentMethod: payment,
        customerName: customer.trim() || 'Walk-in',
        customerPhone: phone.trim() || null,
        clientRef,
      });

      if (result.queued) {
        setReceipt({ offline: true, total, invoiceNo: 'PENDING', items: cart.length });
        setNotice(t('pos.queued'));
      } else {
        setReceipt({ ...result, offline: false, items: result.items?.length || 0 });
      }

      setCart([]);
      setDiscount('');
      setCustomer('');
      setPhone('');
      reloadProducts();
      reloadSales();
    } catch (err) {
      setCheckoutError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const syncNow = async () => {
    const result = await flushQueue();
    setQueued(getQueue().length);
    if (result.flushed) {
      setNotice(`${t('pos.synced')} · ${result.flushed}`);
      reloadProducts();
      reloadSales();
    }
  };

  const downloadInvoice = async () => {
    if (!receipt?.sale?.id) return;
    try {
      await download(`/sales/${receipt.sale.id}/invoice.pdf`, `${receipt.sale.invoice_no}.pdf`);
    } catch (err) {
      setNotice(err.message);
    }
  };

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('pos.title')}
        subtitle={t('pos.subtitle')}
        actions={
          <>
            <span className={`badge ${online ? 'badge-ok' : 'badge-warn'}`}>
              {online ? <Wifi size={11} /> : <WifiOff size={11} />}
              {online ? t('pos.online') : t('pos.offline')}
            </span>
            {queued > 0 && (
              <button type="button" onClick={syncNow} className="btn btn-ghost btn-sm">
                <RefreshCw size={13} /> {queued} {t('pos.queue')}
              </button>
            )}
            <button type="button" onClick={() => setScanOpen(true)} className="btn btn-primary btn-sm">
              <ScanLine size={15} /> {t('pos.scan')}
            </button>
          </>
        }
      />

      {!online && (
        <div className="flex items-start gap-2 rounded-xl border border-amber-400/25 bg-amber-500/10 px-4 py-3 text-xs text-amber-200">
          <CloudOff size={15} className="mt-0.5 shrink-0" />
          {t('pos.queued')}
        </div>
      )}

      <ErrorNote message={error} onRetry={reloadProducts} />

      <div className="grid gap-4 xl:grid-cols-[1.6fr_1fr]">
        <div className="space-y-4">
          <GlassCard className="p-4">
            <div className="flex flex-col gap-3 sm:flex-row">
              <div className="relative flex-1">
                <Search size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-500" />
                <input
                  className="input pl-10"
                  placeholder={t('pos.search')}
                  value={query}
                  onChange={(event) => setQuery(event.target.value)}
                />
              </div>
              <button type="button" onClick={() => setScanOpen(true)} className="btn btn-ghost">
                <Barcode size={16} /> {t('pos.scan')}
              </button>
            </div>

            <div className="no-scrollbar mt-3 flex gap-2 overflow-x-auto pb-1">
              <button type="button" onClick={() => setCategory('')} className={`chip ${!category ? 'chip-active' : ''}`}>
                {t('pos.all')}
              </button>
              {categories.map((item) => (
                <button
                  key={item}
                  type="button"
                  onClick={() => setCategory(item)}
                  className={`chip whitespace-nowrap ${category === item ? 'chip-active' : ''}`}
                >
                  {item}
                </button>
              ))}
            </div>
          </GlassCard>

          {loading ? (
            <Loader label={t('common.loading')} />
          ) : filtered.length === 0 ? (
            <GlassCard>
              <EmptyState title={t('products.empty')} subtitle={t('products.emptySub')} />
            </GlassCard>
          ) : (
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 2xl:grid-cols-4">
              {filtered.map((product) => {
                const out = Number(product.stock_qty) <= 0;
                return (
                  <button
                    key={product.id}
                    type="button"
                    onClick={() => addToCart(product)}
                    disabled={out}
                    className={`card card-hover group flex flex-col p-3.5 text-left transition ${
                      out ? 'cursor-not-allowed opacity-50' : 'hover:-translate-y-0.5'
                    }`}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <span className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 bg-gradient-to-br from-indigo-500/15 to-cyan-400/10 text-indigo-300">
                        <ShoppingCart size={15} />
                      </span>
                      <StockBadge stock={product.stock_qty} reorder={product.reorder_level} />
                    </div>
                    <p className="mt-3 line-clamp-2 min-h-[32px] text-xs font-semibold leading-snug">{product.name}</p>
                    <p className="mt-1 font-mono text-[10px] muted">{product.sku}</p>
                    <div className="mt-auto flex items-end justify-between pt-3">
                      <span className="font-display text-sm font-bold">{money(product.price, currency)}</span>
                      <span className="text-[10px] muted">{product.stock_qty} {product.unit} {t('pos.stockLeft')}</span>
                    </div>
                  </button>
                );
              })}
            </div>
          )}
        </div>

        <div className="xl:sticky xl:top-[84px] xl:self-start">
          <GlassCard className="overflow-hidden">
            <div className="flex items-center justify-between border-b border-white/10 px-4 py-3.5">
              <div className="flex items-center gap-2">
                <ShoppingCart size={15} className="text-indigo-300" />
                <h2 className="section-title">{t('pos.cart')}</h2>
                <span className="badge badge-info">{cart.length}</span>
              </div>
              {cart.length > 0 && (
                <button type="button" onClick={() => setCart([])} className="inline-flex items-center gap-1 text-[10px] font-semibold text-rose-300 hover:text-rose-200">
                  <Trash2 size={12} /> {t('pos.clear')}
                </button>
              )}
            </div>

            <div className="max-h-[320px] overflow-y-auto px-4 py-3">
              {cart.length === 0 ? (
                <div className="py-8 text-center">
                  <ShoppingCart size={26} className="mx-auto text-slate-600" />
                  <p className="mt-2 text-xs font-semibold">{t('pos.empty')}</p>
                  <p className="mt-1 text-[10px] muted">{t('pos.emptySub')}</p>
                </div>
              ) : (
                <div className="space-y-3">
                  {cart.map((item) => (
                    <div key={item.product.id} className="flex items-start gap-2.5">
                      <div className="min-w-0 flex-1">
                        <p className="truncate text-xs font-semibold">{item.product.name}</p>
                        <p className="mt-0.5 text-[10px] muted">{money(item.product.price, currency)} × {item.qty}</p>
                      </div>
                      <div className="flex items-center gap-1 rounded-lg border border-white/10">
                        <button type="button" onClick={() => changeQty(item.product.id, item.qty - 1)} className="grid h-6 w-6 place-items-center text-slate-300 hover:bg-white/10">
                          <Minus size={11} />
                        </button>
                        <span className="w-5 text-center text-[11px] font-semibold">{item.qty}</span>
                        <button type="button" onClick={() => changeQty(item.product.id, item.qty + 1)} className="grid h-6 w-6 place-items-center text-slate-300 hover:bg-white/10">
                          <Plus size={11} />
                        </button>
                      </div>
                      <span className="w-16 text-right text-xs font-semibold">{money(item.qty * item.product.price, currency)}</span>
                      <button type="button" onClick={() => removeItem(item.product.id)} className="mt-0.5 text-slate-500 hover:text-rose-300">
                        <X size={13} />
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>

            <div className="space-y-3 border-t border-white/10 px-4 py-4">
              <div className="grid grid-cols-2 gap-2">
                <input className="input" placeholder={t('pos.customer')} value={customer} onChange={(event) => setCustomer(event.target.value)} />
                <input className="input" placeholder={t('pos.phone')} value={phone} onChange={(event) => setPhone(event.target.value)} />
              </div>

              <div className="grid grid-cols-2 gap-2">
                <div>
                  <label className="label">{t('pos.discount')} ({currency})</label>
                  <input type="number" min="0" step="0.01" className="input" value={discount} onChange={(event) => setDiscount(event.target.value)} placeholder="0" />
                </div>
                <div className="flex flex-col justify-end">
                  <div className="flex items-center justify-between text-[11px] muted">
                    <span>{t('pos.tax')} ({taxRate}%)</span>
                    <span>{money(tax, currency)}</span>
                  </div>
                  <div className="mt-1 flex items-center justify-between text-[11px] muted">
                    <span>{t('pos.subtotal')}</span>
                    <span>{money(subtotal, currency)}</span>
                  </div>
                </div>
              </div>

              <div>
                <label className="label">{t('pos.payment')}</label>
                <div className="grid grid-cols-3 gap-2">
                  {PAYMENTS.map((method) => (
                    <button
                      key={method}
                      type="button"
                      onClick={() => setPayment(method)}
                      className={`rounded-lg border px-2 py-2 text-[11px] font-semibold capitalize transition ${
                        payment === method
                          ? 'border-indigo-400/50 bg-indigo-500/15 text-indigo-200'
                          : 'border-white/10 text-slate-400 hover:bg-white/5'
                      }`}
                    >
                      {t(`pos.${method}`)}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex items-end justify-between border-t border-white/10 pt-3">
                <span className="text-xs font-semibold muted">{t('pos.total')}</span>
                <span className="font-display text-2xl font-bold">{money(total, currency)}</span>
              </div>

              {checkoutError && (
                <p className="rounded-lg border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-[11px] text-rose-200">{checkoutError}</p>
              )}

              <button type="button" onClick={checkout} disabled={!cart.length || busy} className="btn btn-primary w-full">
                {busy ? t('pos.selling') : `${t('pos.checkout')} · ${money(total, currency)}`}
              </button>
            </div>
          </GlassCard>
        </div>
      </div>

      <GlassCard className="overflow-hidden">
        <div className="flex items-center gap-2 px-5 pt-5">
          <ReceiptText size={15} className="text-indigo-300" />
          <h2 className="section-title">{t('pos.recent')}</h2>
        </div>
        {salesData?.sales?.length ? (
          <div className="table-wrap mt-3">
            <table className="data">
              <thead>
                <tr>
                  <th>Invoice</th>
                  <th>{t('common.date')}</th>
                  <th>{t('pos.customer')}</th>
                  <th>{t('pos.items')}</th>
                  <th>{t('pos.payment')}</th>
                  <th className="text-right">{t('common.total')}</th>
                </tr>
              </thead>
              <tbody>
                {salesData.sales.map((sale) => (
                  <tr key={sale.id}>
                    <td className="font-mono text-[11px] text-slate-300">{sale.invoice_no}</td>
                    <td className="whitespace-nowrap text-xs muted">{dateTime(sale.created_at)}</td>
                    <td className="text-xs">{sale.customer_name}</td>
                    <td className="text-xs muted">{sale.item_count}</td>
                    <td className="text-xs capitalize muted">{sale.payment_method}</td>
                    <td className="text-right text-xs font-semibold">{money(sale.total, currency)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <EmptyState title={t('pos.noSales')} subtitle={t('pos.emptySub')} />
        )}
      </GlassCard>

      <Modal open={scanOpen} onClose={() => setScanOpen(false)} title={t('products.scanTitle')} subtitle={t('products.scanHint')}>
        <BarcodeScanner onDetected={handleScan} />
      </Modal>

      <Modal
        open={Boolean(receipt)}
        onClose={() => setReceipt(null)}
        title={t('pos.invoiceTitle')}
        subtitle={receipt?.offline ? t('pos.queued') : t('pos.invoiceSub')}
      >
        {receipt && (
          <div className="space-y-5 text-center">
            <div className="mx-auto grid h-16 w-16 place-items-center rounded-full border border-emerald-400/25 bg-emerald-500/10 text-emerald-300">
              {receipt.offline ? <CloudOff size={26} /> : <CheckCircle2 size={30} />}
            </div>

            <div>
              <p className="font-display text-2xl font-bold">{money(receipt.total, currency)}</p>
              <p className="mt-1 font-mono text-[11px] muted">
                {receipt.offline ? 'Queued offline' : receipt.sale?.invoice_no}
              </p>
            </div>

            <div className="grid grid-cols-2 gap-3 text-left">
              <div className="rounded-xl border border-white/10 bg-white/[0.03] px-3 py-2.5">
                <p className="text-[10px] uppercase tracking-wider muted">{t('pos.items')}</p>
                <p className="mt-0.5 text-sm font-semibold">{receipt.items || 0}</p>
              </div>
              <div className="rounded-xl border border-white/10 bg-white/[0.03] px-3 py-2.5">
                <p className="text-[10px] uppercase tracking-wider muted">{t('pos.payment')}</p>
                <p className="mt-0.5 text-sm font-semibold capitalize">{payment}</p>
              </div>
            </div>

            <div className="flex flex-col gap-2">
              {!receipt.offline && (
                <button type="button" onClick={downloadInvoice} className="btn btn-primary w-full">
                  <Download size={15} /> {t('pos.download')}
                </button>
              )}
              <button type="button" onClick={() => setReceipt(null)} className="btn btn-ghost w-full">
                {t('pos.newSale')}
              </button>
            </div>
          </div>
        )}
      </Modal>

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">{notice}</div>
      )}
    </div>
  );
}
```

## `frontend\src\pages\Suppliers.jsx`

```jsx
import { useMemo, useState } from 'react';
import {
  ArrowRight,
  ClipboardList,
  Mail,
  MessageCircle,
  PackagePlus,
  Phone,
  Plus,
  Truck,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Modal from '../components/Modal.jsx';
import Badge from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import { api } from '../lib/api.js';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateShort, money, number } from '../lib/format.js';

const EMPTY_SUPPLIER = {
  name: '',
  contactName: '',
  email: '',
  phone: '',
  whatsapp: '',
  address: '',
  leadTimeDays: '3',
  notes: '',
};

const EMPTY_PO = {
  supplierId: '',
  productId: '',
  qty: '',
  unitCost: '',
  expectedDate: '',
  notes: '',
};

export default function Suppliers() {
  const { user } = useAuth();
  const { t } = useI18n();
  const currency = user?.currency || 'BDT';
  const isAdmin = user?.role === 'admin';

  const suppliersApi = useApi('/suppliers');
  const suggestionsApi = useApi('/suppliers/reorder/suggestions');
  const ordersApi = useApi('/suppliers/purchase-orders/list');
  const productsApi = useApi('/products');

  const [supplierOpen, setSupplierOpen] = useState(false);
  const [supplierForm, setSupplierForm] = useState(EMPTY_SUPPLIER);
  const [poOpen, setPoOpen] = useState(false);
  const [poForm, setPoForm] = useState(EMPTY_PO);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const suppliers = suppliersApi.data?.suppliers || [];
  const suggestions = suggestionsApi.data?.suggestions || [];
  const orders = ordersApi.data?.purchaseOrders || [];
  const products = productsApi.data?.products || [];

  const supplierById = useMemo(
    () => new Map(suppliers.map((supplier) => [supplier.id, supplier])),
    [suppliers],
  );

  const reloadAll = () => {
    suppliersApi.reload();
    suggestionsApi.reload();
    ordersApi.reload();
    productsApi.reload();
  };

  const saveSupplier = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await api.post('/suppliers', {
        name: supplierForm.name.trim(),
        contactName: supplierForm.contactName || null,
        email: supplierForm.email || null,
        phone: supplierForm.phone || null,
        whatsapp: supplierForm.whatsapp || null,
        address: supplierForm.address || null,
        leadTimeDays: Number(supplierForm.leadTimeDays) || 3,
        notes: supplierForm.notes || null,
      });
      setSupplierOpen(false);
      setSupplierForm(EMPTY_SUPPLIER);
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const openPo = (suggestion) => {
    setPoForm({
      supplierId: suggestion?.supplier_id || '',
      productId: suggestion?.id || '',
      qty: suggestion?.suggested_qty ? String(suggestion.suggested_qty) : '',
      unitCost: suggestion?.cost_price !== undefined ? String(suggestion.cost_price) : '',
      expectedDate: '',
      notes: '',
    });
    setError('');
    setPoOpen(true);
  };

  const savePo = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await api.post('/suppliers/purchase-orders', {
        supplierId: poForm.supplierId || null,
        expectedDate: poForm.expectedDate || null,
        notes: poForm.notes || null,
        items: [{
          productId: poForm.productId,
          qty: Number(poForm.qty),
          unitCost: poForm.unitCost === '' ? undefined : Number(poForm.unitCost),
        }],
      });
      setPoOpen(false);
      setNotice(t('sup.poCreated'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const receivePo = async (order) => {
    if (!window.confirm(`${t('sup.receive')} ${order.po_no}?`)) return;
    try {
      await api.patch(`/suppliers/purchase-orders/${order.id}/receive`, {});
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const statusTone = (status) =>
    status === 'received' ? 'ok' : status === 'cancelled' ? 'danger' : status === 'sent' ? 'info' : 'warn';

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('sup.title')}
        subtitle={t('sup.subtitle')}
        actions={
          isAdmin && (
            <>
              <button type="button" onClick={() => openPo(null)} className="btn btn-ghost btn-sm">
                <ClipboardList size={14} /> {t('sup.createPo')}
              </button>
              <button type="button" onClick={() => { setSupplierForm(EMPTY_SUPPLIER); setSupplierOpen(true); }} className="btn btn-primary btn-sm">
                <Plus size={15} /> {t('sup.add')}
              </button>
            </>
          )
        }
      />

      <ErrorNote message={suppliersApi.error || suggestionsApi.error || ordersApi.error} onRetry={reloadAll} />

      <GlassCard className="overflow-hidden">
        <div className="flex items-start justify-between gap-3 px-5 pt-5">
          <div>
            <h2 className="section-title">{t('sup.reorderTitle')}</h2>
            <p className="mt-0.5 text-[11px] muted">{t('sup.reorderSub')}</p>
          </div>
          <Badge tone={suggestions.length ? 'warn' : 'ok'}>{suggestions.length}</Badge>
        </div>

        {suggestionsApi.loading ? (
          <Loader label={t('common.loading')} />
        ) : suggestions.length === 0 ? (
          <EmptyState icon={PackagePlus} title={t('common.noData')} subtitle={t('sup.reorderSub')} />
        ) : (
          <div className="table-wrap mt-3">
            <table className="data">
              <thead>
                <tr>
                  <th>{t('br.product')}</th>
                  <th>{t('common.stock')}</th>
                  <th>{t('sup.suggested')}</th>
                  <th>{t('sup.directory')}</th>
                  <th className="text-right">{t('common.actions')}</th>
                </tr>
              </thead>
              <tbody>
                {suggestions.map((item) => (
                  <tr key={item.id}>
                    <td>
                      <p className="text-xs font-semibold">{item.name}</p>
                      <p className="font-mono text-[10px] muted">{item.sku}</p>
                    </td>
                    <td>
                      <span className={`badge ${item.stock_qty <= 0 ? 'badge-danger' : 'badge-warn'}`}>
                        {item.stock_qty} / {item.reorder_level} {item.unit}
                      </span>
                    </td>
                    <td className="text-xs font-semibold text-cyan-300">+{item.suggested_qty} {item.unit}</td>
                    <td className="text-xs muted">
                      {item.supplier_name || '—'}
                      {item.lead_time_days != null && <span className="ml-1 text-[10px]">({item.lead_time_days}d)</span>}
                    </td>
                    <td className="text-right">
                      {isAdmin && (
                        <button type="button" onClick={() => openPo(item)} className="btn btn-ghost btn-sm">
                          {t('sup.order')} <ArrowRight size={12} />
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </GlassCard>

      <div>
        <div className="mb-3 flex items-center justify-between">
          <h2 className="section-title">{t('sup.directory')}</h2>
          <span className="text-[11px] muted">{number(suppliers.length)}</span>
        </div>

        {suppliersApi.loading ? (
          <Loader label={t('common.loading')} />
        ) : suppliers.length === 0 ? (
          <GlassCard>
            <EmptyState icon={Truck} title={t('sup.empty')} subtitle={t('sup.subtitle')} />
          </GlassCard>
        ) : (
          <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
            {suppliers.map((supplier) => (
              <GlassCard key={supplier.id} className="card-hover p-4">
                <div className="flex items-start justify-between gap-2">
                  <div className="flex items-center gap-2.5">
                    <span className="grid h-9 w-9 place-items-center rounded-lg border border-white/10 bg-gradient-to-br from-indigo-500/15 to-cyan-400/10 text-indigo-300">
                      <Truck size={15} />
                    </span>
                    <div>
                      <p className="text-sm font-semibold">{supplier.name}</p>
                      <p className="text-[10px] muted">{supplier.contact_name || '—'}</p>
                    </div>
                  </div>
                  {supplier.low_stock > 0 && <Badge tone="warn">{supplier.low_stock} {t('sup.low')}</Badge>}
                </div>

                <div className="mt-3 space-y-1.5 text-[11px] muted">
                  {supplier.phone && (
                    <p className="flex items-center gap-1.5"><Phone size={11} /> {supplier.phone}</p>
                  )}
                  {supplier.email && (
                    <p className="flex items-center gap-1.5 truncate"><Mail size={11} /> {supplier.email}</p>
                  )}
                  {supplier.whatsapp && (
                    <a
                      href={`https://wa.me/${String(supplier.whatsapp).replace(/[^0-9]/g, '')}`}
                      target="_blank"
                      rel="noreferrer"
                      className="flex items-center gap-1.5 text-emerald-300 hover:underline"
                    >
                      <MessageCircle size={11} /> {supplier.whatsapp}
                    </a>
                  )}
                </div>

                <div className="mt-3 flex items-center justify-between border-t border-white/10 pt-3 text-[10px] muted">
                  <span>{supplier.products} {t('sup.products')}</span>
                  <span>{t('sup.leadTime')}: {supplier.lead_time_days}d</span>
                </div>
              </GlassCard>
            ))}
          </div>
        )}
      </div>

      <GlassCard className="overflow-hidden">
        <div className="flex items-start justify-between gap-3 px-5 pt-5">
          <div>
            <h2 className="section-title">{t('sup.poTitle')}</h2>
            <p className="mt-0.5 text-[11px] muted">{t('sup.poSub')}</p>
          </div>
          {isAdmin && (
            <button type="button" onClick={() => openPo(null)} className="btn btn-ghost btn-sm">
              <Plus size={13} /> {t('sup.createPo')}
            </button>
          )}
        </div>

        {ordersApi.loading ? (
          <Loader label={t('common.loading')} />
        ) : orders.length === 0 ? (
          <EmptyState icon={ClipboardList} title={t('sup.noPo')} subtitle={t('sup.poSub')} />
        ) : (
          <div className="table-wrap mt-3">
            <table className="data">
              <thead>
                <tr>
                  <th>PO</th>
                  <th>{t('sup.directory')}</th>
                  <th>{t('common.date')}</th>
                  <th>{t('sup.items')}</th>
                  <th className="text-right">{t('common.total')}</th>
                  <th>{t('common.status')}</th>
                  <th className="text-right">{t('common.actions')}</th>
                </tr>
              </thead>
              <tbody>
                {orders.map((order) => (
                  <tr key={order.id}>
                    <td className="font-mono text-[11px] text-slate-300">{order.po_no}</td>
                    <td className="text-xs">{order.supplier_name || '—'}</td>
                    <td className="whitespace-nowrap text-xs muted">{dateShort(order.created_at)}</td>
                    <td className="text-xs muted">{order.item_count}</td>
                    <td className="text-right text-xs font-semibold">{money(order.total, currency)}</td>
                    <td>
                      <Badge tone={statusTone(order.status)}>{order.status}</Badge>
                    </td>
                    <td className="text-right">
                      {isAdmin && order.status !== 'received' && order.status !== 'cancelled' && (
                        <button type="button" onClick={() => receivePo(order)} className="btn btn-ghost btn-sm">
                          {t('sup.receive')}
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </GlassCard>

      <Modal open={supplierOpen} onClose={() => setSupplierOpen(false)} title={t('sup.new')} subtitle={t('sup.directory')}>
        <form onSubmit={saveSupplier} className="space-y-4">
          {error && <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{error}</p>}

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="sm:col-span-2">
              <label className="label">{t('common.name')}</label>
              <input required className="input" value={supplierForm.name} onChange={(event) => setSupplierForm({ ...supplierForm, name: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('sup.contact')}</label>
              <input className="input" value={supplierForm.contactName} onChange={(event) => setSupplierForm({ ...supplierForm, contactName: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('common.phone')}</label>
              <input className="input" value={supplierForm.phone} onChange={(event) => setSupplierForm({ ...supplierForm, phone: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('common.email')}</label>
              <input type="email" className="input" value={supplierForm.email} onChange={(event) => setSupplierForm({ ...supplierForm, email: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('sup.whatsapp')}</label>
              <input className="input" value={supplierForm.whatsapp} onChange={(event) => setSupplierForm({ ...supplierForm, whatsapp: event.target.value })} />
            </div>
            <div className="sm:col-span-2">
              <label className="label">{t('common.address')}</label>
              <input className="input" value={supplierForm.address} onChange={(event) => setSupplierForm({ ...supplierForm, address: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('sup.leadTime')}</label>
              <input type="number" min="0" className="input" value={supplierForm.leadTimeDays} onChange={(event) => setSupplierForm({ ...supplierForm, leadTimeDays: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('common.notes')}</label>
              <input className="input" value={supplierForm.notes} onChange={(event) => setSupplierForm({ ...supplierForm, notes: event.target.value })} />
            </div>
          </div>

          <div className="flex justify-end gap-2">
            <button type="button" className="btn btn-ghost" onClick={() => setSupplierOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={busy}>{busy ? t('common.saving') : t('common.save')}</button>
          </div>
        </form>
      </Modal>

      <Modal open={poOpen} onClose={() => setPoOpen(false)} title={t('sup.createPo')} subtitle={t('sup.poSub')}>
        <form onSubmit={savePo} className="space-y-4">
          {error && <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{error}</p>}

          <div>
            <label className="label">{t('sup.selectSupplier')}</label>
            <select className="input" value={poForm.supplierId} onChange={(event) => setPoForm({ ...poForm, supplierId: event.target.value })}>
              <option value="">{t('common.none')}</option>
              {suppliers.map((supplier) => (
                <option key={supplier.id} value={supplier.id}>{supplier.name}</option>
              ))}
            </select>
          </div>

          <div>
            <label className="label">{t('br.product')}</label>
            <select required className="input" value={poForm.productId} onChange={(event) => {
              const product = products.find((item) => item.id === event.target.value);
              setPoForm({
                ...poForm,
                productId: event.target.value,
                unitCost: product ? String(product.cost_price) : poForm.unitCost,
              });
            }}>
              <option value="">—</option>
              {products.map((product) => (
                <option key={product.id} value={product.id}>{product.name} ({product.stock_qty} {product.unit})</option>
              ))}
            </select>
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="label">{t('sup.orderQty')}</label>
              <input required type="number" min="1" className="input" value={poForm.qty} onChange={(event) => setPoForm({ ...poForm, qty: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('sup.unitCost')} ({currency})</label>
              <input type="number" min="0" step="0.01" className="input" value={poForm.unitCost} onChange={(event) => setPoForm({ ...poForm, unitCost: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('sup.expected')}</label>
              <input type="date" className="input" value={poForm.expectedDate} onChange={(event) => setPoForm({ ...poForm, expectedDate: event.target.value })} />
            </div>
            <div>
              <label className="label">{t('common.notes')}</label>
              <input className="input" value={poForm.notes} onChange={(event) => setPoForm({ ...poForm, notes: event.target.value })} />
            </div>
          </div>

          <div className="rounded-xl border border-white/10 bg-white/[0.03] px-3.5 py-3 text-xs">
            <span className="muted">{t('sup.poTotal')}: </span>
            <span className="font-semibold">
              {money((Number(poForm.qty) || 0) * (Number(poForm.unitCost) || 0), currency)}
            </span>
          </div>

          <div className="flex justify-end gap-2">
            <button type="button" className="btn btn-ghost" onClick={() => setPoOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={busy}>{busy ? t('common.saving') : t('common.save')}</button>
          </div>
        </form>
      </Modal>

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">{notice}</div>
      )}
    </div>
  );
}
```

## `frontend\src\pages\Branches.jsx`

```jsx
import { useState } from 'react';
import {
  ArrowRightLeft,
  Building2,
  Check,
  MapPin,
  Package,
  Phone,
  Plus,
  Users,
  X,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Modal from '../components/Modal.jsx';
import Badge from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import { api } from '../lib/api.js';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateShort, number } from '../lib/format.js';

const EMPTY_BRANCH = { name: '', address: '', phone: '' };
const EMPTY_TRANSFER = { fromBranch: '', toBranch: '', productId: '', qty: '', note: '' };

export default function Branches() {
  const { user } = useAuth();
  const { t } = useI18n();
  const isAdmin = user?.role === 'admin';

  const branchesApi = useApi('/branches');
  const transfersApi = useApi('/transfers');
  const productsApi = useApi('/products');

  const branches = branchesApi.data?.branches || [];
  const transfers = transfersApi.data?.transfers || [];
  const products = productsApi.data?.products || [];

  const [branchOpen, setBranchOpen] = useState(false);
  const [branchForm, setBranchForm] = useState(EMPTY_BRANCH);
  const [transferForm, setTransferForm] = useState(EMPTY_TRANSFER);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const reloadAll = () => {
    branchesApi.reload();
    transfersApi.reload();
    productsApi.reload();
  };

  const saveBranch = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await api.post('/branches', {
        name: branchForm.name.trim(),
        address: branchForm.address || null,
        phone: branchForm.phone || null,
      });
      setBranchOpen(false);
      setBranchForm(EMPTY_BRANCH);
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const createTransfer = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await api.post('/transfers', {
        fromBranch: transferForm.fromBranch,
        toBranch: transferForm.toBranch,
        note: transferForm.note || null,
        items: [{ productId: transferForm.productId, qty: Number(transferForm.qty) }],
      });
      setTransferForm(EMPTY_TRANSFER);
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const completeTransfer = async (transfer) => {
    try {
      await api.patch(`/transfers/${transfer.id}/complete`, {});
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const cancelTransfer = async (transfer) => {
    try {
      await api.patch(`/transfers/${transfer.id}/cancel`, {});
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('br.title')}
        subtitle={t('br.subtitle')}
        actions={
          isAdmin && (
            <button type="button" onClick={() => { setBranchForm(EMPTY_BRANCH); setBranchOpen(true); }} className="btn btn-primary btn-sm">
              <Plus size={15} /> {t('br.add')}
            </button>
          )
        }
      />

      <ErrorNote message={branchesApi.error || transfersApi.error} onRetry={reloadAll} />

      {branchesApi.loading ? (
        <Loader label={t('common.loading')} />
      ) : (
        <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          {branches.map((branch) => (
            <GlassCard key={branch.id} className="card-hover relative overflow-hidden p-4">
              {branch.is_default && (
                <span className="absolute right-3 top-3">
                  <Badge tone="info">{t('br.default')}</Badge>
                </span>
              )}
              <span className="grid h-10 w-10 place-items-center rounded-xl border border-white/10 bg-gradient-to-br from-indigo-500/15 to-cyan-400/10 text-indigo-300">
                <Building2 size={17} />
              </span>
              <p className="mt-3 text-sm font-semibold">{branch.name}</p>
              <p className="mt-1 flex items-start gap-1.5 text-[11px] leading-relaxed muted">
                <MapPin size={11} className="mt-0.5 shrink-0" /> {branch.address || '—'}
              </p>
              {branch.phone && (
                <p className="mt-1 flex items-center gap-1.5 text-[11px] muted"><Phone size={11} /> {branch.phone}</p>
              )}

              <div className="mt-4 grid grid-cols-3 gap-2 border-t border-white/10 pt-3 text-center">
                <div>
                  <p className="font-display text-sm font-bold">{number(branch.units)}</p>
                  <p className="text-[9px] uppercase tracking-wider muted">{t('br.units')}</p>
                </div>
                <div>
                  <p className="font-display text-sm font-bold">{number(branch.products)}</p>
                  <p className="text-[9px] uppercase tracking-wider muted">{t('br.products')}</p>
                </div>
                <div>
                  <p className="font-display text-sm font-bold">{number(branch.staff)}</p>
                  <p className="text-[9px] uppercase tracking-wider muted">{t('br.staff')}</p>
                </div>
              </div>
            </GlassCard>
          ))}
        </div>
      )}

      <div className="grid gap-4 xl:grid-cols-[1fr_1.4fr]">
        <GlassCard className="p-5">
          <div className="flex items-center gap-2">
            <ArrowRightLeft size={15} className="text-cyan-300" />
            <h2 className="section-title">{t('br.transferTitle')}</h2>
          </div>
          <p className="mt-0.5 text-[11px] muted">{t('br.transferSub')}</p>

          <form onSubmit={createTransfer} className="mt-4 space-y-3">
            {error && <p className="rounded-lg border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-[11px] text-rose-200">{error}</p>}

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="label">{t('br.from')}</label>
                <select required className="input" value={transferForm.fromBranch} onChange={(event) => setTransferForm({ ...transferForm, fromBranch: event.target.value })}>
                  <option value="">—</option>
                  {branches.map((branch) => <option key={branch.id} value={branch.id}>{branch.name}</option>)}
                </select>
              </div>
              <div>
                <label className="label">{t('br.to')}</label>
                <select required className="input" value={transferForm.toBranch} onChange={(event) => setTransferForm({ ...transferForm, toBranch: event.target.value })}>
                  <option value="">—</option>
                  {branches.map((branch) => <option key={branch.id} value={branch.id}>{branch.name}</option>)}
                </select>
              </div>
            </div>

            <div>
              <label className="label">{t('br.product')}</label>
              <select required className="input" value={transferForm.productId} onChange={(event) => setTransferForm({ ...transferForm, productId: event.target.value })}>
                <option value="">—</option>
                {products.map((product) => (
                  <option key={product.id} value={product.id}>{product.name} · {product.stock_qty} {product.unit}</option>
                ))}
              </select>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="label">{t('br.qty')}</label>
                <input required type="number" min="1" className="input" value={transferForm.qty} onChange={(event) => setTransferForm({ ...transferForm, qty: event.target.value })} />
              </div>
              <div>
                <label className="label">{t('br.note')}</label>
                <input className="input" value={transferForm.note} onChange={(event) => setTransferForm({ ...transferForm, note: event.target.value })} />
              </div>
            </div>

            <button type="submit" className="btn btn-primary w-full" disabled={busy}>
              {busy ? t('common.saving') : t('br.create')}
            </button>
          </form>
        </GlassCard>

        <GlassCard className="overflow-hidden">
          <div className="flex items-center justify-between px-5 pt-5">
            <h2 className="section-title">{t('br.transfers')}</h2>
            <span className="text-[11px] muted">{transfers.length}</span>
          </div>

          {transfersApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : transfers.length === 0 ? (
            <EmptyState icon={ArrowRightLeft} title={t('br.noTransfers')} subtitle={t('br.transferSub')} />
          ) : (
            <div className="mt-3 divide-y divide-white/5">
              {transfers.map((transfer) => (
                <div key={transfer.id} className="flex flex-wrap items-center gap-3 px-5 py-3.5">
                  <div className="min-w-0 flex-1">
                    <p className="text-xs font-semibold">
                      {transfer.from_branch_name} <span className="text-slate-500">→</span> {transfer.to_branch_name}
                    </p>
                    <p className="mt-0.5 text-[10px] muted">
                      {transfer.item_count} {t('sup.items')} · {transfer.total_qty} {t('common.qty')} · {dateShort(transfer.created_at)}
                    </p>
                  </div>
                  <Badge tone={transfer.status === 'completed' ? 'ok' : transfer.status === 'cancelled' ? 'danger' : 'warn'}>
                    {t(`br.${transfer.status}`)}
                  </Badge>
                  {transfer.status === 'pending' && (
                    <div className="flex gap-1.5">
                      <button type="button" onClick={() => completeTransfer(transfer)} className="btn btn-ghost btn-sm">
                        <Check size={12} /> {t('br.complete')}
                      </button>
                      {isAdmin && (
                        <button type="button" onClick={() => cancelTransfer(transfer)} className="grid h-8 w-8 place-items-center rounded-lg border border-rose-400/20 text-rose-300 hover:bg-rose-500/10" title={t('br.cancel')}>
                          <X size={13} />
                        </button>
                      )}
                    </div>
                  )}
                </div>
              ))}
            </div>
          )}
        </GlassCard>
      </div>

      <Modal open={branchOpen} onClose={() => setBranchOpen(false)} title={t('br.new')} subtitle={t('br.subtitle')}>
        <form onSubmit={saveBranch} className="space-y-4">
          {error && <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{error}</p>}
          <div>
            <label className="label">{t('br.name')}</label>
            <input required className="input" value={branchForm.name} onChange={(event) => setBranchForm({ ...branchForm, name: event.target.value })} />
          </div>
          <div>
            <label className="label">{t('br.address')}</label>
            <input className="input" value={branchForm.address} onChange={(event) => setBranchForm({ ...branchForm, address: event.target.value })} />
          </div>
          <div>
            <label className="label">{t('br.phone')}</label>
            <input className="input" value={branchForm.phone} onChange={(event) => setBranchForm({ ...branchForm, phone: event.target.value })} />
          </div>
          <div className="flex justify-end gap-2">
            <button type="button" className="btn btn-ghost" onClick={() => setBranchOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={busy}>{busy ? t('common.saving') : t('common.save')}</button>
          </div>
        </form>
      </Modal>

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">{notice}</div>
      )}
    </div>
  );
}
```

## `frontend\src\pages\Reports.jsx`

```jsx
import { useEffect, useState } from 'react';
import {
  ArrowDownRight,
  ArrowUpRight,
  Clock3,
  Download,
  FileText,
  RefreshCw,
  Sparkles,
  TrendingUp,
  Wallet,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Badge from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import { api, download } from '../lib/api.js';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateShort, money, number } from '../lib/format.js';

const TABS = [
  { key: 'weekly', label: 'rep.weekly', icon: Sparkles },
  { key: 'profit', label: 'rep.profitTitle', icon: TrendingUp },
  { key: 'dead', label: 'rep.deadStock', icon: Clock3 },
  { key: 'expiring', label: 'rep.expiring', icon: Clock3 },
];

export default function Reports() {
  const { user } = useAuth();
  const { t } = useI18n();
  const currency = user?.currency || 'BDT';

  const [tab, setTab] = useState('weekly');
  const [report, setReport] = useState(null);
  const [generating, setGenerating] = useState(false);
  const [notice, setNotice] = useState('');

  const weeklyApi = useApi('/reports/weekly');
  const profitApi = useApi('/reports/profit');
  const deadApi = useApi('/reports/dead-stock');
  const expiringApi = useApi('/reports/expiring');

  useEffect(() => {
    if (weeklyApi.data) setReport(weeklyApi.data.report);
  }, [weeklyApi.data]);

  useEffect(() => {
    if (!notice) return undefined;
    const timer = setTimeout(() => setNotice(''), 3200);
    return () => clearTimeout(timer);
  }, [notice]);

  const generate = async () => {
    setGenerating(true);
    try {
      const data = await api.post('/reports/weekly', {});
      setReport(data.report);
      setNotice(t('common.saved'));
    } catch (err) {
      setNotice(err.message);
    } finally {
      setGenerating(false);
    }
  };

  const exportCsv = async (type, filename) => {
    try {
      await download(`/reports/export?type=${type}`, filename);
    } catch (err) {
      setNotice(err.message);
    }
  };

  const payload = report?.payload;
  const summary = payload?.summary;

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('rep.title')}
        subtitle={t('rep.subtitle')}
        actions={
          <button type="button" onClick={generate} disabled={generating} className="btn btn-primary btn-sm">
            {generating ? <RefreshCw size={14} className="animate-spin" /> : <Sparkles size={14} />}
            {generating ? t('rep.generating') : t('rep.generate')}
          </button>
        }
      />

      <ErrorNote message={weeklyApi.error || profitApi.error || deadApi.error} onRetry={() => { weeklyApi.reload(); profitApi.reload(); deadApi.reload(); expiringApi.reload(); }} />

      <div className="flex flex-wrap items-center gap-2">
        {TABS.map((item) => {
          const Icon = item.icon;
          return (
            <button key={item.key} type="button" onClick={() => setTab(item.key)} className={`chip ${tab === item.key ? 'chip-active' : ''}`}>
              <Icon size={13} /> {t(item.label)}
            </button>
          );
        })}

        <div className="ml-auto flex flex-wrap items-center gap-1.5">
          <button type="button" onClick={() => exportCsv('products', 'veltory-products.csv')} className="btn btn-ghost btn-sm">
            <Download size={12} /> {t('rep.exportProducts')}
          </button>
          <button type="button" onClick={() => exportCsv('sales', 'veltory-sales.csv')} className="btn btn-ghost btn-sm">
            <Download size={12} /> {t('rep.exportSales')}
          </button>
          <button type="button" onClick={() => exportCsv('movements', 'veltory-stock-movements.csv')} className="btn btn-ghost btn-sm">
            <Download size={12} /> {t('rep.exportMovements')}
          </button>
        </div>
      </div>

      {tab === 'weekly' && (
        weeklyApi.loading ? (
          <Loader label={t('common.loading')} />
        ) : !report || !payload ? (
          <GlassCard>
            <EmptyState
              icon={FileText}
              title={t('rep.noReport')}
              subtitle={t('rep.noReportSub')}
              action={<button type="button" onClick={generate} disabled={generating} className="btn btn-primary btn-sm"><Sparkles size={14} /> {t('rep.generate')}</button>}
            />
          </GlassCard>
        ) : (
          <div className="space-y-4">
            <GlassCard className="relative overflow-hidden p-5">
              <div className="pointer-events-none absolute -right-16 -top-16 h-48 w-48 rounded-full bg-indigo-500/15 blur-3xl" />
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex items-center gap-2">
                  <span className="grid h-9 w-9 place-items-center rounded-xl border border-indigo-400/25 bg-indigo-500/15 text-indigo-300">
                    <Sparkles size={16} />
                  </span>
                  <div>
                    <h2 className="section-title">{t('rep.latest')}</h2>
                    <p className="text-[10px] muted">
                      {t('rep.period')}: {dateShort(report.period_start)} → {dateShort(report.period_end)}
                    </p>
                  </div>
                </div>
                <Badge tone="info">{report.kind}</Badge>
              </div>

              <div className="mt-4 rounded-2xl border border-white/10 bg-white/[0.03] p-4">
                <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-indigo-300">{t('rep.narrative')}</p>
                <p className="mt-2 text-sm leading-relaxed text-slate-300">{payload.narrative}</p>
              </div>

              <div className="mt-4 grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
                {[
                  { label: t('rep.revenue'), value: money(summary?.revenue, currency), icon: TrendingUp },
                  { label: t('rep.profit'), value: money(summary?.profit, currency), icon: Wallet },
                  { label: t('rep.orders'), value: number(summary?.orders), icon: FileText },
                  { label: t('rep.stockValue'), value: money(summary?.stockValue, currency), icon: Sparkles },
                ].map((item) => {
                  const Icon = item.icon;
                  return (
                    <div key={item.label} className="rounded-xl border border-white/10 bg-white/[0.03] px-3.5 py-3">
                      <div className="flex items-center justify-between">
                        <span className="text-[10px] uppercase tracking-wider muted">{item.label}</span>
                        <Icon size={13} className="text-slate-500" />
                      </div>
                      <p className="mt-1.5 font-display text-lg font-bold">{item.value}</p>
                    </div>
                  );
                })}
              </div>

              {summary?.changePct != null && (
                <p className="mt-3 flex items-center gap-1.5 text-[11px] muted">
                  {summary.changePct >= 0 ? <ArrowUpRight size={13} className="text-emerald-300" /> : <ArrowDownRight size={13} className="text-rose-300" />}
                  <span className={summary.changePct >= 0 ? 'text-emerald-300' : 'text-rose-300'}>
                    {Math.abs(summary.changePct)}%
                  </span>
                  {t('rep.change')} · {summary.units} {t('rep.units')}
                </p>
              )}
            </GlassCard>

            <div className="grid gap-4 xl:grid-cols-2">
              <GlassCard className="overflow-hidden">
                <div className="px-5 pt-5">
                  <h2 className="section-title">{t('rep.restock')}</h2>
                  <p className="mt-0.5 text-[11px] muted">{t('sup.reorderSub')}</p>
                </div>
                {payload.restock?.length ? (
                  <div className="table-wrap mt-3">
                    <table className="data">
                      <thead>
                        <tr>
                          <th>{t('br.product')}</th>
                          <th>{t('common.stock')}</th>
                          <th className="text-right">{t('sup.suggested')}</th>
                        </tr>
                      </thead>
                      <tbody>
                        {payload.restock.map((item) => (
                          <tr key={item.id}>
                            <td className="text-xs font-semibold">{item.name}</td>
                            <td><Badge tone="warn">{item.stock_qty} {item.unit}</Badge></td>
                            <td className="text-right text-xs font-semibold text-cyan-300">+{item.suggested_qty}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ) : (
                  <EmptyState title={t('common.noData')} />
                )}
              </GlassCard>

              <GlassCard className="overflow-hidden">
                <div className="px-5 pt-5">
                  <h2 className="section-title">{t('rep.expiring')}</h2>
                  <p className="mt-0.5 text-[11px] muted">{t('rep.discount')}</p>
                </div>
                {payload.expiring?.length ? (
                  <div className="mt-3 divide-y divide-white/5">
                    {payload.expiring.slice(0, 6).map((batch) => (
                      <div key={batch.id} className="flex items-center gap-3 px-5 py-3">
                        <div className="min-w-0 flex-1">
                          <p className="truncate text-xs font-semibold">{batch.name}</p>
                          <p className="text-[10px] muted">{batch.quantity} units · {String(batch.expiry_date).slice(0, 10)}</p>
                        </div>
                        <Badge tone={batch.days_left <= 3 ? 'danger' : 'warn'}>{batch.days_left}d</Badge>
                        <Badge tone="info">-{batch.suggested_discount}%</Badge>
                      </div>
                    ))}
                  </div>
                ) : (
                  <EmptyState title={t('common.noData')} />
                )}
              </GlassCard>
            </div>

            <GlassCard className="overflow-hidden">
              <div className="px-5 pt-5">
                <h2 className="section-title">{t('rep.topProducts')}</h2>
              </div>
              {payload.topProducts?.length ? (
                <div className="table-wrap mt-3">
                  <table className="data">
                    <thead>
                      <tr>
                        <th>{t('br.product')}</th>
                        <th>{t('rep.units')}</th>
                        <th className="text-right">{t('rep.revenue')}</th>
                        <th className="text-right">{t('rep.profit')}</th>
                      </tr>
                    </thead>
                    <tbody>
                      {payload.topProducts.map((product) => (
                        <tr key={product.name}>
                          <td className="text-xs font-semibold">{product.name}</td>
                          <td className="text-xs muted">{product.units}</td>
                          <td className="text-right text-xs">{money(product.revenue, currency)}</td>
                          <td className="text-right text-xs font-semibold text-emerald-300">{money(product.profit, currency)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              ) : (
                <EmptyState title={t('common.noData')} />
              )}
            </GlassCard>
          </div>
        )
      )}

      {tab === 'profit' && (
        <GlassCard className="overflow-hidden">
          <div className="px-5 pt-5">
            <h2 className="section-title">{t('rep.profitTitle')}</h2>
            <p className="mt-0.5 text-[11px] muted">{t('rep.profitSub')}</p>
          </div>
          {profitApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : (profitApi.data?.products || []).length === 0 ? (
            <EmptyState title={t('common.noData')} />
          ) : (
            <div className="table-wrap mt-3">
              <table className="data">
                <thead>
                  <tr>
                    <th>{t('br.product')}</th>
                    <th className="text-right">{t('common.price')}</th>
                    <th className="text-right">{t('rep.margin')}</th>
                    <th className="text-right">{t('rep.units30')}</th>
                    <th className="text-right">{t('rep.revenue30')}</th>
                    <th className="text-right">{t('rep.profit30')}</th>
                  </tr>
                </thead>
                <tbody>
                  {profitApi.data.products.map((product) => (
                    <tr key={product.id}>
                      <td>
                        <p className="text-xs font-semibold">{product.name}</p>
                        <p className="font-mono text-[10px] muted">{product.sku}</p>
                      </td>
                      <td className="text-right text-xs">{money(product.price, currency)}</td>
                      <td className="text-right">
                        <Badge tone={Number(product.margin_pct) >= 25 ? 'ok' : Number(product.margin_pct) >= 10 ? 'warn' : 'danger'}>
                          {product.margin_pct == null ? '—' : `${product.margin_pct}%`}
                        </Badge>
                      </td>
                      <td className="text-right text-xs muted">{product.units_30d}</td>
                      <td className="text-right text-xs">{money(product.revenue_30d, currency)}</td>
                      <td className="text-right text-xs font-semibold text-emerald-300">{money(product.profit_30d, currency)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </GlassCard>
      )}

      {tab === 'dead' && (
        <GlassCard className="overflow-hidden">
          <div className="flex flex-wrap items-center justify-between gap-2 px-5 pt-5">
            <div>
              <h2 className="section-title">{t('rep.deadStock')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('rep.deadSub')}</p>
            </div>
            <Badge tone="warn">{t('rep.capital')}: {money(deadApi.data?.capital, currency)}</Badge>
          </div>
          {deadApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : (deadApi.data?.products || []).length === 0 ? (
            <EmptyState title={t('common.noData')} subtitle={t('rep.deadSub')} />
          ) : (
            <div className="table-wrap mt-3">
              <table className="data">
                <thead>
                  <tr>
                    <th>{t('br.product')}</th>
                    <th>{t('common.stock')}</th>
                    <th>{t('rep.lastSold')}</th>
                    <th className="text-right">{t('rep.capital')}</th>
                  </tr>
                </thead>
                <tbody>
                  {deadApi.data.products.map((product) => (
                    <tr key={product.id}>
                      <td>
                        <p className="text-xs font-semibold">{product.name}</p>
                        <p className="font-mono text-[10px] muted">{product.sku}</p>
                      </td>
                      <td className="text-xs muted">{product.stock_qty} {product.unit || ''}</td>
                      <td className="text-xs muted">{product.last_sold ? dateShort(product.last_sold) : '—'}</td>
                      <td className="text-right text-xs font-semibold text-amber-300">{money(product.capital, currency)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </GlassCard>
      )}

      {tab === 'expiring' && (
        <GlassCard className="overflow-hidden">
          <div className="px-5 pt-5">
            <h2 className="section-title">{t('rep.expiring')}</h2>
            <p className="mt-0.5 text-[11px] muted">{t('rep.discount')} · 30 {t('rep.days')}</p>
          </div>
          {expiringApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : (expiringApi.data?.batches || []).length === 0 ? (
            <EmptyState title={t('common.noData')} />
          ) : (
            <div className="table-wrap mt-3">
              <table className="data">
                <thead>
                  <tr>
                    <th>{t('br.product')}</th>
                    <th>{t('common.stock')}</th>
                    <th>{t('products.expiryDate')}</th>
                    <th>{t('rep.days')}</th>
                    <th className="text-right">{t('rep.discount')}</th>
                  </tr>
                </thead>
                <tbody>
                  {expiringApi.data.batches.map((batch) => (
                    <tr key={batch.id}>
                      <td>
                        <p className="text-xs font-semibold">{batch.name}</p>
                        <p className="font-mono text-[10px] muted">{batch.batch_no}</p>
                      </td>
                      <td className="text-xs muted">{batch.quantity}</td>
                      <td className="text-xs muted">{String(batch.expiry_date).slice(0, 10)}</td>
                      <td>
                        <Badge tone={batch.days_left <= 3 ? 'danger' : 'warn'}>{batch.days_left}d</Badge>
                      </td>
                      <td className="text-right">
                        <Badge tone="info">-{batch.suggested_discount}%</Badge>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </GlassCard>
      )}

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">{notice}</div>
      )}
    </div>
  );
}
```

## `frontend\src\pages\Assistant.jsx`

```jsx
import { useEffect, useRef, useState } from 'react';
import { Loader2, Mic, MicOff, Send, Sparkles, User } from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import { api } from '../lib/api.js';
import { useI18n } from '../context/I18nContext.jsx';

function RichText({ text }) {
  return (
    <div className="space-y-1.5">
      {String(text).split('\n').map((raw, index) => {
        const bullet = /^[-•]\s+/.test(raw);
        const line = bullet ? raw.replace(/^[-•]\s+/, '') : raw;
        if (!line.trim()) return <div key={index} className="h-1" />;

        const parts = line.split(/(\*\*[^*]+\*\*)/g);
        return (
          <p key={index} className={bullet ? 'relative pl-3.5' : ''}>
            {bullet && <span className="absolute left-0 top-[7px] h-1 w-1 rounded-full bg-indigo-300" />}
            {parts.map((part, partIndex) =>
              part.startsWith('**') && part.endsWith('**') ? (
                <strong key={partIndex} className="font-semibold">{part.slice(2, -2)}</strong>
              ) : (
                <span key={partIndex}>{part}</span>
              ),
            )}
          </p>
        );
      })}
    </div>
  );
}

export default function Assistant() {
  const { t, lang } = useI18n();
  const [messages, setMessages] = useState([]);
  const [input, setInput] = useState('');
  const [busy, setBusy] = useState(false);
  const [listening, setListening] = useState(false);
  const [notice, setNotice] = useState('');
  const bottomRef = useRef(null);
  const recognitionRef = useRef(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth', block: 'end' });
  }, [messages, busy]);

  useEffect(() => () => recognitionRef.current?.stop?.(), []);

  const sendMessage = async (override) => {
    const text = String(override ?? input).trim();
    if (!text || busy) return;

    setInput('');
    setMessages((current) => [...current, { role: 'user', text }]);
    setBusy(true);

    try {
      const data = await api.post('/ai/chat', { message: text });
      setMessages((current) => [...current, { role: 'assistant', text: data.answer, source: data.source }]);
    } catch (err) {
      setMessages((current) => [
        ...current,
        { role: 'assistant', text: err.message, source: 'rules', error: true },
      ]);
    } finally {
      setBusy(false);
    }
  };

  const startVoice = () => {
    if (listening) {
      recognitionRef.current?.stop?.();
      setListening(false);
      return;
    }
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!SpeechRecognition) {
      setNotice(t('chat.voiceUnsupported'));
      return;
    }
    const recognition = new SpeechRecognition();
    recognition.lang = lang === 'bn' ? 'bn-BD' : 'en-US';
    recognition.interimResults = false;
    recognition.maxAlternatives = 1;
    recognition.onresult = (event) => {
      const transcript = event.results[0][0].transcript;
      setInput(transcript);
      sendMessage(transcript);
    };
    recognition.onerror = () => setListening(false);
    recognition.onend = () => setListening(false);
    recognitionRef.current = recognition;
    recognition.start();
    setListening(true);
  };

  const quickPrompts = [t('chat.quick1'), t('chat.quick2'), t('chat.quick3'), t('chat.quick4')];

  return (
    <div className="space-y-5">
      <PageHeader
        title={t('chat.title')}
        subtitle={t('chat.subtitle')}
        actions={<span className="badge badge-info"><Sparkles size={11} /> Veltory AI</span>}
      />

      <GlassCard className="flex h-[calc(100vh-210px)] min-h-[520px] flex-col overflow-hidden">
        <div className="flex-1 space-y-4 overflow-y-auto p-4 sm:p-5">
          {messages.length === 0 && (
            <div className="mx-auto max-w-lg py-8 text-center">
              <div className="mx-auto grid h-16 w-16 place-items-center rounded-2xl border border-indigo-400/25 bg-gradient-to-br from-indigo-500/20 to-cyan-400/10 text-indigo-300 shadow-glow">
                <Sparkles size={26} />
              </div>
              <h2 className="mt-4 font-display text-xl font-bold">{t('chat.welcome')}</h2>
              <p className="mx-auto mt-1.5 max-w-sm text-xs leading-relaxed muted">{t('chat.welcomeSub')}</p>

              <div className="mt-5 grid gap-2 sm:grid-cols-2">
                {quickPrompts.map((prompt) => (
                  <button
                    key={prompt}
                    type="button"
                    onClick={() => sendMessage(prompt)}
                    className="rounded-xl border border-white/10 bg-white/[0.03] px-3 py-2.5 text-left text-[11px] leading-relaxed text-slate-300 transition hover:border-indigo-400/35 hover:bg-indigo-500/5"
                  >
                    {prompt}
                  </button>
                ))}
              </div>
            </div>
          )}

          {messages.map((message, index) => (
            <div key={index} className={`flex gap-2.5 ${message.role === 'user' ? 'justify-end' : 'justify-start'}`}>
              {message.role === 'assistant' && (
                <span className="mt-0.5 grid h-8 w-8 shrink-0 place-items-center rounded-lg border border-indigo-400/25 bg-indigo-500/15 text-indigo-300">
                  <Sparkles size={14} />
                </span>
              )}

              <div
                className={`max-w-[85%] rounded-2xl px-4 py-3 text-xs leading-relaxed sm:max-w-[75%] ${
                  message.role === 'user'
                    ? 'bg-gradient-to-br from-indigo-500 to-violet-500 text-white'
                    : message.error
                      ? 'border border-rose-400/25 bg-rose-500/10 text-rose-200'
                      : 'border border-white/10 bg-white/[0.04] text-slate-200'
                }`}
              >
                {message.role === 'assistant' ? <RichText text={message.text} /> : message.text}

                {message.role === 'assistant' && !message.error && (
                  <div className="mt-2.5 flex items-center gap-1.5 border-t border-white/10 pt-2 text-[9px] uppercase tracking-wider muted">
                    <Sparkles size={9} />
                    {message.source === 'openai' ? t('chat.sourceOpenai') : t('chat.sourceRules')}
                  </div>
                )}
              </div>

              {message.role === 'user' && (
                <span className="mt-0.5 grid h-8 w-8 shrink-0 place-items-center rounded-lg border border-white/10 bg-white/[0.06] text-slate-300">
                  <User size={14} />
                </span>
              )}
            </div>
          ))}

          {busy && (
            <div className="flex items-center gap-2.5">
              <span className="grid h-8 w-8 place-items-center rounded-lg border border-indigo-400/25 bg-indigo-500/15 text-indigo-300">
                <Sparkles size={14} />
              </span>
              <div className="flex items-center gap-2 rounded-2xl border border-white/10 bg-white/[0.04] px-4 py-3 text-xs muted">
                <Loader2 size={13} className="animate-spin" /> {t('chat.thinking')}
              </div>
            </div>
          )}

          <div ref={bottomRef} />
        </div>

        {messages.length > 0 && (
          <div className="no-scrollbar flex gap-2 overflow-x-auto border-t border-white/10 px-4 py-2.5">
            {quickPrompts.map((prompt) => (
              <button key={prompt} type="button" onClick={() => sendMessage(prompt)} className="chip whitespace-nowrap">
                {prompt}
              </button>
            ))}
          </div>
        )}

        <form
          className="border-t border-white/10 p-3 sm:p-4"
          onSubmit={(event) => {
            event.preventDefault();
            sendMessage();
          }}
        >
          {notice && (
            <p className="mb-2 rounded-lg border border-amber-400/25 bg-amber-500/10 px-3 py-2 text-[11px] text-amber-200">{notice}</p>
          )}

          <div className="flex items-end gap-2">
            <div className="relative flex-1">
              <textarea
                rows={1}
                className="input max-h-32 min-h-[46px] resize-none py-3 pr-3"
                placeholder={t('chat.placeholder')}
                value={input}
                onChange={(event) => setInput(event.target.value)}
                onKeyDown={(event) => {
                  if (event.key === 'Enter' && !event.shiftKey) {
                    event.preventDefault();
                    sendMessage();
                  }
                }}
              />
            </div>

            <button
              type="button"
              onClick={startVoice}
              className={`grid h-[46px] w-[46px] shrink-0 place-items-center rounded-xl border transition ${
                listening
                  ? 'border-rose-400/40 bg-rose-500/15 text-rose-300'
                  : 'border-white/10 bg-white/[0.04] text-slate-300 hover:bg-white/10'
              }`}
              title={listening ? t('chat.listening') : t('chat.voice')}
            >
              {listening ? <MicOff size={17} /> : <Mic size={17} />}
            </button>

            <button type="submit" className="btn btn-primary h-[46px] px-4" disabled={!input.trim() || busy}>
              <Send size={16} />
              <span className="hidden sm:inline">{t('chat.send')}</span>
            </button>
          </div>

          <p className="mt-2 text-center text-[10px] muted">{t('chat.disclaimer')}</p>
        </form>
      </GlassCard>
    </div>
  );
}
```

## `frontend\src\pages\Activity.jsx`

```jsx
import {
  Activity,
  AlertTriangle,
  Archive,
  ArrowRightLeft,
  ArrowUpFromLine,
  ArrowDownToLine,
  Building2,
  CheckCircle2,
  ClipboardList,
  Database,
  Globe,
  PackageCheck,
  PackagePlus,
  Pencil,
  Plug,
  ReceiptText,
  Send,
  Settings2,
  SlidersHorizontal,
  Truck,
  Undo2,
  UserCog,
  UserMinus,
  UserPlus,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateTime, initials, money } from '../lib/format.js';

const ACTIONS = {
  'sale.created': { label: 'Sale recorded', icon: ReceiptText, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'webhook.sale': { label: 'Online order received', icon: Globe, tone: 'text-cyan-300 bg-cyan-500/10 border-cyan-400/20' },
  'product.created': { label: 'Product added', icon: PackagePlus, tone: 'text-indigo-300 bg-indigo-500/10 border-indigo-400/20' },
  'product.updated': { label: 'Product updated', icon: Pencil, tone: 'text-sky-300 bg-sky-500/10 border-sky-400/20' },
  'product.archived': { label: 'Product archived', icon: Archive, tone: 'text-rose-300 bg-rose-500/10 border-rose-400/20' },
  'stock.in': { label: 'Stock added', icon: ArrowDownToLine, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'stock.out': { label: 'Stock removed', icon: ArrowUpFromLine, tone: 'text-amber-300 bg-amber-500/10 border-amber-400/20' },
  'stock.adjust': { label: 'Stock recounted', icon: SlidersHorizontal, tone: 'text-sky-300 bg-sky-500/10 border-sky-400/20' },
  'stock.damage': { label: 'Damage written off', icon: AlertTriangle, tone: 'text-rose-300 bg-rose-500/10 border-rose-400/20' },
  'stock.return': { label: 'Return accepted', icon: Undo2, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'company.created': { label: 'Workspace created', icon: Building2, tone: 'text-indigo-300 bg-indigo-500/10 border-indigo-400/20' },
  'company.updated': { label: 'Company updated', icon: Settings2, tone: 'text-sky-300 bg-sky-500/10 border-sky-400/20' },
  'staff.created': { label: 'Team member added', icon: UserPlus, tone: 'text-indigo-300 bg-indigo-500/10 border-indigo-400/20' },
  'staff.updated': { label: 'Team member updated', icon: UserCog, tone: 'text-sky-300 bg-sky-500/10 border-sky-400/20' },
  'staff.deactivated': { label: 'Team member deactivated', icon: UserMinus, tone: 'text-rose-300 bg-rose-500/10 border-rose-400/20' },
  'supplier.created': { label: 'Supplier added', icon: Truck, tone: 'text-cyan-300 bg-cyan-500/10 border-cyan-400/20' },
  'transfer.created': { label: 'Transfer created', icon: ArrowRightLeft, tone: 'text-amber-300 bg-amber-500/10 border-amber-400/20' },
  'transfer.completed': { label: 'Transfer completed', icon: CheckCircle2, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'purchase_order.created': { label: 'Purchase order created', icon: ClipboardList, tone: 'text-indigo-300 bg-indigo-500/10 border-indigo-400/20' },
  'purchase_order.received': { label: 'Purchase order received', icon: PackageCheck, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'incident.damage': { label: 'Damage recorded', icon: AlertTriangle, tone: 'text-rose-300 bg-rose-500/10 border-rose-400/20' },
  'incident.return': { label: 'Return recorded', icon: Undo2, tone: 'text-emerald-300 bg-emerald-500/10 border-emerald-400/20' },
  'notification.sent': { label: 'Notification sent', icon: Send, tone: 'text-sky-300 bg-sky-500/10 border-sky-400/20' },
  'integration.created': { label: 'Storefront connected', icon: Plug, tone: 'text-violet-300 bg-violet-500/10 border-violet-400/20' },
  'seed.created': { label: 'Demo data generated', icon: Database, tone: 'text-slate-300 bg-white/5 border-white/10' },
};

function metaSummary(meta = {}, currency = 'BDT') {
  const bits = [];
  if (meta.invoiceNo) bits.push(meta.invoiceNo);
  if (meta.name) bits.push(meta.name);
  if (meta.qty != null) bits.push(`${meta.qty > 0 ? '+' : ''}${meta.qty}`);
  if (meta.delta != null) bits.push(`${meta.delta > 0 ? '+' : ''}${meta.delta}`);
  if (meta.total != null) bits.push(money(meta.total, currency));
  if (meta.channel) bits.push(meta.channel);
  if (meta.role) bits.push(meta.role);
  if (meta.poNo) bits.push(meta.poNo);
  return bits.join(' · ');
}

export default function ActivityPage() {
  const { user } = useAuth();
  const { t } = useI18n();
  const { data, loading, error, reload } = useApi('/ops/activity');
  const currency = user?.currency || 'BDT';

  const items = data?.activity || [];

  return (
    <div className="space-y-5">
      <PageHeader title={t('act.title')} subtitle={t('act.subtitle')} />

      <ErrorNote message={error} onRetry={reload} />

      <GlassCard className="overflow-hidden">
        {loading ? (
          <Loader label={t('common.loading')} />
        ) : items.length === 0 ? (
          <EmptyState icon={Activity} title={t('act.empty')} subtitle={t('act.subtitle')} />
        ) : (
          <div className="relative p-5">
            <div className="absolute bottom-6 left-[38px] top-6 w-px bg-white/10" aria-hidden="true" />
            <div className="space-y-1">
              {items.map((item) => {
                const meta = ACTIONS[item.action] || {
                  label: item.action?.replace(/\./g, ' · '),
                  icon: Activity,
                  tone: 'text-slate-300 bg-white/5 border-white/10',
                };
                const Icon = meta.icon;
                const summary = metaSummary(item.meta, currency);

                return (
                  <div key={item.id} className="relative flex gap-3 rounded-xl px-1 py-2.5 transition hover:bg-white/[0.025]">
                    <span className={`relative z-10 grid h-9 w-9 shrink-0 place-items-center rounded-xl border ${meta.tone}`}>
                      <Icon size={15} />
                    </span>

                    <div className="min-w-0 flex-1 pt-0.5">
                      <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
                        <p className="text-xs font-semibold">{meta.label}</p>
                        {summary && <span className="text-[10px] muted">{summary}</span>}
                      </div>
                      <div className="mt-1 flex flex-wrap items-center gap-1.5 text-[10px] muted">
                        {item.user_name ? (
                          <>
                            <span
                              className="grid h-4 w-4 place-items-center rounded-full text-[7px] font-bold text-white"
                              style={{ background: item.avatar_color || '#6366f1' }}
                            >
                              {initials(item.user_name)}
                            </span>
                            <span>{t('act.by')} {item.user_name}</span>
                          </>
                        ) : (
                          <span>System</span>
                        )}
                        <span className="text-slate-600">·</span>
                        <span>{dateTime(item.created_at)}</span>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        )}
      </GlassCard>
    </div>
  );
}
```

## `frontend\src\pages\Settings.jsx`

```jsx
import { useEffect, useMemo, useState } from 'react';
import {
  Building2,
  Check,
  Copy,
  Globe,
  KeyRound,
  Languages,
  Mail,
  MessageCircle,
  Moon,
  Plug,
  Plus,
  Send,
  Sun,
  Trash2,
  UserPlus,
  Users,
} from 'lucide-react';
import PageHeader from '../components/PageHeader.jsx';
import GlassCard from '../components/GlassCard.jsx';
import Modal from '../components/Modal.jsx';
import Badge from '../components/Badge.jsx';
import EmptyState from '../components/EmptyState.jsx';
import { ErrorNote, Loader } from '../components/Loader.jsx';
import { api } from '../lib/api.js';
import { useApi } from '../lib/useApi.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useTheme } from '../context/ThemeContext.jsx';
import { useI18n } from '../context/I18nContext.jsx';
import { dateTime, initials } from '../lib/format.js';

const EMPTY_STAFF = { name: '', email: '', password: '', role: 'staff', branchId: '' };
const EMPTY_INTEGRATION = { name: '', channel: 'custom' };
const EMPTY_TEST = { channel: 'email', to: '', subject: 'Veltory test', message: 'This is a test notification from Veltory.' };

function CopyField({ label, value }) {
  const { t } = useI18n();
  const [copied, setCopied] = useState(false);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(value);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      /* clipboard unavailable */
    }
  };

  return (
    <div>
      <label className="label">{label}</label>
      <div className="flex gap-2">
        <input readOnly className="input font-mono text-[10px]" value={value} onFocus={(event) => event.target.select()} />
        <button type="button" onClick={copy} className="btn btn-ghost btn-sm shrink-0" title={t('set.copy')}>
          {copied ? <Check size={13} className="text-emerald-300" /> : <Copy size={13} />}
        </button>
      </div>
    </div>
  );
}

export default function Settings() {
  const { user, setUser } = useAuth();
  const { theme, setTheme } = useTheme();
  const { t, lang, setLang } = useI18n();
  const isAdmin = user?.role === 'admin';

  const companyApi = useApi('/company');
  const staffApi = useApi('/company/staff');
  const branchesApi = useApi('/branches');
  const integrationsApi = useApi('/integrations');
  const notificationsApi = useApi('/ops/notifications');

  const company = companyApi.data?.company;
  const staff = staffApi.data?.staff || [];
  const branches = branchesApi.data?.branches || [];
  const integrations = integrationsApi.data?.integrations || [];
  const notifications = notificationsApi.data?.notifications || [];

  const [form, setForm] = useState({ name: '', currency: 'BDT', taxRate: '0', lowStockAlerts: true, weeklyReport: true });
  const [savingCompany, setSavingCompany] = useState(false);

  const [staffOpen, setStaffOpen] = useState(false);
  const [staffForm, setStaffForm] = useState(EMPTY_STAFF);

  const [integrationOpen, setIntegrationOpen] = useState(false);
  const [integrationForm, setIntegrationForm] = useState(EMPTY_INTEGRATION);
  const [createdIntegration, setCreatedIntegration] = useState(null);

  const [testForm, setTestForm] = useState(EMPTY_TEST);
  const [sendingTest, setSendingTest] = useState(false);

  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const settings = useMemo(() => company?.settings || {}, [company]);

  useEffect(() => {
    if (!company) return;
    setForm({
      name: company.name || '',
      currency: company.currency || 'BDT',
      taxRate: String(settings.taxRate ?? 0),
      lowStockAlerts: settings.lowStockAlerts !== false,
      weeklyReport: settings.weeklyReport !== false,
    });
  }, [company, settings]);

  useEffect(() => {
    if (!notice) return undefined;
    const timer = setTimeout(() => setNotice(''), 3200);
    return () => clearTimeout(timer);
  }, [notice]);

  const reloadAll = () => {
    companyApi.reload();
    staffApi.reload();
    integrationsApi.reload();
    notificationsApi.reload();
  };

  const saveCompany = async (event) => {
    event.preventDefault();
    setSavingCompany(true);
    setError('');
    try {
      const data = await api.patch('/company', {
        name: form.name.trim(),
        currency: form.currency.trim().toUpperCase(),
        settings: {
          taxRate: Number(form.taxRate) || 0,
          lowStockAlerts: form.lowStockAlerts,
          weeklyReport: form.weeklyReport,
          language: lang,
        },
      });
      setUser((current) => ({ ...current, companyName: data.company.name, currency: data.company.currency }));
      setNotice(t('common.saved'));
      companyApi.reload();
    } catch (err) {
      setError(err.message);
    } finally {
      setSavingCompany(false);
    }
  };

  const saveStaff = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      await api.post('/company/staff', {
        name: staffForm.name.trim(),
        email: staffForm.email.trim(),
        password: staffForm.password,
        role: staffForm.role,
        branchId: staffForm.branchId || null,
      });
      setStaffOpen(false);
      setStaffForm(EMPTY_STAFF);
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const toggleStaff = async (member) => {
    try {
      await api.patch(`/company/staff/${member.id}`, { isActive: !member.is_active });
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const changeRole = async (member, role) => {
    try {
      await api.patch(`/company/staff/${member.id}`, { role });
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const saveIntegration = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      const data = await api.post('/integrations', {
        name: integrationForm.name.trim(),
        channel: integrationForm.channel,
      });
      setCreatedIntegration(data.integration);
      setIntegrationOpen(false);
      setIntegrationForm(EMPTY_INTEGRATION);
      setNotice(t('set.integrationCreated'));
      reloadAll();
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const toggleIntegration = async (integration) => {
    try {
      await api.patch(`/integrations/${integration.id}`, { isActive: !integration.is_active });
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const removeIntegration = async (integration) => {
    if (!window.confirm(`Remove ${integration.name}?`)) return;
    try {
      await api.del(`/integrations/${integration.id}`);
      setNotice(t('common.saved'));
      reloadAll();
    } catch (err) {
      setNotice(err.message);
    }
  };

  const sendTest = async (event) => {
    event.preventDefault();
    setSendingTest(true);
    setError('');
    try {
      await api.post('/ops/notifications/send', {
        channel: testForm.channel,
        to: testForm.to.trim(),
        subject: testForm.channel === 'email' ? testForm.subject : undefined,
        message: testForm.message.trim(),
      });
      setNotice(t('common.saved'));
      notificationsApi.reload();
    } catch (err) {
      setError(err.message);
    } finally {
      setSendingTest(false);
    }
  };

  if (companyApi.loading && !company) return <Loader label={t('common.loading')} />;

  return (
    <div className="space-y-5">
      <PageHeader title={t('set.title')} subtitle={t('set.subtitle')} />

      <ErrorNote message={error || companyApi.error} onRetry={reloadAll} />

      <div className="grid gap-4 xl:grid-cols-[1.1fr_0.9fr]">
        <GlassCard className="p-5">
          <div className="flex items-center gap-2">
            <Building2 size={15} className="text-indigo-300" />
            <h2 className="section-title">{t('set.companyInfo')}</h2>
          </div>

          <form onSubmit={saveCompany} className="mt-4 space-y-3.5">
            <div>
              <label className="label">{t('set.companyName')}</label>
              <input
                className="input"
                required
                minLength={2}
                disabled={!isAdmin}
                value={form.name}
                onChange={(event) => setForm({ ...form, name: event.target.value })}
              />
            </div>

            <div className="grid gap-3 sm:grid-cols-2">
              <div>
                <label className="label">{t('set.currency')}</label>
                <input
                  className="input font-mono uppercase"
                  maxLength={8}
                  disabled={!isAdmin}
                  value={form.currency}
                  onChange={(event) => setForm({ ...form, currency: event.target.value })}
                />
              </div>
              <div>
                <label className="label">{t('set.taxRate')}</label>
                <input
                  type="number"
                  min="0"
                  max="100"
                  step="0.5"
                  className="input"
                  disabled={!isAdmin}
                  value={form.taxRate}
                  onChange={(event) => setForm({ ...form, taxRate: event.target.value })}
                />
              </div>
            </div>

            <div className="grid gap-2 sm:grid-cols-2">
              <label className="flex items-center gap-2.5 rounded-xl border border-white/10 px-3.5 py-2.5 text-xs">
                <input
                  type="checkbox"
                  className="h-4 w-4 accent-indigo-400"
                  disabled={!isAdmin}
                  checked={form.lowStockAlerts}
                  onChange={(event) => setForm({ ...form, lowStockAlerts: event.target.checked })}
                />
                {t('set.alerts')}
              </label>
              <label className="flex items-center gap-2.5 rounded-xl border border-white/10 px-3.5 py-2.5 text-xs">
                <input
                  type="checkbox"
                  className="h-4 w-4 accent-indigo-400"
                  disabled={!isAdmin}
                  checked={form.weeklyReport}
                  onChange={(event) => setForm({ ...form, weeklyReport: event.target.checked })}
                />
                {t('set.weekly')}
              </label>
            </div>

            <div className="flex flex-wrap items-center justify-between gap-3 border-t border-white/10 pt-3">
              <div className="flex flex-wrap items-center gap-1.5">
                <button type="button" onClick={() => setLang('en')} className={`chip ${lang === 'en' ? 'chip-active' : ''}`}>
                  <Languages size={12} /> {t('set.english')}
                </button>
                <button type="button" onClick={() => setLang('bn')} className={`chip ${lang === 'bn' ? 'chip-active' : ''}`}>
                  <Languages size={12} /> {t('set.bangla')}
                </button>
                <button type="button" onClick={() => setTheme('dark')} className={`chip ${theme === 'dark' ? 'chip-active' : ''}`}>
                  <Moon size={12} /> {t('set.dark')}
                </button>
                <button type="button" onClick={() => setTheme('light')} className={`chip ${theme === 'light' ? 'chip-active' : ''}`}>
                  <Sun size={12} /> {t('set.light')}
                </button>
              </div>

              {isAdmin && (
                <button type="submit" className="btn btn-primary btn-sm" disabled={savingCompany}>
                  {savingCompany ? t('common.saving') : t('set.save')}
                </button>
              )}
            </div>
          </form>
        </GlassCard>

        <GlassCard className="overflow-hidden">
          <div className="flex items-center justify-between gap-2 px-5 pt-5">
            <div className="flex items-center gap-2">
              <Users size={15} className="text-cyan-300" />
              <div>
                <h2 className="section-title">{t('set.staff')}</h2>
                <p className="mt-0.5 text-[10px] muted">{t('set.staffSub')}</p>
              </div>
            </div>
            {isAdmin && (
              <button
                type="button"
                onClick={() => { setStaffForm(EMPTY_STAFF); setStaffOpen(true); }}
                className="btn btn-ghost btn-sm"
              >
                <UserPlus size={13} /> {t('set.addStaff')}
              </button>
            )}
          </div>

          {staffApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : (
            <div className="mt-3 divide-y divide-white/5">
              {staff.map((member) => (
                <div key={member.id} className="flex flex-wrap items-center gap-3 px-5 py-3">
                  <span
                    className="grid h-8 w-8 shrink-0 place-items-center rounded-full text-[10px] font-bold text-white"
                    style={{ background: member.avatar_color || '#6366f1' }}
                  >
                    {initials(member.name)}
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-xs font-semibold">{member.name}</p>
                    <p className="truncate text-[10px] muted">
                      {member.email}{member.branch_name ? ` · ${member.branch_name}` : ''}
                    </p>
                  </div>

                  {isAdmin && member.id !== user?.id ? (
                    <select
                      className="input w-auto py-1 text-[11px]"
                      value={member.role}
                      onChange={(event) => changeRole(member, event.target.value)}
                    >
                      <option value="admin">{t('set.admin')}</option>
                      <option value="staff">{t('set.staffRole')}</option>
                    </select>
                  ) : (
                    <Badge tone={member.role === 'admin' ? 'info' : 'ok'}>{member.role}</Badge>
                  )}

                  <Badge tone={member.is_active ? 'ok' : 'danger'}>
                    {member.is_active ? t('set.active') : t('set.inactive')}
                  </Badge>

                  {isAdmin && member.id !== user?.id && (
                    <button
                      type="button"
                      onClick={() => toggleStaff(member)}
                      className="text-[10px] font-semibold text-rose-300 hover:text-rose-200"
                    >
                      {member.is_active ? t('set.remove') : t('set.active')}
                    </button>
                  )}
                </div>
              ))}
            </div>
          )}
        </GlassCard>
      </div>

      <GlassCard className="p-5">
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div className="flex items-center gap-2">
            <Plug size={15} className="text-violet-300" />
            <div>
              <h2 className="section-title">{t('set.integrationTitle')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('set.integrationSub')}</p>
            </div>
          </div>
          {isAdmin && (
            <button
              type="button"
              onClick={() => { setIntegrationForm(EMPTY_INTEGRATION); setIntegrationOpen(true); }}
              className="btn btn-ghost btn-sm"
            >
              <Plus size={13} /> {t('set.addIntegration')}
            </button>
          )}
        </div>

        {integrations.length === 0 ? (
          <EmptyState icon={Globe} title={t('set.noIntegrations')} subtitle={t('set.integrationHint')} />
        ) : (
          <div className="mt-4 space-y-3">
            {integrations.map((integration) => (
              <div key={integration.id} className="rounded-xl border border-white/10 bg-white/[0.03] p-4">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="grid h-8 w-8 place-items-center rounded-lg border border-violet-400/25 bg-violet-500/10 text-violet-300">
                    <Globe size={14} />
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-xs font-semibold">{integration.name}</p>
                    <p className="text-[10px] capitalize muted">
                      {integration.channel}
                      {integration.last_sync_at ? ` · synced ${dateTime(integration.last_sync_at)}` : ''}
                    </p>
                  </div>
                  <Badge tone={integration.is_active ? 'ok' : 'danger'}>
                    {integration.is_active ? t('set.activeToggle') : t('set.inactive')}
                  </Badge>
                  {isAdmin && (
                    <>
                      <button type="button" onClick={() => toggleIntegration(integration)} className="btn btn-ghost btn-sm">
                        {integration.is_active ? t('set.inactive') : t('set.activeToggle')}
                      </button>
                      <button
                        type="button"
                        onClick={() => removeIntegration(integration)}
                        className="grid h-8 w-8 place-items-center rounded-lg border border-rose-400/20 text-rose-300 hover:bg-rose-500/10"
                        title={t('common.delete')}
                      >
                        <Trash2 size={13} />
                      </button>
                    </>
                  )}
                </div>

                <div className="mt-3 grid gap-2.5 sm:grid-cols-2">
                  <CopyField label={t('set.webhook')} value={integration.webhook_url} />
                  <CopyField label={t('set.apiKey')} value={integration.api_key} />
                </div>
              </div>
            ))}
          </div>
        )}

        <p className="mt-3 flex items-start gap-1.5 text-[10px] leading-relaxed muted">
          <KeyRound size={11} className="mt-0.5 shrink-0" /> {t('set.integrationHint')}
        </p>
      </GlassCard>

      <div className="grid gap-4 xl:grid-cols-2">
        <GlassCard className="p-5">
          <div className="flex items-center gap-2">
            <Send size={15} className="text-cyan-300" />
            <div>
              <h2 className="section-title">{t('set.testTitle')}</h2>
              <p className="mt-0.5 text-[11px] muted">{t('set.testSub')}</p>
            </div>
          </div>

          <form onSubmit={sendTest} className="mt-4 space-y-3">
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => setTestForm({ ...testForm, channel: 'email' })}
                className={`rounded-lg border px-2 py-2 text-[11px] font-semibold transition ${
                  testForm.channel === 'email'
                    ? 'border-indigo-400/50 bg-indigo-500/15 text-indigo-200'
                    : 'border-white/10 text-slate-400 hover:bg-white/5'
                }`}
              >
                <Mail size={12} className="mr-1 inline" /> {t('set.channelEmail')}
              </button>
              <button
                type="button"
                onClick={() => setTestForm({ ...testForm, channel: 'whatsapp' })}
                className={`rounded-lg border px-2 py-2 text-[11px] font-semibold transition ${
                  testForm.channel === 'whatsapp'
                    ? 'border-emerald-400/50 bg-emerald-500/15 text-emerald-200'
                    : 'border-white/10 text-slate-400 hover:bg-white/5'
                }`}
              >
                <MessageCircle size={12} className="mr-1 inline" /> {t('set.channelWhatsapp')}
              </button>
            </div>

            <div>
              <label className="label">{t('set.recipient')}</label>
              <input
                required
                className="input"
                placeholder={testForm.channel === 'email' ? 'owner@shop.com' : '+8801700000000'}
                value={testForm.to}
                onChange={(event) => setTestForm({ ...testForm, to: event.target.value })}
              />
            </div>

            {testForm.channel === 'email' && (
              <div>
                <label className="label">{t('set.message')} · subject</label>
                <input
                  className="input"
                  value={testForm.subject}
                  onChange={(event) => setTestForm({ ...testForm, subject: event.target.value })}
                />
              </div>
            )}

            <div>
              <label className="label">{t('set.message')}</label>
              <textarea
                rows={3}
                required
                className="input resize-none"
                value={testForm.message}
                onChange={(event) => setTestForm({ ...testForm, message: event.target.value })}
              />
            </div>

            <button type="submit" className="btn btn-primary w-full" disabled={sendingTest || !isAdmin}>
              {sendingTest ? t('common.saving') : t('set.sendTest')}
            </button>
          </form>
        </GlassCard>

        <GlassCard className="overflow-hidden">
          <div className="px-5 pt-5">
            <h2 className="section-title">{t('set.outbox')}</h2>
          </div>

          {notificationsApi.loading ? (
            <Loader label={t('common.loading')} />
          ) : notifications.length === 0 ? (
            <EmptyState icon={Mail} title={t('set.noOutbox')} subtitle={t('set.testSub')} />
          ) : (
            <div className="mt-3 divide-y divide-white/5">
              {notifications.slice(0, 8).map((item) => (
                <div key={item.id} className="flex items-start gap-3 px-5 py-3">
                  <span className="mt-0.5 grid h-7 w-7 shrink-0 place-items-center rounded-lg border border-white/10 bg-white/[0.04] text-slate-300">
                    {item.channel === 'whatsapp' ? <MessageCircle size={13} /> : <Mail size={13} />}
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-[11px] font-semibold">{item.recipient}</p>
                    <p className="line-clamp-2 text-[10px] leading-relaxed muted">{item.body}</p>
                    <p className="mt-0.5 text-[9px] uppercase tracking-wider muted">{dateTime(item.created_at)}</p>
                  </div>
                  <Badge tone={item.status === 'sent' ? 'ok' : item.status === 'failed' ? 'danger' : 'warn'}>
                    {t(`status.${item.status}`) === `status.${item.status}` ? item.status : t(`status.${item.status}`)}
                  </Badge>
                </div>
              ))}
            </div>
          )}
        </GlassCard>
      </div>

      <Modal open={staffOpen} onClose={() => setStaffOpen(false)} title={t('set.newStaff')} subtitle={t('set.staffSub')}>
        <form onSubmit={saveStaff} className="space-y-4">
          {error && <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{error}</p>}

          <div>
            <label className="label">{t('common.name')}</label>
            <input required minLength={2} className="input" value={staffForm.name} onChange={(event) => setStaffForm({ ...staffForm, name: event.target.value })} />
          </div>

          <div>
            <label className="label">{t('common.email')}</label>
            <input required type="email" className="input" value={staffForm.email} onChange={(event) => setStaffForm({ ...staffForm, email: event.target.value })} />
          </div>

          <div>
            <label className="label">{t('set.password')}</label>
            <input required minLength={8} type="text" className="input font-mono" value={staffForm.password} onChange={(event) => setStaffForm({ ...staffForm, password: event.target.value })} />
          </div>

          <div className="grid gap-3 sm:grid-cols-2">
            <div>
              <label className="label">{t('set.role')}</label>
              <select className="input" value={staffForm.role} onChange={(event) => setStaffForm({ ...staffForm, role: event.target.value })}>
                <option value="staff">{t('set.staffRole')}</option>
                <option value="admin">{t('set.admin')}</option>
              </select>
            </div>
            <div>
              <label className="label">{t('set.branch')} <span className="normal-case">({t('set.branchOptional')})</span></label>
              <select className="input" value={staffForm.branchId} onChange={(event) => setStaffForm({ ...staffForm, branchId: event.target.value })}>
                <option value="">{t('common.none')}</option>
                {branches.map((branch) => (
                  <option key={branch.id} value={branch.id}>{branch.name}</option>
                ))}
              </select>
            </div>
          </div>

          <div className="flex justify-end gap-2">
            <button type="button" className="btn btn-ghost" onClick={() => setStaffOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={busy}>{busy ? t('common.saving') : t('common.save')}</button>
          </div>
        </form>
      </Modal>

      <Modal open={integrationOpen} onClose={() => setIntegrationOpen(false)} title={t('set.addIntegration')} subtitle={t('set.integrationSub')}>
        <form onSubmit={saveIntegration} className="space-y-4">
          {error && <p className="rounded-xl border border-rose-400/25 bg-rose-500/10 px-3 py-2 text-xs text-rose-200">{error}</p>}

          <div>
            <label className="label">{t('common.name')}</label>
            <input required minLength={2} className="input" placeholder="My Shopify store" value={integrationForm.name} onChange={(event) => setIntegrationForm({ ...integrationForm, name: event.target.value })} />
          </div>

          <div>
            <label className="label">{t('set.channel')}</label>
            <select className="input" value={integrationForm.channel} onChange={(event) => setIntegrationForm({ ...integrationForm, channel: event.target.value })}>
              <option value="custom">Custom storefront</option>
              <option value="shopify">Shopify</option>
              <option value="woocommerce">WooCommerce</option>
            </select>
          </div>

          <div className="flex justify-end gap-2">
            <button type="button" className="btn btn-ghost" onClick={() => setIntegrationOpen(false)}>{t('common.cancel')}</button>
            <button type="submit" className="btn btn-primary" disabled={busy}>{busy ? t('common.saving') : t('common.save')}</button>
          </div>
        </form>
      </Modal>

      <Modal
        open={Boolean(createdIntegration)}
        onClose={() => setCreatedIntegration(null)}
        title={t('set.integrationCreated')}
        subtitle={t('set.integrationHint')}
      >
        {createdIntegration && (
          <div className="space-y-3">
            <CopyField label={t('set.webhook')} value={createdIntegration.webhook_url} />
            <CopyField label={t('set.apiKey')} value={createdIntegration.api_key} />
            <button type="button" onClick={() => setCreatedIntegration(null)} className="btn btn-primary w-full">
              {t('common.close')}
            </button>
          </div>
        )}
      </Modal>

      {notice && (
        <div className="card fixed bottom-5 right-5 z-[90] max-w-sm px-4 py-3 text-xs animate-fade-up">{notice}</div>
      )}
    </div>
  );
}
```

