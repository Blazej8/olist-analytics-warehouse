CREATE INDEX IF NOT EXISTS idx_orders_part_order_id
    ON analytics.orders_partitioned (order_id);

CREATE INDEX IF NOT EXISTS idx_orders_part_customer_id
    ON analytics.orders_partitioned (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_part_purchase_brin
    ON analytics.orders_partitioned USING BRIN (order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_raw_order_items_order_id
    ON raw.order_items (order_id);

CREATE INDEX IF NOT EXISTS idx_raw_order_items_product_id
    ON raw.order_items (product_id);
