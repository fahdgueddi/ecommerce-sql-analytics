USE ecommerce_analytics;

-- 1. Rank products by revenue within each category.
WITH product_revenue AS (
  SELECT p.product_id, p.product_name, p.category,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM products p
  JOIN order_items oi ON p.product_id = oi.product_id
  JOIN orders o ON oi.order_id = o.order_id
  WHERE o.order_status NOT IN ('cancelled','refunded')
  GROUP BY p.product_id, p.product_name, p.category
)
SELECT category, product_name, ROUND(revenue,2) AS revenue,
       DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_revenue;

-- 2. Month-over-month revenue growth.
WITH monthly_revenue AS (
  SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS month_start,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM orders o
  JOIN order_items oi ON o.order_id = oi.order_id
  WHERE o.order_status NOT IN ('cancelled','refunded')
  GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
),
revenue_with_previous_month AS (
  SELECT month_start, revenue,
         LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue
  FROM monthly_revenue
)
SELECT month_start, ROUND(revenue,2) AS revenue,
       ROUND(previous_month_revenue,2) AS previous_month_revenue,
       ROUND(100 * (revenue - previous_month_revenue) /
             NULLIF(previous_month_revenue,0),2) AS mom_growth_pct
FROM revenue_with_previous_month
ORDER BY month_start;

-- 3. Customer purchase sequence and days since previous order.
WITH customer_order_dates AS (
  SELECT customer_id, order_id, DATE(order_date) AS order_date,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS purchase_number,
         LAG(DATE(order_date)) OVER (PARTITION BY customer_id ORDER BY order_date) AS previous_order_date
  FROM orders
  WHERE order_status NOT IN ('cancelled','refunded')
)
SELECT customer_id, order_id, purchase_number, order_date, previous_order_date,
       DATEDIFF(order_date, previous_order_date) AS days_since_previous_order
FROM customer_order_dates
ORDER BY customer_id, purchase_number;

-- 4. Funnel conversion by device (session-level, avoids counting duplicate events).
WITH session_funnel AS (
  SELECT s.session_id, s.device,
         MAX(e.event_type = 'product_view') AS viewed_product,
         MAX(e.event_type = 'add_to_cart') AS added_to_cart,
         MAX(e.event_type = 'begin_checkout') AS began_checkout,
         MAX(e.event_type = 'purchase') AS purchased
  FROM website_sessions s
  LEFT JOIN website_events e ON s.session_id = e.session_id
  GROUP BY s.session_id, s.device
)
SELECT device, COUNT(*) AS sessions,
       SUM(viewed_product) AS product_view_sessions,
       SUM(added_to_cart) AS cart_sessions,
       SUM(began_checkout) AS checkout_sessions,
       SUM(purchased) AS purchase_sessions,
       ROUND(100 * SUM(purchased) / COUNT(*),2) AS session_conversion_rate_pct
FROM session_funnel
GROUP BY device
ORDER BY session_conversion_rate_pct DESC;
