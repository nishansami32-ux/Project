\pset pager off

\echo '========================================'
\echo '  VELTORY DATABASE - QUICK INSPECTION'
\echo '========================================'

\echo ''
\echo '--- ALL TABLES ---'
\dt

\echo ''
\echo '--- TABLE ROW COUNTS ---'
select 'products' as tbl, count(*)::int as rows from products
union all select 'product_batches', count(*)::int from product_batches
union all select 'sales', count(*)::int from sales
union all select 'sale_items', count(*)::int from sale_items
union all select 'stock_movements', count(*)::int from stock_movements
union all select 'users', count(*)::int from users
union all select 'companies', count(*)::int from companies
union all select 'branches', count(*)::int from branches
union all select 'suppliers', count(*)::int from suppliers
union all select 'transfers', count(*)::int from transfers
union all select 'incidents', count(*)::int from incidents;

\echo ''
\echo '--- PRODUCTS (all) ---'
select sku, name, category, stock_qty, reorder_level, cost_price, price
from products order by name;

\echo ''
\echo '--- LOW STOCK (need reorder) ---'
select sku, name, stock_qty, reorder_level from products
where stock_qty <= reorder_level order by stock_qty;

\echo ''
\echo '--- EXPIRING BATCHES (next 30 days) ---'
select p.name, b.batch_no, b.quantity, b.expiry_date,
       (b.expiry_date - current_date) as days_left
from product_batches b join products p on p.id = b.product_id
where b.quantity > 0 and b.expiry_date is not null
  and b.expiry_date <= current_date + 30
order by b.expiry_date;

\echo ''
\echo '--- DEAD STOCK (no sale in 60 days) ---'
select p.name, p.sku, p.stock_qty, p.cost_price,
       (p.stock_qty * p.cost_price) as capital
from products p
where p.is_active
  and not exists (
    select 1 from sale_items si join sales s on s.id = si.sale_id
    where si.product_id = p.id and s.created_at >= current_date - 60
  )
order by capital desc;

\echo ''
\echo '--- RECENT SALES ---'
select invoice_no, customer_name, total, payment_method, channel, created_at
from sales order by created_at desc limit 10;

\echo ''
\echo '--- TOP SELLING PRODUCTS (last 30 days) ---'
select p.name, p.sku, sum(si.qty)::int as units_sold,
       sum(si.line_total) as revenue
from sale_items si
join sales s on s.id = si.sale_id
join products p on p.id = si.product_id
where s.created_at >= current_date - 30
group by p.name, p.sku
order by units_sold desc
limit 10;

\echo ''
\echo '--- DONE. Type \q to exit. ---'
