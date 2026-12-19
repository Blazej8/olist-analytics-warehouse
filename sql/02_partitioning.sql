DROP TABLE IF EXISTS analytics.orders_partitioned CASCADE;

CREATE TABLE analytics.orders_partitioned (
    order_id TEXT NOT NULL,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP NOT NULL,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
) PARTITION BY RANGE (order_purchase_timestamp);

CREATE TABLE analytics.orders_2016 PARTITION OF analytics.orders_partitioned
    FOR VALUES FROM ('2016-01-01') TO ('2017-01-01');

CREATE TABLE analytics.orders_2017 PARTITION OF analytics.orders_partitioned
    FOR VALUES FROM ('2017-01-01') TO ('2018-01-01');

CREATE TABLE analytics.orders_2018 PARTITION OF analytics.orders_partitioned
    FOR VALUES FROM ('2018-01-01') TO ('2019-01-01');

CREATE TABLE analytics.orders_default PARTITION OF analytics.orders_partitioned DEFAULT;

INSERT INTO analytics.orders_partitioned
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp::timestamp,
    NULLIF(order_approved_at, '')::timestamp,
    NULLIF(order_delivered_carrier_date, '')::timestamp,
    NULLIF(order_delivered_customer_date, '')::timestamp,
    NULLIF(order_estimated_delivery_date, '')::timestamp
FROM raw.orders
WHERE order_purchase_timestamp IS NOT NULL;
