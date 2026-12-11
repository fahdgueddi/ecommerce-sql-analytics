-- E-commerce SQL Analytics | MySQL 8.0+
CREATE DATABASE IF NOT EXISTS ecommerce_analytics;
USE ecommerce_analytics;

DROP TABLE IF EXISTS website_events;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS website_sessions;
DROP TABLE IF EXISTS marketing_campaigns;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  country VARCHAR(60),
  registration_date DATE
);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(120) NOT NULL,
  category VARCHAR(60),
  price DECIMAL(10,2) NOT NULL,
  cost DECIMAL(10,2) NOT NULL
);

CREATE TABLE marketing_campaigns (
  campaign_id INT PRIMARY KEY,
  campaign_name VARCHAR(120) NOT NULL,
  channel VARCHAR(60) NOT NULL,
  campaign_cost DECIMAL(12,2) NOT NULL DEFAULT 0
);

CREATE TABLE website_sessions (
  session_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  campaign_id INT,
  session_date DATETIME NOT NULL,
  device VARCHAR(30),
  CONSTRAINT fk_sessions_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_sessions_campaign FOREIGN KEY (campaign_id) REFERENCES marketing_campaigns(campaign_id)
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  session_id INT NOT NULL UNIQUE,
  order_date DATETIME NOT NULL,
  order_status VARCHAR(30) NOT NULL,
  payment_method VARCHAR(50),
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_orders_session FOREIGN KEY (session_id) REFERENCES website_sessions(session_id)
);

CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE website_events (
  event_id INT PRIMARY KEY,
  session_id INT NOT NULL,
  event_type VARCHAR(50) NOT NULL,
  event_date DATETIME NOT NULL,
  CONSTRAINT fk_events_session FOREIGN KEY (session_id) REFERENCES website_sessions(session_id)
);

-- CSV import order:
-- customers, products, marketing_campaigns, website_sessions,
-- orders, order_items, website_events.
