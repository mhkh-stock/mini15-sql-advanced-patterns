-- 08 — Products frequently bought together (SELF-JOIN).
-- The pattern to learn: join a table to itself. Here order_items is
-- joined to order_items on the same order_id, with
-- product_id > product_id so each pair appears once (never a product
-- with itself, never the same pair twice in reverse). The pair's
-- revenue is both lines added together in the orders where they
-- appear side by side.
-- Finding: Mechanical Keyboard + Ceramic Mug Set is the shop's
-- classic pair — together in 4 orders, PKR 53,200 of pair revenue.
-- Desk Lamp + Ceramic Mug Set is next (3 orders). Three more pairs
-- appear twice (Office Chair + Notebook Set, Wireless Mouse +
-- Ceramic Mug Set, Wireless Mouse + Laptop Stand); the other 9
-- appear together only once. 14 pairs in total.
WITH order_product AS (
    SELECT order_id, product_id,
           SUM(quantity * unit_price_at_sale) AS line_revenue
    FROM order_items
    GROUP BY order_id, product_id
)
SELECT a.name AS product_a, b.name AS product_b,
       COUNT(DISTINCT oi1.order_id) AS orders_together,
       SUM(oi1.line_revenue + oi2.line_revenue) AS pair_revenue_pkr
FROM order_product AS oi1
JOIN order_product AS oi2
  ON oi2.order_id = oi1.order_id
 AND oi2.product_id > oi1.product_id
JOIN products AS a ON a.product_id = oi1.product_id
JOIN products AS b ON b.product_id = oi2.product_id
GROUP BY oi1.product_id, oi2.product_id
ORDER BY orders_together DESC, pair_revenue_pkr DESC;
