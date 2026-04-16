--liquibase formatted sql
-- ============================================================
-- v1.1.0 - First tracked change: product tagging system
-- This is the first changeset managed by Liquibase
-- ============================================================

--changeset luisvalencia:v1.1.0-create-tags
CREATE TABLE tags (
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE,
    slug       VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE tags;

--changeset luisvalencia:v1.1.0-create-product-tags
CREATE TABLE product_tags (
    product_id INT NOT NULL REFERENCES products(id),
    tag_id     INT NOT NULL REFERENCES tags(id),
    PRIMARY KEY (product_id, tag_id)
);
--rollback DROP TABLE product_tags;

--changeset luisvalencia:v1.1.0-add-weight-to-products
ALTER TABLE products ADD COLUMN weight_kg NUMERIC(8,3);
--rollback ALTER TABLE products DROP COLUMN weight_kg;

--changeset luisvalencia:v1.1.0-seed-tags
INSERT INTO tags (name, slug) VALUES
    ('New Arrival',  'new-arrival'),
    ('Best Seller',  'best-seller'),
    ('On Sale',      'on-sale'),
    ('Eco Friendly', 'eco-friendly'),
    ('Limited Stock','limited-stock');
--rollback DELETE FROM tags;
