import fs from 'node:fs';
import path from 'node:path';

const out = 'C:/Users/HP/Documents/Default Project/documentation';
const BASE = '{{baseUrl}}';

const req = (name, method, pathname, body = null, auth = true, events = []) => {
  const item = {
    name,
    request: {
      method,
      header: body ? [{ key: 'Content-Type', value: 'application/json' }] : [],
      url: { raw: BASE + pathname, host: [BASE] },
    },
  };
  if (!auth) item.request.auth = { type: 'noauth' };
  if (body) item.request.body = { mode: 'raw', raw: JSON.stringify(body, null, 2), options: { raw: { language: 'json' } } };
  if (events.length) item.event = events;
  return item;
};

const loginTest = [{
  listen: 'test',
  script: {
    type: 'text/javascript',
    exec: [
      'if (pm.response.code === 200) {',
      "  pm.collectionVariables.set('token', pm.response.json().token);",
      '  console.log("JWT saved to collection variable token");',
      '}',
    ],
  },
}];

const group = (name, items) => ({ name, item: items });

const collection = {
  info: {
    name: 'Veltory API - CSE4104-7B-T05',
    description: 'Veltory AI Inventory API. Set baseUrl, apiKey, productId and saleId variables. Run Login first - it stores the JWT in the token variable.',
    schema: 'https://schema.getpostman.com/json/collection/v2.1.0/collection.json',
  },
  auth: { type: 'bearer', bearer: [{ key: 'token', value: '{{token}}', type: 'string' }] },
  variable: [
    { key: 'baseUrl', value: 'https://veltory-api.onrender.com/api' },
    { key: 'token', value: '' },
    { key: 'apiKey', value: '' },
    { key: 'productId', value: '' },
    { key: 'saleId', value: '' },
    { key: 'branchId', value: '' },
  ],
  item: [
    group('1. Authentication', [
      req('Register company + admin', 'POST', '/auth/register', {
        companyName: 'Test Shop', companyCode: 'TEST-SHOP', name: 'Owner Name', email: 'owner@testshop.example', password: 'Owner@123', currency: 'BDT',
      }, false),
      req('Login (saves JWT)', 'POST', '/auth/login', { email: 'admin@veltory.app', password: 'Admin@123' }, false, loginTest),
      req('Facebook login', 'POST', '/auth/facebook', { accessToken: '<facebook-token>' }, false),
      req('My account (GET /me)', 'GET', '/auth/me'),
      req('Profile (GET /profile)', 'GET', '/auth/profile'),
      req('Update profile (PUT /profile)', 'PUT', '/auth/profile', { name: 'Arif Rahman', email: 'admin@veltory.app', avatarColor: '#818cf8' }),
      req('Change password', 'POST', '/auth/password', { currentPassword: 'Admin@123', newPassword: 'Admin@456' }),
      req('Logout (POST /logout)', 'POST', '/auth/logout', {}),
    ]),
    group('2. Company & staff', [
      req('Get company', 'GET', '/company'),
      req('Update company', 'PATCH', '/company', { name: 'Veltory Demo Store', currency: 'BDT' }),
      req('List staff', 'GET', '/company/staff'),
      req('Add staff', 'POST', '/company/staff', { name: 'New Staff', email: 'staff2@veltory.app', password: 'Staff@123', role: 'staff', branchId: '' }),
    ]),
    group('3. Products', [
      req('List products', 'GET', '/products'),
      req('Search products', 'GET', '/products?search=milk&low=true'),
      req('Product categories', 'GET', '/products/meta'),
      req('Lookup by barcode', 'GET', '/products/barcode/8901234500011'),
      req('Product detail', 'GET', '/products/{{productId}}'),
      req('Create product', 'POST', '/products', { name: 'New Product', sku: 'NEW-001', category: 'General', unit: 'pcs', costPrice: 100, price: 150, stockQty: 50, reorderLevel: 10, expiryTracked: true }),
      req('Adjust stock', 'POST', '/products/{{productId}}/adjust', { type: 'in', qty: 20, note: 'Purchase received', expiryDate: '2027-01-01' }),
    ]),
    group('4. Sales / POS', [
      req('Create sale', 'POST', '/sales', { items: [{ productId: '{{productId}}', qty: 2 }], discount: 0, taxRate: 0, paymentMethod: 'cash', customerName: 'Walk-in', clientRef: 'postman-{{$timestamp}}' }),
      req('List sales', 'GET', '/sales'),
      req('Sale detail', 'GET', '/sales/{{saleId}}'),
      req('PDF invoice', 'GET', '/sales/{{saleId}}/invoice.pdf'),
    ]),
    group('5. Suppliers', [
      req('List suppliers', 'GET', '/suppliers'),
      req('Create supplier', 'POST', '/suppliers', { name: 'New Supplier', contactName: 'Contact', phone: '+8801700000000', leadTimeDays: 3 }),
      req('Reorder suggestions', 'GET', '/suppliers/reorder/suggestions'),
      req('List purchase orders', 'GET', '/suppliers/purchase-orders/list'),
      req('Create purchase order', 'POST', '/suppliers/purchase-orders', { supplierId: '', branchId: '', expectedDate: '2026-12-20', items: [{ productId: '{{productId}}', qty: 20, unitCost: 100 }] }),
    ]),
    group('6. Branches & transfers', [
      req('List branches', 'GET', '/branches'),
      req('Create branch', 'POST', '/branches', { name: 'New Branch', address: 'Dhaka', phone: '+8801700000000' }),
      req('List transfers', 'GET', '/transfers'),
      req('Create transfer', 'POST', '/transfers', { fromBranch: '', toBranch: '', note: 'Replenishment', items: [{ productId: '{{productId}}', qty: 10 }] }),
    ]),
    group('7. Reports', [
      req('Dashboard', 'GET', '/reports/dashboard'),
      req('Profit margins', 'GET', '/reports/profit'),
      req('Dead stock', 'GET', '/reports/dead-stock'),
      req('Expiring batches', 'GET', '/reports/expiring'),
      req('Weekly report', 'GET', '/reports/weekly'),
      req('Generate weekly report', 'POST', '/reports/weekly', {}),
      req('Export products CSV', 'GET', '/reports/export?type=products'),
      req('Export sales CSV', 'GET', '/reports/export?type=sales'),
    ]),
    group('8. AI', [
      req('Ask assistant', 'POST', '/ai/chat', { message: 'Which products should I reorder this week?' }),
      req('Business insights', 'GET', '/ai/insights'),
      req('Demand forecast', 'GET', '/ai/forecast/{{productId}}'),
    ]),
    group('9. Operations', [
      req('Activity history', 'GET', '/ops/activity?limit=20'),
      req('List incidents', 'GET', '/ops/incidents'),
      req('Record damage/return', 'POST', '/ops/incidents', { productId: '{{productId}}', type: 'damage', qty: 2, reason: 'Broken in transit' }),
      req('Notifications outbox', 'GET', '/ops/notifications'),
    ]),
    group('10. Integrations', [
      req('List integrations', 'GET', '/integrations'),
      req('Create integration', 'POST', '/integrations', { name: 'My Shopify Store', channel: 'shopify' }),
      req('Online store order webhook', 'POST', '/webhooks/orders/{{apiKey}}', {
        externalId: 'SHOPIFY-1001',
        items: [{ sku: 'BEV-001', qty: 2 }, { sku: 'SNK-001', qty: 1, price: 55 }],
        customer: { name: 'Nadia', phone: '+8801700000000' },
        discount: 0,
        paymentMethod: 'online',
      }, false),
      req('Weekly report job', 'POST', '/jobs/weekly-report', {}, false),
    ]),
  ],
};

const jsonPath = path.join(out, 'CSE4104-7B-T05_APICollection.json');
fs.writeFileSync(jsonPath, JSON.stringify(collection, null, 2) + '\n', 'utf8');
JSON.parse(fs.readFileSync(jsonPath, 'utf8'));
console.log('Postman collection OK:', Object.keys(collection).length, 'top-level keys,', collection.item.length, 'groups');

/* ---------------- draw.io ER diagram ---------------- */
const entities = [
  ['companies', 40, 40, ['id PK (uuid)', 'name', 'company_code UQ', 'currency', 'settings jsonb']],
  ['branches', 300, 40, ['id PK', 'company_id FK', 'name', 'address', 'is_default']],
  ['users', 560, 40, ['id PK', 'company_id FK', 'branch_id FK', 'email UQ', 'role admin|staff', 'password_hash']],
  ['suppliers', 820, 40, ['id PK', 'company_id FK', 'name', 'lead_time_days', 'whatsapp']],
  ['products', 40, 260, ['id PK', 'company_id FK', 'supplier_id FK', 'sku UQ', 'cost_price, price', 'stock_qty', 'reorder_level']],
  ['product_batches', 300, 260, ['id PK', 'company_id FK', 'product_id FK', 'branch_id FK', 'quantity', 'expiry_date']],
  ['stock_movements', 560, 260, ['id PK', 'company_id FK', 'product_id FK', 'type', 'qty', 'created_at']],
  ['sales', 820, 260, ['id PK', 'company_id FK', 'branch_id FK', 'invoice_no UQ', 'client_ref UQ', 'total']],
  ['sale_items', 1080, 260, ['id PK', 'sale_id FK', 'product_id FK', 'qty', 'unit_price', 'line_total']],
  ['purchase_orders', 40, 500, ['id PK', 'company_id FK', 'supplier_id FK', 'po_no UQ', 'status', 'total']],
  ['purchase_order_items', 300, 500, ['id PK', 'po_id FK', 'product_id FK', 'qty', 'unit_cost']],
  ['transfers', 560, 500, ['id PK', 'company_id FK', 'from_branch FK', 'to_branch FK', 'status']],
  ['transfer_items', 820, 500, ['id PK', 'transfer_id FK', 'product_id FK', 'qty']],
  ['incidents', 1080, 500, ['id PK', 'company_id FK', 'product_id FK', 'type damage|return', 'qty', 'refund_amount']],
  ['integrations', 40, 720, ['id PK', 'company_id FK', 'name', 'channel', 'api_key UQ']],
  ['notifications', 300, 720, ['id PK', 'company_id FK', 'channel', 'recipient', 'status']],
  ['reports', 560, 720, ['id PK', 'company_id FK', 'period_start', 'period_end', 'payload jsonb']],
  ['activity_log', 820, 720, ['id PK', 'company_id FK', 'action', 'entity', 'meta jsonb']],
];
const rels = [
  ['companies', 'branches', '1:N'], ['companies', 'users', '1:N'], ['companies', 'products', '1:N'],
  ['companies', 'suppliers', '1:N'], ['companies', 'sales', '1:N'], ['suppliers', 'products', '1:N'],
  ['products', 'product_batches', '1:N'], ['products', 'stock_movements', '1:N'], ['products', 'sale_items', '1:N'],
  ['sales', 'sale_items', '1:N'], ['purchase_orders', 'purchase_order_items', '1:N'],
  ['products', 'purchase_order_items', '1:N'], ['transfers', 'transfer_items', '1:N'],
  ['products', 'incidents', '1:N'], ['branches', 'product_batches', '1:N'],
];

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
let cells = '<mxCell id="0"/><mxCell id="1" parent="0"/>';
const ids = {};
entities.forEach(([name, x, y, rows], i) => {
  const id = 'e' + i;
  ids[name] = id;
  const value = name + '&#10;' + rows.map(esc).join('&#10;');
  cells += `<mxCell id="${id}" value="${value}" style="rounded=0;whiteSpace=wrap;html=1;align=left;verticalAlign=top;spacingLeft=6;spacingTop=4;fontSize=11;fontFamily=Helvetica;fillColor=#F8FAFC;strokeColor=#0B2D5C;" vertex="1" parent="1"><mxGeometry x="${x}" y="${y}" width="220" height="${40 + rows.length * 16}" as="geometry"/></mxCell>`;
});
rels.forEach(([a, b, label], i) => {
  cells += `<mxCell id="r${i}" value="${label}" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;endArrow=ERmany;startArrow=ERone;fontSize=10;strokeColor=#0E7490;" edge="1" parent="1" source="${ids[a]}" target="${ids[b]}"><mxGeometry relative="1" as="geometry"/></mxCell>`;
});
const drawio = `<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="app.diagrams.net" version="24.7.17">
  <diagram id="veltory-er" name="Veltory ER Diagram">
    <mxGraphModel dx="1400" dy="1000" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1400" pageHeight="1000" math="0" shadow="0">
      <root>${cells}</root>
    </mxGraphModel>
  </diagram>
</mxfile>
`;
const drawPath = path.join(out, 'CSE4104-7B-T05_DatabaseDesign.drawio');
fs.writeFileSync(drawPath, drawio, 'utf8');
console.log('draw.io OK: entities=' + entities.length + ' relationships=' + rels.length);
