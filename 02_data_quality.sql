USE ecommerce_analytics;

-- 1. Check duplicate primary keys (should return no rows).
SELECT customer_id, COUNT(*) AS row_count
FROM customers GROUP BY customer_id HAVING COUNT(*) > 1;

-- 2. Check missing / invalid product economics.
SELECT *
FROM products
WHERE price IS NULL OR cost IS NULL OR price < 0 OR cost < 0 OR cost > price;

-- 3. Check orders without matching sessions (should return no rows).
SELECT o.order_id
FROM orders o
LEFT JOIN website_sessions s ON o.session_id = s.session_id
WHERE s.session_id IS NULL;

-- 4. Check order/customer consistency (should return no rows).
SELECT o.order_id, o.customer_id AS order_customer, s.customer_id AS session_customer
FROM orders o
JOIN website_sessions s ON o.session_id = s.session_id
WHERE o.customer_id <> s.customer_id;

-- 5. Check event types.
SELECT event_type, COUNT(*) AS events
FROM website_events
GROUP BY event_type
ORDER BY events DESC;
