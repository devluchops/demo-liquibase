--liquibase formatted sql
-- ============================================================
-- v1.2.0 - Customer wishlist and notifications
-- ============================================================

--changeset luisvalencia:v1.2.0-create-wishlist
CREATE TABLE wishlists (
    id          SERIAL PRIMARY KEY,
    customer_id INT          NOT NULL REFERENCES customers(id),
    name        VARCHAR(100) NOT NULL DEFAULT 'My Wishlist',
    is_public   BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE wishlists;

--changeset luisvalencia:v1.2.0-create-wishlist-items
CREATE TABLE wishlist_items (
    id          SERIAL PRIMARY KEY,
    wishlist_id INT         NOT NULL REFERENCES wishlists(id),
    product_id  INT         NOT NULL REFERENCES products(id),
    added_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (wishlist_id, product_id)
);
--rollback DROP TABLE wishlist_items;

--changeset luisvalencia:v1.2.0-create-notifications
CREATE TABLE notifications (
    id          SERIAL PRIMARY KEY,
    customer_id INT         NOT NULL REFERENCES customers(id),
    type        VARCHAR(50) NOT NULL CHECK (type IN ('order_update','promotion','back_in_stock','review_reply')),
    title       VARCHAR(200) NOT NULL,
    body        TEXT,
    is_read     BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE notifications;

--changeset luisvalencia:v1.2.0-add-loyalty-points-to-customers
ALTER TABLE customers ADD COLUMN loyalty_points INT NOT NULL DEFAULT 0;
--rollback ALTER TABLE customers DROP COLUMN loyalty_points;

--changeset luisvalencia:v1.2.0-add-index-notifications
CREATE INDEX idx_notifications_customer_id ON notifications(customer_id);
CREATE INDEX idx_notifications_is_read     ON notifications(customer_id, is_read);
--rollback DROP INDEX idx_notifications_is_read; DROP INDEX idx_notifications_customer_id;
