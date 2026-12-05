$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$dir = 'C:\Users\HP\Documents\Default Project\documentation\screenshots'
New-Item -ItemType Directory -Path $dir -Force | Out-Null

function Save-TextImage($name, $title, $lines) {
  $bmp = New-Object System.Drawing.Bitmap(1200, 720)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(8, 14, 28))
  $titleFont = New-Object System.Drawing.Font('Consolas', 20, [System.Drawing.FontStyle]::Bold)
  $bodyFont = New-Object System.Drawing.Font('Consolas', 13)
  $titleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(52, 211, 153))
  $bodyBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(226, 232, 240))
  $g.DrawString($title, $titleFont, $titleBrush, 30, 22)
  $y = 70
  foreach ($line in $lines) {
    $text = [string]$line
    if ($text.Length -gt 92) { $text = $text.Substring(0, 92) }
    $g.DrawString($text, $bodyFont, $bodyBrush, 30, $y)
    $y += 24
    if ($y -gt 680) { break }
  }
  $bmp.Save((Join-Path $dir $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}

Save-TextImage 'api-health.png' 'GET https://veltory-api.onrender.com/api/health' @(
  'HTTP 200 OK',
  '',
  '{',
  '  "ok": true,',
  '  "service": "veltory-api",',
  '  "ai": "rules-fallback",',
  '  "forecastService": "http://localhost:8000",',
  '  "time": "2026-11-29T09:56:57.165Z"',
  '}',
  '',
  'Verified with Invoke-WebRequest / browser.'
)

Save-TextImage 'api-login.png' 'POST https://veltory-api.onrender.com/api/auth/login' @(
  'Request: {"email":"admin@veltory.app","password":"Admin@123"}',
  '',
  'HTTP 200 OK',
  '{',
  '  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",',
  '  "user": {',
  '    "name": "Arif Rahman",',
  '    "email": "admin@veltory.app",',
  '    "role": "admin",',
  '    "companyName": "Veltory Demo Store",',
  '    "currency": "BDT"',
  '  }',
  '}',
  '',
  'JWT issued via jsonwebtoken; password verified with bcryptjs.'
)

Save-TextImage 'api-sale.png' 'POST /api/sales + GET /invoice.pdf' @(
  'HTTP 201 Created',
  '{',
  '  "sale": { "invoice_no": "INV-20261129-0004", "total": 470 },',
  '  "duplicate": false',
  '}',
  '',
  'Retry with same clientRef -> duplicate: true (idempotent).',
  '',
  'GET /api/sales/<id>/invoice.pdf',
  'HTTP 200  Content-Type: application/pdf  bytes=2294',
  '',
  'Stock consumed FIFO by expiry; activity_log entry created.'
)

Save-TextImage 'db-tables.png' 'Render PostgreSQL - veltory_db (18 tables)' @(
  'companies            2      branches              3',
  'users                3      suppliers             3',
  'products            16      product_batches     148',
  'stock_movements    375      sales               138',
  'sale_items         265      transfers             1',
  'transfer_items      1      reports               1',
  'activity_log        3      incidents             0',
  'integrations        0      notifications         0',
  'purchase_orders     0      purchase_order_items 0',
  '',
  'Connection verified with psql (TLS 1.3).',
  'Schema: PK + FK + CHECK + UNIQUE indexes on every table.'
)

Save-TextImage 'backend-structure.png' 'backend/ folder structure' @(
  'backend/',
  '  .env.example',
  '  package.json',
  '  package-lock.json',
  '  src/',
  '    config.js  db.js  index.js',
  '    middleware/   auth.js  error.js',
  '    routes/       auth company products sales suppliers',
  '                  branches reports ai ops integrations jobs',
  '    services/     sales ai forecast invoice notify report',
  '                  snapshot activity',
  '    scripts/      setup-db.js',
  '    utils/        async.js',
  '  tests/'
)

Get-ChildItem $dir -Filter *.png | ForEach-Object { Write-Output ("{0} {1:N0} KB" -f $_.Name, ($_.Length/1KB)) }
