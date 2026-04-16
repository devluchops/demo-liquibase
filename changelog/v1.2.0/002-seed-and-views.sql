--liquibase formatted sql
-- ============================================================
-- v1.2.0 - Seed data for new tables + views
-- ============================================================

--changeset luisvalencia:v1.2.0-seed-wishlists
INSERT INTO wishlists (customer_id, name, is_public)
SELECT
    (i % 80) + 1,
    CASE (i % 3)
        WHEN 0 THEN 'My Wishlist'
        WHEN 1 THEN 'Birthday Ideas'
        WHEN 2 THEN 'Holiday List'
    END,
    i % 4 = 0
FROM generate_series(1, 40) AS i;
--rollback DELETE FROM wishlists;

--changeset luisvalencia:v1.2.0-seed-wishlist-items
INSERT INTO wishlist_items (wishlist_id, product_id)
SELECT DISTINCT
    (i % 40) + 1,
    (i % 20) + 1
FROM generate_series(1, 80) AS i;
--rollback DELETE FROM wishlist_items;

--changeset luisvalencia:v1.2.0-seed-notifications
INSERT INTO notifications (customer_id, type, title, body, is_read)
SELECT
    (i % 80) + 1,
    CASE (i % 4)
        WHEN 0 THEN 'order_update'
        WHEN 1 THEN 'promotion'
        WHEN 2 THEN 'back_in_stock'
        WHEN 3 THEN 'review_reply'
    END,
    CASE (i % 4)
        WHEN 0 THEN 'Your order has been shipped!'
        WHEN 1 THEN 'Flash Sale: 30% off Electronics today only'
        WHEN 2 THEN 'An item on your wishlist is back in stock'
        WHEN 3 THEN 'Someone replied to your review'
    END,
    CASE (i % 4)
        WHEN 0 THEN 'Your order #' || (1000 + i)::TEXT || ' is on its way. Track it with code SHIP-' || LPAD(i::TEXT, 8, '0') || '.'
        WHEN 1 THEN 'Use code FLASH30 at checkout. Offer expires at midnight.'
        WHEN 2 THEN 'Hurry, limited stock available. Add it to your cart now.'
        WHEN 3 THEN 'Check the latest comments on your recent product review.'
    END,
    i % 3 = 0
FROM generate_series(1, 100) AS i;
--rollback DELETE FROM notifications;

--changeset luisvalencia:v1.2.0-seed-loyalty-points
UPDATE customers
SET loyalty_points = (id * 37 % 500) + 50;
--rollback UPDATE customers SET loyalty_points = 0;

--changeset luisvalencia:v1.2.0-view-customer-summary
CREATE OR REPLACE VIEW vw_customer_summary AS
SELECT
    c.id,
    c.first_name || ' ' || c.last_name        AS full_name,
    c.email,
    c.loyalty_points,
    COUNT(DISTINCT o.id)                       AS total_orders,
    COALESCE(SUM(o.total), 0)                  AS lifetime_value,
    COALESCE(AVG(o.total), 0)                  AS avg_order_value,
    COUNT(DISTINCT w.id)                       AS wishlists_count,
    COUNT(DISTINCT wi.product_id)              AS wishlist_products,
    COUNT(DISTINCT r.id)                       AS reviews_written,
    MAX(o.created_at)                          AS last_order_at,
    c.created_at                               AS member_since
FROM customers c
LEFT JOIN orders       o  ON o.customer_id  = c.id
LEFT JOIN wishlists    w  ON w.customer_id  = c.id
LEFT JOIN wishlist_items wi ON wi.wishlist_id = w.id
LEFT JOIN reviews      r  ON r.customer_id  = c.id
GROUP BY c.id, c.first_name, c.last_name, c.email, c.loyalty_points, c.created_at;
--rollback DROP VIEW vw_customer_summary;

--changeset luisvalencia:v1.2.0-view-order-summary
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT
    o.id                                              AS order_id,
    c.first_name || ' ' || c.last_name               AS customer_name,
    c.email                                           AS customer_email,
    o.status,
    COUNT(oi.id)                                      AS items_count,
    SUM(oi.quantity)                                  AS units_count,
    o.subtotal,
    o.discount_amount,
    o.tax_amount,
    o.total,
    p.method                                          AS payment_method,
    p.status                                          AS payment_status,
    s.carrier,
    s.tracking_number,
    s.status                                          AS shipment_status,
    o.created_at
FROM orders o
JOIN customers   c  ON c.id = o.customer_id
JOIN order_items oi ON oi.order_id = o.id
LEFT JOIN payments  p  ON p.order_id = o.id
LEFT JOIN shipments s  ON s.order_id = o.id
GROUP BY o.id, c.first_name, c.last_name, c.email, o.status,
         o.subtotal, o.discount_amount, o.tax_amount, o.total,
         p.method, p.status, s.carrier, s.tracking_number, s.status, o.created_at;
--rollback DROP VIEW vw_order_summary;

--changeset luisvalencia:v1.2.0-view-product-performance
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    p.id                              AS product_id,
    p.sku,
    p.name                            AS product_name,
    b.name                            AS brand,
    cat.name                          AS category,
    p.base_price,
    COUNT(DISTINCT oi.order_id)       AS times_ordered,
    COALESCE(SUM(oi.quantity), 0)     AS units_sold,
    COALESCE(SUM(oi.total_price), 0)  AS revenue,
    COALESCE(AVG(r.rating), 0)        AS avg_rating,
    COUNT(DISTINCT r.id)              AS review_count,
    COUNT(DISTINCT wi.wishlist_id)    AS wishlist_count,
    COALESCE(SUM(inv.quantity), 0)    AS stock_available
FROM products p
JOIN brands         b   ON b.id   = p.brand_id
JOIN categories     cat ON cat.id = p.category_id
LEFT JOIN product_variants pv  ON pv.product_id   = p.id
LEFT JOIN order_items      oi  ON oi.variant_id   = pv.id
LEFT JOIN reviews          r   ON r.product_id    = p.id
LEFT JOIN wishlist_items   wi  ON wi.product_id   = p.id
LEFT JOIN inventory        inv ON inv.variant_id  = pv.id
GROUP BY p.id, p.sku, p.name, b.name, cat.name, p.base_price;
--rollback DROP VIEW vw_product_performance;
