--liquibase formatted sql
-- ============================================================
-- BASELINE - Representa el estado inicial de la DB
-- NO se ejecuta directamente. Se registra via:
--   liquibase changelogSync
-- ============================================================

--changeset luisvalencia:baseline-countries context:baseline
CREATE TABLE countries (
    id         SERIAL PRIMARY KEY,
    code       CHAR(2)      NOT NULL UNIQUE,
    name       VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE countries;

--changeset luisvalencia:baseline-states context:baseline
CREATE TABLE states (
    id         SERIAL PRIMARY KEY,
    country_id INT          NOT NULL REFERENCES countries(id),
    code       VARCHAR(10)  NOT NULL,
    name       VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (country_id, code)
);
--rollback DROP TABLE states;

--changeset luisvalencia:baseline-cities context:baseline
CREATE TABLE cities (
    id          SERIAL PRIMARY KEY,
    state_id    INT          NOT NULL REFERENCES states(id),
    name        VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE cities;

--changeset luisvalencia:baseline-departments context:baseline
CREATE TABLE departments (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE departments;

--changeset luisvalencia:baseline-employees context:baseline
CREATE TABLE employees (
    id            SERIAL PRIMARY KEY,
    department_id INT          NOT NULL REFERENCES departments(id),
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    phone         VARCHAR(30),
    hire_date     DATE         NOT NULL,
    salary        NUMERIC(12,2),
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE employees;

--changeset luisvalencia:baseline-customers context:baseline
CREATE TABLE customers (
    id         SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    phone      VARCHAR(30),
    birth_date DATE,
    is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE customers;

--changeset luisvalencia:baseline-addresses context:baseline
CREATE TABLE addresses (
    id          SERIAL PRIMARY KEY,
    customer_id INT          NOT NULL REFERENCES customers(id),
    city_id     INT          NOT NULL REFERENCES cities(id),
    street      VARCHAR(200) NOT NULL,
    unit        VARCHAR(50),
    postal_code VARCHAR(20),
    is_default  BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE addresses;

--changeset luisvalencia:baseline-categories context:baseline
CREATE TABLE categories (
    id          SERIAL PRIMARY KEY,
    parent_id   INT          REFERENCES categories(id),
    name        VARCHAR(100) NOT NULL,
    slug        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE categories;

--changeset luisvalencia:baseline-brands context:baseline
CREATE TABLE brands (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    slug        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    website_url VARCHAR(255),
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE brands;

--changeset luisvalencia:baseline-suppliers context:baseline
CREATE TABLE suppliers (
    id         SERIAL PRIMARY KEY,
    country_id INT          REFERENCES countries(id),
    name       VARCHAR(150) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    phone      VARCHAR(30),
    address    TEXT,
    is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE suppliers;

--changeset luisvalencia:baseline-products context:baseline
CREATE TABLE products (
    id          SERIAL PRIMARY KEY,
    category_id INT           NOT NULL REFERENCES categories(id),
    brand_id    INT           NOT NULL REFERENCES brands(id),
    supplier_id INT           NOT NULL REFERENCES suppliers(id),
    sku         VARCHAR(100)  NOT NULL UNIQUE,
    name        VARCHAR(200)  NOT NULL,
    description TEXT,
    base_price  NUMERIC(12,2) NOT NULL,
    is_active   BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE products;

--changeset luisvalencia:baseline-product-variants context:baseline
CREATE TABLE product_variants (
    id         SERIAL PRIMARY KEY,
    product_id INT           NOT NULL REFERENCES products(id),
    sku        VARCHAR(100)  NOT NULL UNIQUE,
    color      VARCHAR(50),
    size       VARCHAR(50),
    price      NUMERIC(12,2) NOT NULL,
    is_active  BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE product_variants;

--changeset luisvalencia:baseline-inventory context:baseline
CREATE TABLE inventory (
    id                SERIAL PRIMARY KEY,
    variant_id        INT         NOT NULL REFERENCES product_variants(id) UNIQUE,
    quantity          INT         NOT NULL DEFAULT 0,
    reserved_quantity INT         NOT NULL DEFAULT 0,
    reorder_threshold INT         NOT NULL DEFAULT 10,
    last_updated      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE inventory;

--changeset luisvalencia:baseline-coupons context:baseline
CREATE TABLE coupons (
    id               SERIAL PRIMARY KEY,
    code             VARCHAR(50)   NOT NULL UNIQUE,
    discount_type    VARCHAR(20)   NOT NULL CHECK (discount_type IN ('percentage','fixed')),
    discount_value   NUMERIC(10,2) NOT NULL,
    min_order_amount NUMERIC(12,2),
    max_uses         INT,
    uses_count       INT           NOT NULL DEFAULT 0,
    valid_from       DATE          NOT NULL,
    valid_until      DATE          NOT NULL,
    is_active        BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE coupons;

--changeset luisvalencia:baseline-orders context:baseline
CREATE TABLE orders (
    id              SERIAL PRIMARY KEY,
    customer_id     INT           NOT NULL REFERENCES customers(id),
    employee_id     INT           REFERENCES employees(id),
    status          VARCHAR(30)   NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending','confirmed','processing','shipped','delivered','cancelled','refunded')),
    subtotal        NUMERIC(12,2) NOT NULL DEFAULT 0,
    discount_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
    tax_amount      NUMERIC(12,2) NOT NULL DEFAULT 0,
    total           NUMERIC(12,2) NOT NULL DEFAULT 0,
    notes           TEXT,
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE orders;

--changeset luisvalencia:baseline-order-items context:baseline
CREATE TABLE order_items (
    id          SERIAL PRIMARY KEY,
    order_id    INT           NOT NULL REFERENCES orders(id),
    variant_id  INT           NOT NULL REFERENCES product_variants(id),
    quantity    INT           NOT NULL,
    unit_price  NUMERIC(12,2) NOT NULL,
    total_price NUMERIC(12,2) NOT NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE order_items;

--changeset luisvalencia:baseline-order-coupons context:baseline
CREATE TABLE order_coupons (
    id               SERIAL PRIMARY KEY,
    order_id         INT           NOT NULL REFERENCES orders(id),
    coupon_id        INT           NOT NULL REFERENCES coupons(id),
    discount_applied NUMERIC(12,2) NOT NULL,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    UNIQUE (order_id, coupon_id)
);
--rollback DROP TABLE order_coupons;

--changeset luisvalencia:baseline-payments context:baseline
CREATE TABLE payments (
    id             SERIAL PRIMARY KEY,
    order_id       INT           NOT NULL REFERENCES orders(id),
    method         VARCHAR(50)   NOT NULL CHECK (method IN ('credit_card','debit_card','paypal','bank_transfer','cash')),
    status         VARCHAR(30)   NOT NULL DEFAULT 'pending'
                       CHECK (status IN ('pending','processing','completed','failed','refunded')),
    amount         NUMERIC(12,2) NOT NULL,
    transaction_id VARCHAR(100),
    paid_at        TIMESTAMPTZ,
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE payments;

--changeset luisvalencia:baseline-shipments context:baseline
CREATE TABLE shipments (
    id                 SERIAL PRIMARY KEY,
    order_id           INT         NOT NULL REFERENCES orders(id),
    address_id         INT         NOT NULL REFERENCES addresses(id),
    carrier            VARCHAR(100),
    tracking_number    VARCHAR(100),
    status             VARCHAR(30) NOT NULL DEFAULT 'preparing'
                           CHECK (status IN ('preparing','shipped','in_transit','delivered','returned')),
    shipped_at         TIMESTAMPTZ,
    delivered_at       TIMESTAMPTZ,
    estimated_delivery DATE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE shipments;

--changeset luisvalencia:baseline-reviews context:baseline
CREATE TABLE reviews (
    id          SERIAL PRIMARY KEY,
    product_id  INT         NOT NULL REFERENCES products(id),
    customer_id INT         NOT NULL REFERENCES customers(id),
    rating      SMALLINT    NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title       VARCHAR(200),
    body        TEXT,
    is_verified BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (product_id, customer_id)
);
--rollback DROP TABLE reviews;

--changeset luisvalencia:baseline-indexes context:baseline
CREATE INDEX idx_orders_customer_id   ON orders(customer_id);
CREATE INDEX idx_orders_status        ON orders(status);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_brand_id    ON products(brand_id);
CREATE INDEX idx_reviews_product_id   ON reviews(product_id);
CREATE INDEX idx_shipments_order_id   ON shipments(order_id);
CREATE INDEX idx_payments_order_id    ON payments(order_id);
--rollback SELECT 1;

--changeset luisvalencia:baseline-tag context:baseline
--comment: Tag marking the baseline state before Liquibase version control
SELECT 1;
--rollback SELECT 1;
