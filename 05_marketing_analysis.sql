USE ecommerce_analytics;

-- 1. Sessions and conversion rate by acquisition channel.
WITH session_conversions AS (
  SELECT s.session_id, mc.channel,
         MAX(CASE WHEN e.event_type = 'purchase' THEN 1 ELSE 0 END) AS converted
  FROM website_sessions s
  JOIN marketing_campaigns mc ON s.campaign_id = mc.campaign_id
  LEFT JOIN website_events e ON s.session_id = e.session_id
  GROUP BY s.session_id, mc.channel
)
SELECT channel,
       COUNT(*) AS sessions,
       SUM(converted) AS converting_sessions,
       ROUND(100 * SUM(converted) / COUNT(*), 2) AS conversion_rate_pct
FROM session_conversions
GROUP BY channel
ORDER BY conversion_rate_pct DESC;

-- 2. Revenue and ROAS by channel.
WITH session_revenue AS (
  SELECT s.session_id, mc.channel,
         COALESCE(SUM(CASE WHEN o.order_status NOT IN ('cancelled','refunded')
                           THEN oi.quantity * oi.unit_price ELSE 0 END),0) AS revenue
  FROM website_sessions s
  JOIN marketing_campaigns mc ON s.campaign_id = mc.campaign_id
  LEFT JOIN orders o ON s.session_id = o.session_id
  LEFT JOIN order_items oi ON o.order_id = oi.order_id
  GROUP BY s.session_id, mc.channel
),
channel_revenue AS (
  SELECT channel, SUM(revenue) AS revenue
  FROM session_revenue GROUP BY channel
),
channel_cost AS (
  SELECT channel, SUM(campaign_cost) AS campaign_cost
  FROM marketing_campaigns GROUP BY channel
)
SELECT cr.channel, ROUND(cr.revenue,2) AS revenue,
       ROUND(cc.campaign_cost,2) AS campaign_cost,
       ROUND(cr.revenue / NULLIF(cc.campaign_cost,0),2) AS roas
FROM channel_revenue cr
JOIN channel_cost cc ON cr.channel = cc.channel
ORDER BY roas DESC;

-- Note: campaign_cost is stored per campaign, not per day.
-- Treat ROAS as an illustrative dataset-level comparison, not a time-normalized attribution model.
