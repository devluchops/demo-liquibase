-- ============================================================
-- Demo Liquibase - Seed Data (run manually after 01-schema.sql)
-- ============================================================

SET search_path TO demo;

-- countries
INSERT INTO countries (code, name) VALUES
    ('US', 'United States'),
    ('CA', 'Canada'),
    ('MX', 'Mexico'),
    ('GB', 'United Kingdom'),
    ('DE', 'Germany');

-- states
INSERT INTO states (country_id, code, name) VALUES
    (1, 'CA',   'California'),
    (1, 'NY',   'New York'),
    (1, 'TX',   'Texas'),
    (1, 'FL',   'Florida'),
    (1, 'WA',   'Washington'),
    (2, 'ON',   'Ontario'),
    (2, 'BC',   'British Columbia'),
    (3, 'CDMX', 'Ciudad de Mexico'),
    (4, 'ENG',  'England'),
    (5, 'BY',   'Bavaria');

-- cities
INSERT INTO cities (state_id, name, postal_code) VALUES
    (1,  'Los Angeles',   '90001'),
    (1,  'San Francisco', '94102'),
    (1,  'San Diego',     '92101'),
    (2,  'New York City', '10001'),
    (2,  'Buffalo',       '14201'),
    (3,  'Houston',       '77001'),
    (3,  'Austin',        '78701'),
    (3,  'Dallas',        '75201'),
    (4,  'Miami',         '33101'),
    (4,  'Orlando',       '32801'),
    (5,  'Seattle',       '98101'),
    (5,  'Bellevue',      '98004'),
    (6,  'Toronto',       'M5H'),
    (6,  'Ottawa',        'K1A'),
    (7,  'Vancouver',     'V6B'),
    (8,  'Mexico City',   '06600'),
    (9,  'London',        'EC1A'),
    (9,  'Manchester',    'M1 1AE'),
    (10, 'Munich',        '80331'),
    (10, 'Berlin',        '10115');

-- departments
INSERT INTO departments (name, description) VALUES
    ('Sales',       'Customer acquisition and account management'),
    ('Operations',  'Order fulfillment and logistics'),
    ('Engineering', 'Product and platform development'),
    ('Marketing',   'Brand and demand generation'),
    ('Finance',     'Accounting and financial reporting');

-- employees
INSERT INTO employees (department_id, first_name, last_name, email, phone, hire_date, salary) VALUES
    (1, 'Alice',  'Johnson',   'alice.johnson@shop.com',   '+1-555-1001', '2020-03-15', 72000),
    (1, 'Bob',    'Martinez',  'bob.martinez@shop.com',    '+1-555-1002', '2021-06-01', 68000),
    (2, 'Carol',  'Williams',  'carol.williams@shop.com',  '+1-555-1003', '2019-11-20', 65000),
    (2, 'David',  'Brown',     'david.brown@shop.com',     '+1-555-1004', '2022-01-10', 63000),
    (3, 'Eva',    'Davis',     'eva.davis@shop.com',       '+1-555-1005', '2018-07-05', 95000),
    (3, 'Frank',  'Wilson',    'frank.wilson@shop.com',    '+1-555-1006', '2020-09-12', 88000),
    (4, 'Grace',  'Moore',     'grace.moore@shop.com',     '+1-555-1007', '2021-02-28', 75000),
    (4, 'Henry',  'Taylor',    'henry.taylor@shop.com',    '+1-555-1008', '2023-04-01', 70000),
    (5, 'Irene',  'Anderson',  'irene.anderson@shop.com',  '+1-555-1009', '2017-08-15', 82000),
    (5, 'James',  'Thomas',    'james.thomas@shop.com',    '+1-555-1010', '2022-10-03', 78000);

-- categories
INSERT INTO categories (parent_id, name, slug, description) VALUES
    (NULL, 'Electronics',    'electronics',     'Electronic devices and accessories'),
    (NULL, 'Clothing',       'clothing',        'Apparel for men, women and kids'),
    (NULL, 'Home & Garden',  'home-garden',     'Furniture, decor and outdoor'),
    (NULL, 'Sports',         'sports',          'Sporting goods and fitness'),
    (NULL, 'Books',          'books',           'Physical and digital books'),
    (1,    'Smartphones',    'smartphones',     'Mobile phones and accessories'),
    (1,    'Laptops',        'laptops',         'Portable computers'),
    (1,    'Audio',          'audio',           'Headphones, speakers and earbuds'),
    (2,    'Men''s Clothing','mens-clothing',   'Shirts, pants, shoes for men'),
    (2,    'Women''s Clothing','womens-clothing','Dresses, tops, shoes for women');

-- brands
INSERT INTO brands (name, slug, description, website_url) VALUES
    ('TechNova',   'technova',   'Premium consumer electronics',          'https://technova.example.com'),
    ('UrbanWear',  'urbanwear',  'Trendy urban streetwear',               'https://urbanwear.example.com'),
    ('HomeStyle',  'homestyle',  'Modern home furnishings',               'https://homestyle.example.com'),
    ('FitPro',     'fitpro',     'Professional fitness equipment',        'https://fitpro.example.com'),
    ('PageTurner', 'pageturner', 'Publisher of best-selling titles',      'https://pageturner.example.com'),
    ('SoundWave',  'soundwave',  'High-fidelity audio products',          'https://soundwave.example.com'),
    ('CloudBook',  'cloudbook',  'Lightweight laptops for professionals', 'https://cloudbook.example.com');

-- suppliers
INSERT INTO suppliers (country_id, name, email, phone, address) VALUES
    (1, 'Pacific Tech Distributors', 'orders@pactech.com',             '+1-800-2001', '1234 Silicon Ave, San Jose, CA'),
    (1, 'East Coast Apparel Co.',    'supply@ecapparel.com',           '+1-800-2002', '56 Fashion St, New York, NY'),
    (4, 'BritGoods Ltd.',            'procurement@britgoods.co.uk',    '+44-20-3001', '10 Trade Lane, London'),
    (5, 'EuroTech GmbH',             'sales@eurotech.de',              '+49-89-4001', 'Industriestr. 9, Munich'),
    (2, 'Maple Supply Inc.',         'orders@maplesupply.ca',          '+1-416-5001', '200 Commerce Blvd, Toronto');

-- products
INSERT INTO products (category_id, brand_id, supplier_id, sku, name, description, base_price) VALUES
    (6,  1, 1, 'TN-SP-001', 'TechNova X12 Smartphone',      '6.5" AMOLED, 256GB, 5G ready',              899.99),
    (6,  1, 1, 'TN-SP-002', 'TechNova X12 Pro Smartphone',  '6.7" AMOLED, 512GB, 5G + satellite',       1099.99),
    (7,  7, 4, 'CB-LT-001', 'CloudBook Air 14',             'Intel i5, 16GB RAM, 512GB SSD',              999.00),
    (7,  7, 4, 'CB-LT-002', 'CloudBook Pro 16',             'Intel i7, 32GB RAM, 1TB SSD',               1499.00),
    (8,  6, 1, 'SW-HP-001', 'SoundWave Studio Headphones',  'Noise-cancelling, 40hr battery',              299.99),
    (8,  6, 1, 'SW-EB-001', 'SoundWave Buds Pro',           'True wireless, ANC, IPX5',                    149.99),
    (9,  2, 2, 'UW-MS-001', 'UrbanWear Classic Tee',        '100% organic cotton, unisex',                  29.99),
    (9,  2, 2, 'UW-JP-001', 'UrbanWear Puffer Jacket',      'Water-repellent, lightweight insulation',      89.99),
    (10, 2, 2, 'UW-WD-001', 'UrbanWear Summer Dress',       'Floral pattern, midi length',                  59.99),
    (10, 2, 2, 'UW-BL-001', 'UrbanWear Blazer',             'Tailored fit, recycled fabric',               119.99),
    (3,  3, 3, 'HS-SF-001', 'HomeStyle Sofa 3-Seater',      'Premium fabric, solid wood frame',            899.00),
    (3,  3, 3, 'HS-DK-001', 'HomeStyle Standing Desk',      'Height-adjustable, 140x70cm',                 449.00),
    (3,  3, 3, 'HS-LM-001', 'HomeStyle Desk Lamp',          'LED, 3 color modes, USB-C charging',           49.99),
    (4,  4, 5, 'FP-YM-001', 'FitPro Yoga Mat',              '6mm thick, non-slip, eco TPE',                 39.99),
    (4,  4, 5, 'FP-KB-001', 'FitPro Kettlebell 16kg',       'Cast iron, powder-coated',                     59.99),
    (4,  4, 5, 'FP-TR-001', 'FitPro Treadmill T5',          'Foldable, 0-18km/h, 15 programs',            1299.00),
    (5,  5, 3, 'PT-BK-001', 'The Art of Clean Code',        'Bestseller on software craftsmanship',         34.99),
    (5,  5, 3, 'PT-BK-002', 'Data Engineering Fundamentals','Comprehensive guide to data pipelines',        44.99),
    (5,  5, 3, 'PT-BK-003', 'Cloud Architecture Patterns',  'Design patterns for AWS and Azure',            39.99),
    (5,  5, 3, 'PT-BK-004', 'The DevOps Handbook',          'Accelerate software delivery at scale',        49.99);

-- product_variants
INSERT INTO product_variants (product_id, sku, color, size, price) VALUES
    (1,  'TN-SP-001-BLK', 'Black',      NULL,         899.99),
    (1,  'TN-SP-001-WHT', 'White',      NULL,         899.99),
    (2,  'TN-SP-002-GRY', 'Gray',       NULL,        1099.99),
    (3,  'CB-LT-001-SLV', 'Silver',     NULL,         999.00),
    (4,  'CB-LT-002-SPC', 'Space Gray', NULL,        1499.00),
    (5,  'SW-HP-001-BLK', 'Black',      NULL,         299.99),
    (5,  'SW-HP-001-WHT', 'White',      NULL,         299.99),
    (6,  'SW-EB-001-BLK', 'Black',      NULL,         149.99),
    (7,  'UW-MS-001-S',   'White',      'S',           29.99),
    (7,  'UW-MS-001-M',   'White',      'M',           29.99),
    (7,  'UW-MS-001-L',   'Black',      'L',           29.99),
    (8,  'UW-JP-001-S',   'Navy',       'S',           89.99),
    (8,  'UW-JP-001-M',   'Navy',       'M',           89.99),
    (8,  'UW-JP-001-L',   'Black',      'L',           89.99),
    (9,  'UW-WD-001-S',   'Floral',     'S',           59.99),
    (9,  'UW-WD-001-M',   'Floral',     'M',           59.99),
    (10, 'UW-BL-001-S',   'Beige',      'S',          119.99),
    (10, 'UW-BL-001-M',   'Beige',      'M',          119.99),
    (11, 'HS-SF-001-GRY', 'Gray',       NULL,         899.00),
    (12, 'HS-DK-001-WHT', 'White',      NULL,         449.00),
    (13, 'HS-LM-001-BLK', 'Black',      NULL,          49.99),
    (14, 'FP-YM-001-BLU', 'Blue',       NULL,          39.99),
    (14, 'FP-YM-001-PRP', 'Purple',     NULL,          39.99),
    (15, 'FP-KB-001-STD', 'Black',      NULL,          59.99),
    (16, 'FP-TR-001-STD', 'Black',      NULL,        1299.00),
    (17, 'PT-BK-001-PB',  NULL,         'Paperback',   34.99),
    (17, 'PT-BK-001-HB',  NULL,         'Hardcover',   44.99),
    (18, 'PT-BK-002-PB',  NULL,         'Paperback',   44.99),
    (19, 'PT-BK-003-PB',  NULL,         'Paperback',   39.99),
    (20, 'PT-BK-004-PB',  NULL,         'Paperback',   49.99);

-- inventory (one row per variant, random stock)
INSERT INTO inventory (variant_id, quantity, reserved_quantity, reorder_threshold)
SELECT id,
       (RANDOM() * 200 + 10)::INT,
       (RANDOM() * 10)::INT,
       10
FROM product_variants;

-- coupons
INSERT INTO coupons (code, discount_type, discount_value, min_order_amount, max_uses, valid_from, valid_until) VALUES
    ('WELCOME10',  'percentage', 10.00,  50.00, 1000, '2024-01-01', '2026-12-31'),
    ('SAVE20',     'percentage', 20.00, 100.00,  500, '2025-01-01', '2025-12-31'),
    ('FLAT15',     'fixed',      15.00,  30.00, NULL, '2025-01-01', '2026-06-30'),
    ('TECH50',     'fixed',      50.00, 500.00,  200, '2025-03-01', '2025-09-30'),
    ('SUMMER25',   'percentage', 25.00, 150.00,  300, '2025-06-01', '2025-08-31'),
    ('BLACKFRI30', 'percentage', 30.00,  75.00, 2000, '2025-11-28', '2025-11-30'),
    ('FREESHIP',   'fixed',       9.99,   0.00, NULL, '2024-01-01', '2026-12-31'),
    ('VIP40',      'percentage', 40.00, 200.00,   50, '2025-01-01', '2025-12-31');

-- customers (80 records via generate_series)
INSERT INTO customers (first_name, last_name, email, phone, birth_date)
SELECT
    initcap(CASE (i % 20)
        WHEN 0  THEN 'james'     WHEN 1  THEN 'olivia'    WHEN 2  THEN 'liam'
        WHEN 3  THEN 'emma'      WHEN 4  THEN 'noah'      WHEN 5  THEN 'sophia'
        WHEN 6  THEN 'william'   WHEN 7  THEN 'ava'       WHEN 8  THEN 'benjamin'
        WHEN 9  THEN 'isabella'  WHEN 10 THEN 'lucas'     WHEN 11 THEN 'mia'
        WHEN 12 THEN 'henry'     WHEN 13 THEN 'charlotte' WHEN 14 THEN 'alexander'
        WHEN 15 THEN 'amelia'    WHEN 16 THEN 'mason'     WHEN 17 THEN 'harper'
        WHEN 18 THEN 'ethan'     WHEN 19 THEN 'evelyn'
    END),
    initcap(CASE (i % 15)
        WHEN 0  THEN 'smith'     WHEN 1  THEN 'johnson'   WHEN 2  THEN 'williams'
        WHEN 3  THEN 'brown'     WHEN 4  THEN 'jones'     WHEN 5  THEN 'garcia'
        WHEN 6  THEN 'miller'    WHEN 7  THEN 'davis'     WHEN 8  THEN 'rodriguez'
        WHEN 9  THEN 'martinez'  WHEN 10 THEN 'hernandez' WHEN 11 THEN 'lopez'
        WHEN 12 THEN 'gonzalez'  WHEN 13 THEN 'wilson'    WHEN 14 THEN 'anderson'
    END),
    'customer' || i || '@mail.com',
    '+1-555-' || LPAD(i::TEXT, 4, '0'),
    (DATE '1975-01-01' + (i * 97 || ' days')::INTERVAL)::DATE
FROM generate_series(1, 80) AS i;

-- addresses (one per customer)
INSERT INTO addresses (customer_id, city_id, street, postal_code, is_default)
SELECT
    i,
    (i % 20) + 1,
    (i * 7)::TEXT || ' Main Street',
    LPAD((10000 + i * 13)::TEXT, 5, '0'),
    TRUE
FROM generate_series(1, 80) AS i;

-- orders (120 orders)
INSERT INTO orders (customer_id, employee_id, status, subtotal, discount_amount, tax_amount, total, created_at)
SELECT
    (i % 80) + 1,
    CASE WHEN i % 5 = 0 THEN NULL ELSE (i % 10) + 1 END,
    CASE (i % 7)
        WHEN 0 THEN 'pending'
        WHEN 1 THEN 'confirmed'
        WHEN 2 THEN 'processing'
        WHEN 3 THEN 'shipped'
        WHEN 4 THEN 'delivered'
        WHEN 5 THEN 'delivered'
        WHEN 6 THEN 'cancelled'
    END,
    ROUND((RANDOM() * 900 + 50)::NUMERIC, 2),
    ROUND((RANDOM() * 30)::NUMERIC, 2),
    ROUND((RANDOM() * 80 + 5)::NUMERIC, 2),
    ROUND((RANDOM() * 1000 + 55)::NUMERIC, 2),
    NOW() - ((i * 3 || ' days')::INTERVAL)
FROM generate_series(1, 120) AS i;

-- order_items (~180 rows)
INSERT INTO order_items (order_id, variant_id, quantity, unit_price, total_price)
SELECT
    o.id,
    (o.id % 30) + 1,
    (o.id % 3) + 1,
    pv.price,
    ROUND(pv.price * ((o.id % 3) + 1), 2)
FROM orders o
JOIN product_variants pv ON pv.id = (o.id % 30) + 1;

INSERT INTO order_items (order_id, variant_id, quantity, unit_price, total_price)
SELECT
    o.id,
    ((o.id + 15) % 30) + 1,
    1,
    pv.price,
    pv.price
FROM orders o
JOIN product_variants pv ON pv.id = ((o.id + 15) % 30) + 1
WHERE o.id % 2 = 0;

-- payments (one per order)
INSERT INTO payments (order_id, method, status, amount, transaction_id, paid_at)
SELECT
    id,
    CASE (id % 5)
        WHEN 0 THEN 'credit_card'
        WHEN 1 THEN 'debit_card'
        WHEN 2 THEN 'paypal'
        WHEN 3 THEN 'bank_transfer'
        WHEN 4 THEN 'credit_card'
    END,
    CASE status
        WHEN 'delivered' THEN 'completed'
        WHEN 'shipped'   THEN 'completed'
        WHEN 'cancelled' THEN 'refunded'
        ELSE 'pending'
    END,
    total,
    'TXN-' || LPAD(id::TEXT, 8, '0'),
    CASE WHEN status IN ('delivered','shipped')
         THEN created_at + INTERVAL '1 hour'
         ELSE NULL END
FROM orders;

-- shipments (for non-pending/cancelled orders)
INSERT INTO shipments (order_id, address_id, carrier, tracking_number, status, shipped_at, estimated_delivery)
SELECT
    o.id,
    a.id,
    CASE (o.id % 3)
        WHEN 0 THEN 'FedEx'
        WHEN 1 THEN 'UPS'
        WHEN 2 THEN 'USPS'
    END,
    'SHIP-' || LPAD(o.id::TEXT, 8, '0'),
    CASE o.status
        WHEN 'shipped'   THEN 'shipped'
        WHEN 'delivered' THEN 'delivered'
        ELSE 'preparing'
    END,
    CASE WHEN o.status IN ('shipped','delivered')
         THEN o.created_at + INTERVAL '2 days'
         ELSE NULL END,
    (o.created_at + INTERVAL '7 days')::DATE
FROM orders o
JOIN addresses a ON a.customer_id = o.customer_id
WHERE o.status NOT IN ('pending','cancelled');

-- reviews (60 records)
INSERT INTO reviews (product_id, customer_id, rating, title, body, is_verified)
SELECT
    (i % 20) + 1,
    (i % 80) + 1,
    (i % 5) + 1,
    CASE (i % 5)
        WHEN 4 THEN 'Excellent product!'
        WHEN 3 THEN 'Very good, highly recommend'
        WHEN 2 THEN 'Good value for money'
        WHEN 1 THEN 'Decent but could be better'
        WHEN 0 THEN 'Not what I expected'
    END,
    CASE (i % 5)
        WHEN 4 THEN 'Exceeded my expectations. Build quality is outstanding and delivery was fast.'
        WHEN 3 THEN 'Really happy with this purchase. Works as described and looks great.'
        WHEN 2 THEN 'Solid product for the price. Nothing fancy but gets the job done.'
        WHEN 1 THEN 'It is okay. Some minor issues but nothing deal-breaking.'
        WHEN 0 THEN 'Product quality does not match the description. Disappointed.'
    END,
    i % 2 = 0
FROM generate_series(1, 60) AS i;

-- order_coupons (every 4th order gets a coupon)
INSERT INTO order_coupons (order_id, coupon_id, discount_applied)
SELECT
    id,
    (id % 8) + 1,
    ROUND((total * 0.10)::NUMERIC, 2)
FROM orders
WHERE id % 4 = 0;
