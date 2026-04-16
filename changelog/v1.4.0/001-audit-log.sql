--liquibase formatted sql
-- ============================================================
-- v1.4.0 - Auditoria de operaciones criticas
-- ============================================================

--changeset luisvalencia:v1.4.0-create-audit-log
CREATE TABLE audit_log (
    id          BIGSERIAL    PRIMARY KEY,
    table_name  VARCHAR(100) NOT NULL,
    record_id   INT          NOT NULL,
    action      VARCHAR(10)  NOT NULL CHECK (action IN ('INSERT','UPDATE','DELETE')),
    changed_by  INT          REFERENCES employees(id),
    old_data    JSONB,
    new_data    JSONB,
    ip_address  VARCHAR(45),
    user_agent  VARCHAR(255),
    occurred_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE audit_log;

--changeset luisvalencia:v1.4.0-create-login-history
CREATE TABLE login_history (
    id          BIGSERIAL   PRIMARY KEY,
    customer_id INT         NOT NULL REFERENCES customers(id),
    ip_address  VARCHAR(45),
    user_agent  VARCHAR(255),
    status      VARCHAR(10) NOT NULL CHECK (status IN ('success','failed','blocked')),
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE login_history;

--changeset luisvalencia:v1.4.0-add-deleted-at-to-products
ALTER TABLE products  ADD COLUMN deleted_at TIMESTAMPTZ;
ALTER TABLE customers ADD COLUMN deleted_at TIMESTAMPTZ;
--rollback ALTER TABLE customers DROP COLUMN deleted_at; ALTER TABLE products DROP COLUMN deleted_at;

--changeset luisvalencia:v1.4.0-indexes-audit
CREATE INDEX idx_audit_log_table_record  ON audit_log(table_name, record_id);
CREATE INDEX idx_audit_log_occurred_at   ON audit_log(occurred_at DESC);
CREATE INDEX idx_login_history_customer  ON login_history(customer_id, occurred_at DESC);
--rollback DROP INDEX idx_login_history_customer; DROP INDEX idx_audit_log_occurred_at; DROP INDEX idx_audit_log_table_record;

--changeset luisvalencia:v1.4.0-seed-audit-log
INSERT INTO audit_log (table_name, record_id, action, changed_by, old_data, new_data, ip_address)
SELECT
    CASE (i % 4)
        WHEN 0 THEN 'orders'
        WHEN 1 THEN 'products'
        WHEN 2 THEN 'customers'
        WHEN 3 THEN 'payments'
    END,
    (i % 80) + 1,
    CASE (i % 3)
        WHEN 0 THEN 'UPDATE'
        WHEN 1 THEN 'INSERT'
        WHEN 2 THEN 'DELETE'
    END,
    CASE WHEN i % 5 = 0 THEN NULL ELSE (i % 10) + 1 END,
    CASE WHEN i % 3 = 0
         THEN jsonb_build_object('status', 'pending',  'total', (100 + i * 5)::TEXT)
         ELSE NULL END,
    CASE WHEN i % 3 != 2
         THEN jsonb_build_object('status', 'confirmed', 'total', (105 + i * 5)::TEXT)
         ELSE NULL END,
    '192.168.' || (i % 255) || '.' || (i % 100 + 1)
FROM generate_series(1, 150) AS i;
--rollback DELETE FROM audit_log;

--changeset luisvalencia:v1.4.0-seed-login-history
INSERT INTO login_history (customer_id, ip_address, user_agent, status, occurred_at)
SELECT
    (i % 80) + 1,
    '10.0.' || (i % 255) || '.' || (i % 254 + 1),
    CASE (i % 3)
        WHEN 0 THEN 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0)'
        WHEN 1 THEN 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'
        WHEN 2 THEN 'Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0)'
    END,
    CASE (i % 10)
        WHEN 9 THEN 'failed'
        WHEN 8 THEN 'blocked'
        ELSE       'success'
    END,
    NOW() - ((i * 2 || ' hours')::INTERVAL)
FROM generate_series(1, 200) AS i;
--rollback DELETE FROM login_history;

--changeset luisvalencia:v1.4.0-view-audit-summary
CREATE OR REPLACE VIEW vw_audit_summary AS
SELECT
    table_name,
    action,
    COUNT(*)                                    AS total_operations,
    COUNT(DISTINCT record_id)                   AS unique_records,
    COUNT(DISTINCT changed_by)                  AS unique_operators,
    MIN(occurred_at)                            AS first_occurrence,
    MAX(occurred_at)                            AS last_occurrence
FROM audit_log
GROUP BY table_name, action
ORDER BY table_name, action;
--rollback DROP VIEW vw_audit_summary;

--changeset luisvalencia:v1.4.0-view-suspicious-logins
CREATE OR REPLACE VIEW vw_suspicious_logins AS
SELECT
    c.id                                        AS customer_id,
    c.first_name || ' ' || c.last_name         AS customer_name,
    c.email,
    COUNT(*) FILTER (WHERE lh.status = 'failed')   AS failed_attempts,
    COUNT(*) FILTER (WHERE lh.status = 'blocked')  AS blocked_attempts,
    COUNT(*) FILTER (WHERE lh.status = 'success')  AS successful_logins,
    MAX(lh.occurred_at)                         AS last_attempt,
    COUNT(DISTINCT lh.ip_address)               AS distinct_ips
FROM login_history lh
JOIN customers c ON c.id = lh.customer_id
GROUP BY c.id, c.first_name, c.last_name, c.email
HAVING COUNT(*) FILTER (WHERE lh.status IN ('failed','blocked')) > 0
ORDER BY failed_attempts DESC;
--rollback DROP VIEW vw_suspicious_logins;
