$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = 'C:\Users\HP\Documents\Default Project\documentation'
$shots = Join-Path $root 'screenshots'
$font = 'Times New Roman'

function Esc([string]$s) {
  return $s.Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;')
}
function RPr([int]$size, [bool]$bold) {
  $b = ''
  if ($bold) { $b = '<w:b/>' }
  return '<w:rPr><w:rFonts w:ascii="' + $font + '" w:hAnsi="' + $font + '" w:cs="' + $font + '"/>' + $b + '<w:sz w:val="' + $size + '"/><w:szCs w:val="' + $size + '"/></w:rPr>'
}
function Para([string]$text, [int]$size = 22, [bool]$bold = $false) {
  return '<w:p><w:r>' + (RPr $size $bold) + '<w:t xml:space="preserve">' + (Esc $text) + '</w:t></w:r></w:p>'
}
function Heading([string]$text) {
  return Para $text 28 $true
}
function Bullet([string]$text) {
  return '<w:p><w:r>' + (RPr 20 $false) + '<w:t xml:space="preserve">-  ' + (Esc $text) + '</w:t></w:r></w:p>'
}
function TableXml([array]$rows) {
  $x = '<w:tbl><w:tblPr><w:tblBorders><w:top w:val="single" w:sz="4" w:color="BBBBBB"/><w:left w:val="single" w:sz="4" w:color="BBBBBB"/><w:bottom w:val="single" w:sz="4" w:color="BBBBBB"/><w:right w:val="single" w:sz="4" w:color="BBBBBB"/><w:insideH w:val="single" w:sz="4" w:color="DDDDDD"/><w:insideV w:val="single" w:sz="4" w:color="DDDDDD"/></w:tblBorders></w:tblPr>'
  foreach ($r in $rows) {
    $x += '<w:tr>'
    foreach ($cell in $r) {
      $x += '<w:tc><w:tcPr><w:tcW w:w="' + $cell[1] + '" w:type="dxa"/></w:tcPr><w:p><w:r>' + (RPr 18 $false) + '<w:t xml:space="preserve">' + (Esc $cell[0]) + '</w:t></w:r></w:p></w:tc>'
    }
    $x += '</w:tr>'
  }
  return $x + '</w:tbl>'
}
function ImageXml([int]$id, [string]$name) {
  $cx = 5715000
  $cy = 3429000
  return '<w:p><w:r>' + (RPr 18 $false) +
    '<w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="' + $cx + '" cy="' + $cy + '"/><wp:docPr id="' + $id + '" name="' + $name + '"/>' +
    '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">' +
    '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="0" name="' + $name + '"/><pic:cNvPicPr/></pic:nvPicPr>' +
    '<pic:blipFill><a:blip r:embed="rId' + $id + '"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>' +
    '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="' + $cx + '" cy="' + $cy + '"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>' +
    '</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'
}
function BuildDocx([string]$fileName, [string]$body, [array]$images) {
  $rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
  $rid = 1
  foreach ($im in $images) { $rels += '<Relationship Id="rId' + $rid + '" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/' + $im + '"/>'; $rid++ }
  $rels += '</Relationships>'

  $document = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
    '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><w:body>' + $body +
    '<w:sectPr><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1000" w:right="1000" w:bottom="1000" w:left="1000" w:header="500" w:footer="500" w:gutter="0"/></w:sectPr></w:body></w:document>'

  $styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="' + $font + '" w:hAnsi="' + $font + '" w:cs="' + $font + '"/><w:sz w:val="22"/></w:rPr></w:rPrDefault></w:docDefaults><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style></w:styles>'

  $ct = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'

  $rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>'
  $core = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>Veltory documentation</dc:title><dc:creator>CSE4104-7B-T05</dc:creator></cp:coreProperties>'

  $path = Join-Path $root $fileName
  if (Test-Path $path) { Remove-Item $path -Force }
  $z = [System.IO.Compression.ZipFile]::Open($path, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    $entries = @{
      '[Content_Types].xml' = $ct
      '_rels/.rels' = $rootRels
      'docProps/core.xml' = $core
      'word/document.xml' = $document
      'word/styles.xml' = $styles
      'word/_rels/document.xml.rels' = $rels
    }
    foreach ($k in $entries.Keys) {
      $e = $z.CreateEntry($k, [System.IO.Compression.CompressionLevel]::Optimal)
      $w = New-Object System.IO.StreamWriter($e.Open(), (New-Object System.Text.UTF8Encoding($false)))
      $w.Write($entries[$k]); $w.Dispose()
    }
    foreach ($im in $images) {
      $e = $z.CreateEntry('word/media/' + $im, [System.IO.Compression.CompressionLevel]::Optimal)
      $s = $e.Open(); $b = [System.IO.File]::ReadAllBytes((Join-Path $shots $im)); $s.Write($b,0,$b.Length); $s.Dispose()
    }
  } finally { $z.Dispose() }
  Write-Output ("created {0} ({1:N0} KB)" -f $fileName, ((Get-Item $path).Length/1KB))
}

# ---------- Document 1: Backend Progress Report ----------
$b = New-Object System.Text.StringBuilder
[void]$b.AppendLine((Para 'CSE4104-7B-T05 - Backend Progress Report' 32 $true))
[void]$b.AppendLine((Para 'Week 06 - Backend Development & Database Implementation' 22 $false))
[void]$b.AppendLine((Para 'Project: Veltory - AI Inventory, POS and Sales Forecasting System' 22 $false))
[void]$b.AppendLine((Para ''))
[void]$b.AppendLine((Heading '1. Project Title'))
[void]$b.AppendLine((Para 'Veltory - AI Inventory, POS and Sales Forecasting System. An AI-powered inventory management web application for shops, showrooms and small companies.'))
[void]$b.AppendLine((Heading '2. Team Information'))
[void]$b.AppendLine((TableXml @(
  @(@('Team Leader: Nishan Sami (11230321272) - Database', 4500)),
  @(@('Member: Fahima Sultana Sakiya (11230321254) - Frontend', 4500)),
  @(@('Member: Sathi Bayragi (11230321303) - Backend', 4500)),
  @(@('Member: Avishek Banerjee Joy (11230321263) - AI', 4500))
)))
[void]$b.AppendLine((Heading '3. Backend Technology Stack'))
[void]$b.AppendLine((TableXml @(
  @(@('Frontend', 2200), @('React.js, Tailwind CSS, Recharts, Vite', 4500)),
  @(@('Backend', 2200), @('Node.js, Express.js, JWT, bcryptjs, Zod, PDFKit', 4500)),
  @(@('Database', 2200), @('PostgreSQL 18 (Render), pgcrypto', 4500)),
  @(@('Forecasting', 2200), @('Python, FastAPI, pandas, statsmodels (Holt-Winters)', 4500)),
  @(@('AI', 2200), @('OpenAI API with rule-based fallback', 4500)),
  @(@('Tools', 2200), @('GitHub, API testing, Draw.io, Vercel, Render', 4500))
)))
[void]$b.AppendLine((Heading '4. Database Design Summary'))
[void]$b.AppendLine((Para 'Multi-tenant schema with 18 tables. Every business table carries company_id. UUID primary keys, foreign keys, CHECK constraints and UNIQUE indexes. products.stock_qty is company-wide stock; product_batches holds per-branch expiry stock. Sales consume batches FIFO by expiry and write a stock_movements ledger row.'))
[void]$b.AppendLine((Para 'Live data: 16 products, 148 batches, 138 sales, 265 sale items, 375 stock movements, 3 users, 2 companies, 3 suppliers.'))
[void]$b.AppendLine((Heading '5. Implemented APIs'))
[void]$b.AppendLine((Para 'Base URL: https://veltory-api.onrender.com/api  |  Protected routes use Authorization: Bearer <JWT>'))
[void]$b.AppendLine((Bullet 'AUTH: POST /auth/register, /auth/login, /auth/facebook, /auth/password; GET /auth/me'))
[void]$b.AppendLine((Bullet 'COMPANY: GET/PATCH /company; GET/POST/PATCH/DELETE /company/staff'))
[void]$b.AppendLine((Bullet 'PRODUCTS: GET/POST/PATCH/DELETE /products; /meta; /barcode/:code; POST /:id/adjust'))
[void]$b.AppendLine((Bullet 'SALES: POST /sales; GET /sales; GET /sales/:id; GET /sales/:id/invoice.pdf'))
[void]$b.AppendLine((Bullet 'SUPPLIERS: GET/POST /suppliers; reorder/suggestions; purchase-orders/*'))
[void]$b.AppendLine((Bullet 'BRANCHES: GET/POST /branches; GET/POST /transfers; PATCH /transfers/:id/*'))
[void]$b.AppendLine((Bullet 'REPORTS: GET /reports/dashboard, /profit, /dead-stock, /expiring, /weekly, /export'))
[void]$b.AppendLine((Bullet 'AI: POST /ai/chat; GET /ai/insights; GET /ai/forecast/:productId'))
[void]$b.AppendLine((Bullet 'OPS: GET /ops/activity; GET/POST /ops/incidents; GET/POST /ops/notifications'))
[void]$b.AppendLine((Bullet 'INTEGRATIONS: GET/POST /integrations; POST /webhooks/orders/:apiKey'))
[void]$b.AppendLine((Bullet 'JOBS: POST /jobs/weekly-report with x-job-secret header'))
[void]$b.AppendLine((Heading '6. Authentication Workflow'))
[void]$b.AppendLine((Bullet 'Registration creates company, admin and default branch in one transaction.'))
[void]$b.AppendLine((Bullet 'Password hashed with bcryptjs; plaintext never stored.'))
[void]$b.AppendLine((Bullet 'Login returns signed JWT with user id, company id and role.'))
[void]$b.AppendLine((Bullet 'auth middleware verifies token; adminOnly enforces role-based access.'))
[void]$b.AppendLine((Bullet 'Every query is scoped to the JWT company id - tenant isolation.'))
[void]$b.AppendLine((Heading '7. Current Development Progress'))
[void]$b.AppendLine((TableXml @(
  @(@('Week 1', 2200), @('Repo, database schema, login - Done', 4500)),
  @(@('Week 2', 2200), @('Products, sales, stock update - Done', 4500)),
  @(@('Week 3', 2200), @('Dashboard and charts - Done', 4500)),
  @(@('Week 4', 2200), @('Forecasting and AI assistant - Done', 4500)),
  @(@('Week 5', 2200), @('Testing and fixes - Done', 4500)),
  @(@('Week 6', 2200), @('Deployment, documents, presentation - In progress', 4500))
)))
[void]$b.AppendLine((Para 'Live frontend: https://veltory.vercel.app'))
[void]$b.AppendLine((Para 'Live API: https://veltory-api.onrender.com/api'))
[void]$b.AppendLine((Heading '8. Screenshots of API Testing'))
$imgs = @('api-health.png','api-login.png','api-sale.png','db-tables.png','backend-structure.png')
$id = 1
foreach ($im in $imgs) { if (Test-Path (Join-Path $shots $im)) { [void]$b.AppendLine((Para $im 18 $true)); [void]$b.AppendLine((ImageXml $id $im)); $id++ } }
[void]$b.AppendLine((Heading '9. GitHub Repository Link'))
[void]$b.AppendLine((Para 'Project: https://github.com/nishansami32-ux/Project'))
[void]$b.AppendLine((Para 'Course repo: https://github.com/nishansami32-ux/CSE-4104-7B-T05-AI-Inventory-and-Sales-Forecasting-System'))
[void]$b.AppendLine((Para 'Workflow: feature -> develop -> main via pull request.'))
BuildDocx 'CSE4104-7B-T05_BackendProgress.docx' $b.ToString() $imgs

# ---------- Document 2: Database Design ----------
$d = New-Object System.Text.StringBuilder
[void]$d.AppendLine((Para 'CSE4104-7B-T05 - Database Design' 32 $true))
[void]$d.AppendLine((Para 'Veltory - AI Inventory System | PostgreSQL 18 | 18 tables | Multi-tenant' 22 $false))
[void]$d.AppendLine((Heading 'Design Overview'))
[void]$d.AppendLine((Bullet 'Every business table has company_id referencing companies(id) ON DELETE CASCADE.'))
[void]$d.AppendLine((Bullet 'UUID primary keys via gen_random_uuid(); pgcrypto provides crypt() for passwords.'))
[void]$d.AppendLine((Bullet 'products.stock_qty = company-wide stock; product_batches = per-branch expiry stock.'))
[void]$d.AppendLine((Bullet 'Sales consume batches FIFO by expiry and write stock_movements ledger rows.'))
[void]$d.AppendLine((Bullet 'CHECK constraints restrict role, status, channel and movement type.'))
[void]$d.AppendLine((Bullet 'UNIQUE indexes: email, (company_id, sku), (company_id, invoice_no), client_ref.'))
[void]$d.AppendLine((Heading 'Entity Relationship Diagram (core entities)'))
[void]$d.AppendLine((TableXml @(
  @(@('companies', 2400), @('id PK, name, company_code UQ, currency', 5000)),
  @(@('branches', 2400), @('id PK, company_id FK, name, is_default', 5000)),
  @(@('users', 2400), @('id PK, company_id FK, email UQ, role admin|staff', 5000)),
  @(@('suppliers', 2400), @('id PK, company_id FK, name, lead_time_days', 5000)),
  @(@('products', 2400), @('id PK, company_id FK, supplier_id FK, sku UQ, prices, stock_qty', 5000)),
  @(@('product_batches', 2400), @('id PK, product_id FK, branch_id FK, quantity, expiry_date', 5000)),
  @(@('stock_movements', 2400), @('id PK, product_id FK, type, qty, created_at', 5000)),
  @(@('sales', 2400), @('id PK, company_id FK, invoice_no UQ, client_ref UQ, total', 5000)),
  @(@('sale_items', 2400), @('id PK, sale_id FK, product_id FK, qty, unit_price, line_total', 5000)),
  @(@('purchase_orders', 2400), @('id PK, supplier_id FK, po_no UQ, status, total', 5000)),
  @(@('transfers', 2400), @('id PK, from/to branch, status', 5000)),
  @(@('incidents', 2400), @('id PK, product_id FK, type damage|return, qty', 5000)),
  @(@('notifications', 2400), @('company_id FK, channel, recipient, subject, body', 5000)),
  @(@('reports', 2400), @('company_id FK, payload jsonb, period_start/end', 5000)),
  @(@('activity_log', 2400), @('company_id FK, action, entity, meta jsonb', 5000))
)))
[void]$d.AppendLine((Heading 'Key Relationships'))
[void]$d.AppendLine((Bullet 'companies 1:N branches / users / products / suppliers / sales / reports / activity_log'))
[void]$d.AppendLine((Bullet 'suppliers 1:N products 1:N product_batches'))
[void]$d.AppendLine((Bullet 'products 1:N batches / stock_movements / sale_items / transfer_items'))
[void]$d.AppendLine((Bullet 'sales 1:N sale_items; transfers 1:N transfer_items; purchase_orders 1:N items'))
[void]$d.AppendLine((Heading 'Demo Seed Data'))
[void]$d.AppendLine((Para 'seed.sql creates 2 branches, 3 suppliers, 16 products, 70 days of sales, expiry batches, low-stock and dead-stock items, and one pending transfer.'))
[void]$d.AppendLine((Para 'Schema: github.com/nishansami32-ux/Project/tree/main/db'))
BuildDocx 'CSE4104-7B-T05_DatabaseDesign.docx' $d.ToString() @()
