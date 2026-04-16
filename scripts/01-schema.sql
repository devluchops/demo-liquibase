-- ============================================================
-- Demo Liquibase - Initial Schema (run manually, one time)
-- 20 tables: e-commerce domain
-- ============================================================

SET search_path TO demo;

-- 1. countries
CREATE TABLE countries (
    id         SERIAL PRIMARY KEY,
    code       CHAR(2)      NOT NULL UNIQUE,
    name       VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- 2. states
CREATE TABLE states (
    id         SERIAL PRIMARY KEY,
    country_id INT          NOT NULL REFERENCES countries(id),
    code       VARCHAR(10)  NOT NULL,
    name       VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (country_id, code)
);

-- 3. cities
CREATE TABLE cities (
    id          SERIAL PRIMARY KEY,
    state_id    INT          NOT NULL REFERENCES states(id),
    name        VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- 4. departments
CREATE TABLE departments (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- 5. employees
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

-- 6. customers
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

-- 7. addresses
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

-- 8. categories
CREATE TABLE categories (
    id          SERIAL PRIMARY KEY,
    parent_id   INT          REFERENCES categories(id),
    name        VARCHAR(100) NOT NULL,
    slug        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- 9. brands
CREATE TABLE brands (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    slug        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    website_url VARCHAR(255),
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- 10. suppliers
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

-- 11. products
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

-- 12. product_variants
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

-- 13. inventory
CREATE TABLE inventory (
    id                SERIAL PRIMARY KEY,
    variant_id        INT         NOT NULL REFERENCES product_variants(id) UNIQUE,
    quantity          INT         NOT NULL DEFAULT 0,
    reserved_quantity INT         NOT NULL DEFAULT 0,
    reorder_threshold INT         NOT NULL DEFAULT 10,
    last_updated      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. coupons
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

-- 15. orders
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

-- 16. order_items
CREATE TABLE order_items (
    id          SERIAL PRIMARY KEY,
    order_id    INT           NOT NULL REFERENCES orders(id),
    variant_id  INT           NOT NULL REFERENCES product_variants(id),
    quantity    INT           NOT NULL,
    unit_price  NUMERIC(12,2) NOT NULL,
    total_price NUMERIC(12,2) NOT NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- 17. order_coupons
CREATE TABLE order_coupons (
    id               SERIAL PRIMARY KEY,
    order_id         INT           NOT NULL REFERENCES orders(id),
    coupon_id        INT           NOT NULL REFERENCES coupons(id),
    discount_applied NUMERIC(12,2) NOT NULL,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    UNIQUE (order_id, coupon_id)
);

-- 18. payments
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

-- 19. shipments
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

-- 20. reviews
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

-- Indexes
CREATE INDEX idx_orders_customer_id   ON orders(customer_id);
CREATE INDEX idx_orders_status        ON orders(status);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_brand_id    ON products(brand_id);
CREATE INDEX idx_reviews_product_id   ON reviews(product_id);
CREATE INDEX idx_shipments_order_id   ON shipments(order_id);
CREATE INDEX idx_payments_order_id    ON payments(order_id);
