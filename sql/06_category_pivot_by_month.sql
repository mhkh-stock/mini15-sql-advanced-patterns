-- 06 — Revenue by category as columns, per month
-- (CONDITIONAL AGGREGATION PIVOT).
-- The pattern to learn: SQLite has no PIVOT keyword, so each column
-- is built by hand — SUM(CASE WHEN category = 'X' THEN revenue END).
-- The CASE filters inside the aggregation; the SUM adds only the
-- matching rows. A missing combination is NULL, so COALESCE(..., 0)
-- turns it into an honest 0 instead of a blank: January really sold
-- no Furniture, February really sold no Stationery.
-- Column totals reconcile exactly with the category totals in
-- query 09, and row totals with the monthly revenue in query 01.
WITH RECURSIVE bounds AS (
    SELECT MIN(strftime('%Y-%m', order_date)) AS first_month,
           MAX(strftime('%Y-%m', order_date)) AS last_month
    FROM orders
),
spine(month) AS (
    SELECT first_month FROM bounds WHERE first_month IS NOT NULL
    UNION ALL
    SELECT strftime('%Y-%m', date(month || '-01', '+1 month'))
    FROM spine, bounds WHERE month < bounds.last_month
),
monthly_cat AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           p.category,
           SUM(oi.quantity * oi.unit_price_at_sale) AS revenue_pkr
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    JOIN products AS p ON p.product_id = oi.product_id
    GROUP BY month, p.category
)
SELECT s.month,
       COALESCE(SUM(CASE WHEN mc.category = 'Electronics' THEN mc.revenue_pkr END), 0) AS electronics_pkr,
       COALESCE(SUM(CASE WHEN mc.category = 'Furniture' THEN mc.revenue_pkr END), 0) AS furniture_pkr,
       COALESCE(SUM(CASE WHEN mc.category = 'Stationery' THEN mc.revenue_pkr END), 0) AS stationery_pkr,
       COALESCE(SUM(CASE WHEN mc.category = 'Kitchen' THEN mc.revenue_pkr END), 0) AS kitchen_pkr,
       COALESCE(SUM(CASE WHEN mc.category NOT IN
           ('Electronics', 'Furniture', 'Stationery', 'Kitchen')
           THEN mc.revenue_pkr END), 0) AS other_categories_pkr,
       COALESCE(SUM(mc.revenue_pkr), 0) AS total_pkr
FROM spine AS s
LEFT JOIN monthly_cat AS mc ON mc.month = s.month
GROUP BY s.month
ORDER BY s.month;
