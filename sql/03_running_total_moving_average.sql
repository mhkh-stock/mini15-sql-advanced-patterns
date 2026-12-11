-- 03 — Running revenue total and 3-month moving average (WINDOW FRAMES).
-- The pattern to learn: a window function looks at a "frame" — a slice
-- of rows around the current one — and the frame is yours to choose.
-- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW makes the running
-- total grow month by month; ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
-- makes a 3-month moving average that smooths out the March dip.
-- The default frame (RANGE UNBOUNDED PRECEDING ...) would give the
-- same running total here because months are unique, but ROWS is
-- explicit and behaves the same even with tied values — say so in
-- code, not in hope.
-- June is the peak month (PKR 94,200) and also the peak 3-month
-- average (PKR 76,400): growth is real, not one lucky month.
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
monthly AS (
    SELECT s.month,
           COALESCE(SUM(oi.quantity * oi.unit_price_at_sale), 0) AS revenue_pkr
    FROM spine AS s
    LEFT JOIN orders AS o ON strftime('%Y-%m', o.order_date) = s.month
    LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
    GROUP BY s.month
)
SELECT month, revenue_pkr,
       SUM(revenue_pkr) OVER (
           ORDER BY month
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total_pkr,
       ROUND(AVG(revenue_pkr) OVER (
           ORDER BY month
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3m_pkr
FROM monthly
ORDER BY month;
