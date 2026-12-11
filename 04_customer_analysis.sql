USE ecommerce_analytics;

-- 1. Customer purchase frequency and lifetime revenue.
WITH customer_orders AS (
  SELECT o.customer_id, o.order_id,
         SUM(oi.quantity * oi.unit_price) AS order_value
  FROM orders o
  JOIN order_items oi ON o.order_id = oi.order_id
  WHERE o.order_status NOT IN ('cancelled','refunded')
  GROUP BY o.customer_id, o.order_id
)
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(co.order_id) AS completed_orders,
       ROUND(COALESCE(SUM(co.order_value),0),2) AS lifetime_revenue
FROM customers c
LEFT JOIN customer_orders co ON c.customer_id = co.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY lifetime_revenue DESC;

-- 2. Repeat purchase rate among customers with at least one valid order.
WITH customer_order_counts AS (
  SELECT customer_id, COUNT(*) AS order_count
  FROM orders
  WHERE order_status NOT IN ('cancelled','refunded')
  GROUP BY customer_id
)
SELECT
  COUNT(*) AS purchasing_customers,
  SUM(order_count >= 2) AS repeat_customers,
  ROUND(100 * SUM(order_count >= 2) / COUNT(*), 2) AS repeat_customer_rate_pct
FROM customer_order_counts;

-- 3. First purchase date for each customer.
SELECT customer_id, MIN(order_date) AS first_purchase_date
FROM orders
WHERE order_status NOT IN ('cancelled','refunded')
GROUP BY customer_id;

-- 4. Customers with no orders.
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
