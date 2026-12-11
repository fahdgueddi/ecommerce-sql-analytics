USE ecommerce_analytics;

-- 1. Overall sales KPIs (revenue excludes cancelled and refunded orders).
WITH order_revenue AS (
  SELECT o.order_id, o.order_status,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM orders o
  JOIN order_items oi ON o.order_id = oi.order_id
  GROUP BY o.order_id, o.order_status
)
SELECT
  COUNT(*) AS total_orders,
  SUM(order_status IN ('cancelled','refunded')) AS cancelled_or_refunded_orders,
  ROUND(SUM(CASE WHEN order_status NOT IN ('cancelled','refunded') THEN revenue ELSE 0 END), 2) AS net_sales,
  ROUND(AVG(CASE WHEN order_status NOT IN ('cancelled','refunded') THEN revenue END), 2) AS average_order_value
FROM order_revenue;

-- 2. Monthly revenue and order volume.
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('cancelled','refunded')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- 3. Revenue by category.
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue,
       ROUND(SUM(oi.quantity * (oi.unit_price - p.cost)), 2) AS gross_profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled','refunded')
GROUP BY p.category
ORDER BY revenue DESC;

-- 4. Top 10 products by revenue.
SELECT p.product_name,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('cancelled','refunded')
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 10;
