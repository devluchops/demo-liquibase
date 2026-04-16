--liquibase formatted sql
-- ============================================================
-- v1.3.0 - Sistema de reglas de descuento por categoria
-- ============================================================

--changeset luisvalencia:v1.3.0-create-discount-rules
CREATE TABLE discount_rules (
    id              SERIAL PRIMARY KEY,
    category_id     INT           REFERENCES categories(id),
    brand_id        INT           REFERENCES brands(id),
    name            VARCHAR(150)  NOT NULL,
    discount_type   VARCHAR(20)   NOT NULL CHECK (discount_type IN ('percentage','fixed')),
    discount_value  NUMERIC(10,2) NOT NULL,
    min_qty         INT           NOT NULL DEFAULT 1,
    valid_from      DATE          NOT NULL,
    valid_until     DATE          NOT NULL,
    is_active       BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_category_or_brand CHECK (category_id IS NOT NULL OR brand_id IS NOT NULL)
);
--rollback DROP TABLE discount_rules;

--changeset luisvalencia:v1.3.0-create-price-history
CREATE TABLE price_history (
    id          SERIAL PRIMARY KEY,
    product_id  INT           NOT NULL REFERENCES products(id),
    old_price   NUMERIC(12,2) NOT NULL,
    new_price   NUMERIC(12,2) NOT NULL,
    changed_by  INT           REFERENCES employees(id),
    reason      VARCHAR(200),
    changed_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE price_history;

--changeset luisvalencia:v1.3.0-add-discount-price-to-variants
ALTER TABLE product_variants ADD COLUMN discount_price NUMERIC(12,2);
ALTER TABLE product_variants ADD COLUMN discount_expires_at TIMESTAMPTZ;
--rollback ALTER TABLE product_variants DROP COLUMN discount_expires_at; ALTER TABLE product_variants DROP COLUMN discount_price;

--changeset luisvalencia:v1.3.0-seed-discount-rules
INSERT INTO discount_rules (category_id, brand_id, name, discount_type, discount_value, min_qty, valid_from, valid_until) VALUES
    (1, NULL, 'Descuento Electronics Primavera',   'percentage', 15.00, 1, '2026-04-01', '2026-06-30'),
    (2, NULL, 'Oferta Ropa Temporada',             'percentage', 20.00, 2, '2026-04-01', '2026-05-31'),
    (4, NULL, 'Promocion Deportes Mayo',           'fixed',      10.00, 1, '2026-05-01', '2026-05-31'),
    (NULL, 1, 'TechNova Brand Day',                'percentage', 25.00, 1, '2026-04-20', '2026-04-21'),
    (NULL, 6, 'SoundWave Weekend Deal',            'percentage', 18.00, 1, '2026-04-18', '2026-04-20'),
    (5, NULL, 'Libros: 3x2',                       'percentage', 33.00, 3, '2026-04-01', '2026-12-31'),
    (3, NULL, 'Hogar: Descuento por volumen',      'fixed',      25.00, 2, '2026-04-01', '2026-07-31'),
    (NULL, 4, 'FitPro Summer Campaign',            'percentage', 12.00, 1, '2026-06-01', '2026-08-31');
--rollback DELETE FROM discount_rules;

--changeset luisvalencia:v1.3.0-seed-price-history
INSERT INTO price_history (product_id, old_price, new_price, changed_by, reason)
VALUES
    (1,  949.99,  899.99, 1, 'Ajuste competitivo Q1 2026'),
    (2, 1149.99, 1099.99, 1, 'Ajuste competitivo Q1 2026'),
    (3, 1099.00,  999.00, 5, 'Reduccion de margen para aumentar volumen'),
    (5,  329.99,  299.99, 1, 'Precio de lanzamiento de nueva linea'),
    (11, 999.00,  899.00, 3, 'Liquidacion de inventario anterior'),
    (16,1399.00, 1299.00, 7, 'Promocion de fin de temporada');
--rollback DELETE FROM price_history;

--changeset luisvalencia:v1.3.0-seed-discount-prices
UPDATE product_variants SET
    discount_price       = ROUND(price * 0.85, 2),
    discount_expires_at  = '2026-06-30 23:59:59'
WHERE product_id IN (SELECT id FROM products WHERE category_id = 1);
--rollback UPDATE product_variants SET discount_price = NULL, discount_expires_at = NULL WHERE product_id IN (SELECT id FROM products WHERE category_id = 1);

--changeset luisvalencia:v1.3.0-view-active-discounts
CREATE OR REPLACE VIEW vw_active_discounts AS
SELECT
    dr.id                                   AS rule_id,
    dr.name                                 AS rule_name,
    COALESCE(cat.name, 'Todas')             AS category,
    COALESCE(b.name, 'Todas')               AS brand,
    dr.discount_type,
    dr.discount_value,
    dr.min_qty,
    dr.valid_from,
    dr.valid_until,
    CURRENT_DATE - dr.valid_from            AS days_active,
    dr.valid_until - CURRENT_DATE           AS days_remaining
FROM discount_rules dr
LEFT JOIN categories cat ON cat.id = dr.category_id
LEFT JOIN brands      b  ON b.id   = dr.brand_id
WHERE dr.is_active = TRUE
  AND CURRENT_DATE BETWEEN dr.valid_from AND dr.valid_until
ORDER BY days_remaining;
--rollback DROP VIEW vw_active_discounts;

--changeset luisvalencia:v1.3.0-view-products-with-discount
CREATE OR REPLACE VIEW vw_products_on_sale AS
SELECT
    p.id,
    p.sku,
    p.name                                          AS product_name,
    b.name                                          AS brand,
    cat.name                                        AS category,
    pv.sku                                          AS variant_sku,
    pv.color,
    pv.size,
    pv.price                                        AS original_price,
    pv.discount_price,
    ROUND((1 - pv.discount_price / pv.price) * 100, 1) AS discount_pct,
    pv.discount_expires_at,
    inv.quantity                                    AS stock
FROM product_variants pv
JOIN products   p   ON p.id   = pv.product_id
JOIN brands     b   ON b.id   = p.brand_id
JOIN categories cat ON cat.id = p.category_id
LEFT JOIN inventory inv ON inv.variant_id = pv.id
WHERE pv.discount_price IS NOT NULL
  AND (pv.discount_expires_at IS NULL OR pv.discount_expires_at > NOW())
ORDER BY discount_pct DESC;
--rollback DROP VIEW vw_products_on_sale;
