DROP MATERIALIZED VIEW IF EXISTS analytics.mv_fact_sales CASCADE;
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_dim_products CASCADE;
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_dim_customers CASCADE;

CREATE MATERIALIZED VIEW analytics.mv_fact_sales AS
SELECT
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_purchase_timestamp::date AS order_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0 AS delivery_days,
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN TRUE
        ELSE FALSE
    END AS is_late_delivery,
    oi.price::numeric(12,2) AS price,
    oi.freight_value::numeric(12,2) AS freight_value,
    (oi.price::numeric(12,2) + oi.freight_value::numeric(12,2)) AS total_item_value
FROM raw.order_items oi
JOIN analytics.orders_partitioned o ON oi.order_id = o.order_id;

CREATE MATERIALIZED VIEW analytics.mv_dim_products AS
SELECT
    p.product_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_en,
    p.product_weight_g::numeric AS weight_g,
    p.product_length_cm::numeric AS length_cm,
    p.product_height_cm::numeric AS height_cm,
    p.product_width_cm::numeric AS width_cm
FROM raw.products p
LEFT JOIN raw.product_category_name_translation t
    ON p.product_category_name = t.product_category_name;

CREATE MATERIALIZED VIEW analytics.mv_dim_customers AS
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM raw.customers;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_dim_products_id ON analytics.mv_dim_products (product_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_dim_customers_id ON analytics.mv_dim_customers (customer_id);
CREATE INDEX IF NOT EXISTS idx_mv_fact_sales_date ON analytics.mv_fact_sales (order_date);
