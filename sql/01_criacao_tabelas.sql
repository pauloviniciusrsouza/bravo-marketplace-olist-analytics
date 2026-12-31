-- DDL base do Bravo Marketplace (PostgreSQL)
-- Observação: review_id não é PK isolada pois a base Olist pode repetir IDs em pedidos distintos.

CREATE TABLE IF NOT EXISTS customers (
	customer_id VARCHAR(50) PRIMARY KEY,
	customer_unique_id VARCHAR(50) NOT NULL,
	customer_zip_code_prefix INT,
	customer_city VARCHAR(50),
	customer_state VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS sellers (
	seller_id VARCHAR(50) PRIMARY KEY,
	seller_zip_code_prefix INT,
	seller_city VARCHAR(50),
	seller_state VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS orders (
	order_id VARCHAR(50) PRIMARY KEY,
	customer_id VARCHAR(50) NOT NULL REFERENCES customers(customer_id),
	order_status VARCHAR(20) NOT NULL,
	order_purchase_timestamp TIMESTAMPTZ,
	order_approved_at TIMESTAMPTZ,
	order_delivered_carrier_date TIMESTAMPTZ,
	order_delivered_customer_date TIMESTAMPTZ,
	order_estimated_delivery_date TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS geolocation (
	geolocation_zip_code_prefix INT NOT NULL,
	geolocation_lat NUMERIC(9, 6),
	geolocation_lng NUMERIC(9, 6),
	geolocation_city VARCHAR(50),
	geolocation_state VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS products (
	product_id VARCHAR(50) PRIMARY KEY,
	product_category_name VARCHAR(50),
	product_name_lenght SMALLINT,
	product_description_lenght SMALLINT,
	product_photos_qty SMALLINT,
	product_weight_g INT,
	product_length_cm SMALLINT,
	product_height_cm SMALLINT,
	product_width_cm SMALLINT
);

CREATE TABLE IF NOT EXISTS order_items (
	order_id VARCHAR(50) NOT NULL REFERENCES orders(order_id),
	order_item_id SMALLINT NOT NULL,
	product_id VARCHAR(50) NOT NULL REFERENCES products(product_id),
	seller_id VARCHAR(50) NOT NULL REFERENCES sellers(seller_id),
	shipping_limit_date TIMESTAMPTZ,
	price NUMERIC(10, 2) NOT NULL DEFAULT 0,
	freight_value NUMERIC(10, 2) NOT NULL DEFAULT 0,
	PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE IF NOT EXISTS order_payments (
	order_id VARCHAR(50) NOT NULL REFERENCES orders(order_id),
	payment_sequential SMALLINT NOT NULL,
	payment_type VARCHAR(25),
	payment_installments SMALLINT,
	payment_value NUMERIC(10, 2) NOT NULL DEFAULT 0,
	PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE IF NOT EXISTS order_reviews (
	review_id VARCHAR(50) NOT NULL,
	order_id VARCHAR(50) NOT NULL REFERENCES orders(order_id),
	review_score SMALLINT,
	review_comment_title VARCHAR(100),
	review_comment_message TEXT,
	review_creation_date TIMESTAMPTZ,
	review_answer_timestamp TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status_purchase ON orders(order_status, order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_geolocation_zip_prefix ON geolocation(geolocation_zip_code_prefix);
CREATE INDEX IF NOT EXISTS idx_reviews_order_id ON order_reviews(order_id);
