# Liquibase Demo — E-Commerce Database Version Control

This repository demonstrates how to use **Liquibase** to apply database version control to an existing PostgreSQL database, with a fully automated CI/CD pipeline via GitHub Actions.

---

## What is Liquibase?

Liquibase is an open-source database change management tool that lets you track, version, and deploy database changes the same way you manage application code — through version control.

![How Liquibase Works](https://images.ctfassets.net/pwh015rnjb4s/5A07800h2FrlaK8yfGqDQ6/5c123b64245c47edf2b244e2ba5cb9ba/how_liquibase_works_509x249.png)

Instead of manually running SQL scripts across environments, Liquibase tracks which changes have already been applied and only runs what's new.

---

## Core Concepts

### Changelog
The changelog is the file that lists all database changes in order. In this project we use a master YAML file that includes individual SQL files per version:

```
changelog/
├── db.changelog-master.yaml       ← master index
├── baseline/
│   └── 001-baseline.sql           ← existing schema registered (not executed)
├── v1.1.0/
│   └── 001-add-product-tags.sql
├── v1.2.0/
│   ├── 001-customer-wishlist.sql
│   └── 002-seed-and-views.sql
├── v1.3.0/
│   └── 001-discount-rules.sql
└── v1.4.0/
    └── 001-audit-log.sql
```

### Changeset
Each unit of change. Liquibase tracks every changeset by `author:id` in a table called `DATABASECHANGELOG` and never runs the same changeset twice.

```sql
--changeset luisvalencia:v1.2.0-create-wishlist
CREATE TABLE wishlists (
    id          SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id),
    name        VARCHAR(100) NOT NULL DEFAULT 'My Wishlist',
    is_public   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE wishlists;
```

### DATABASECHANGELOG Table
Liquibase creates this table automatically in your database. It records every applied changeset:

| ID | AUTHOR | FILENAME | DATEEXECUTED | MD5SUM |
|---|---|---|---|---|
| baseline-countries | luisvalencia | baseline/001-baseline.sql | 2026-04-15 | 8:abc... |
| v1.2.0-create-wishlist | luisvalencia | v1.2.0/001-customer-wishlist.sql | 2026-04-16 | 8:def... |

### Rollback
Every changeset in this project defines an explicit rollback. Liquibase executes them in reverse order when you roll back.

```sql
--changeset luisvalencia:v1.3.0-add-discount-price-to-variants
ALTER TABLE product_variants ADD COLUMN discount_price NUMERIC(12,2);
--rollback ALTER TABLE product_variants DROP COLUMN discount_price;
```

---

## Database Schema

This demo uses a 20-table e-commerce domain:

```
countries → states → cities
                          ↓
departments → employees   customers → addresses
                    ↓          ↓
categories          orders ←───┘
brands      →  products → product_variants → inventory
suppliers       ↓
             order_items
             order_coupons ← coupons
             payments
             shipments
             reviews
```

**Changelog versions track these additions on top of the base schema:**

| Version | Changes |
|---|---|
| `baseline` | 20 tables registered (already existed, not executed) |
| `v1.1.0` | Product tagging system + `weight_kg` column |
| `v1.2.0` | Wishlists, notifications, loyalty points, 3 views |
| `v1.3.0` | Discount rules, price history, sale views |
| `v1.4.0` | Audit log, login history, soft delete, suspicious login view |

---

## CI/CD Pipeline

![Database CI/CD](https://cdn.prod.website-files.com/65c3a844357606c1b08a1e98/6679f2766602fd5347cbccfe_AD_4nXc03VPjXoQsxo6ke_ty0npQLwubd8dMJUcDrL5KtvFXU3lrCz4E4JN7snhtJEWKfB6p7zcZiFvEGJXi1q6cVgSUoGZ5x5B72MOV0eYXm9A3F7TFeiIafhg2QnEyKJ6xyQQqx-8ph170hdGY2U-emP0JuWw.png)

The GitHub Actions workflow (`.github/workflows/liquibase.yml`) runs automatically on every push to `main` that touches the `changelog/` folder.

### Automatic flow (push to main)

```
Push to main
     │
     ▼
┌─────────────┐     fail     ┌──────────────┐
│   validate  │ ────────────▶│  ✗ blocked   │
│   + status  │              └──────────────┘
└─────────────┘
     │ pass
     ▼
┌─────────────┐
│   update    │  ← applies pending changesets
└─────────────┘
     │
     ▼
┌─────────────────────────┐
│  tag deploy-{git-sha}   │  ← marks rollback point
└─────────────────────────┘
```

### Manual operations (workflow_dispatch)

You can trigger any operation manually from **Actions → Liquibase Migrations → Run workflow**:

| Operation | Description |
|---|---|
| `update` | Apply all pending changesets |
| `status` | Show pending changesets without applying |
| `validate` | Check changelog syntax and integrity |
| `changelog-sync` | Mark all changesets as applied without executing (baseline setup) |
| `rollback-count` | Roll back the last N changesets |
| `rollback` | Roll back to a specific tag |
| `tag` | Create a manual tag at current state |

---

## Getting Started

### Prerequisites
- Docker (for running Liquibase locally)
- PostgreSQL database (this demo uses [Neon](https://neon.tech))

### 1. Initialize the database (one time)

Run the initial scripts manually in your database:

```bash
psql $DATABASE_URL -f scripts/01-schema.sql
psql $DATABASE_URL -f scripts/02-seed.sql
```

### 2. Configure local credentials

```bash
cp liquibase.properties.example liquibase.properties
# Edit liquibase.properties with your DB credentials
```

### 3. Register the baseline

Tell Liquibase the initial schema already exists and should not be re-executed:

```bash
docker run --rm \
  -v $(pwd):/liquibase/workspace \
  -w /liquibase/workspace \
  liquibase/liquibase:4.29 \
  --url="jdbc:postgresql://your-host/your-db?sslmode=require" \
  --username=your_user \
  --password=your_password \
  --changeLogFile=changelog/db.changelog-master.yaml \
  changelog-sync
```

Or trigger `changelog-sync` from **GitHub Actions → Run workflow**.

### 4. Apply changes

```bash
docker run --rm \
  -v $(pwd):/liquibase/workspace \
  -w /liquibase/workspace \
  liquibase/liquibase:4.29 \
  --url="jdbc:postgresql://your-host/your-db?sslmode=require" \
  --username=your_user \
  --password=your_password \
  --changeLogFile=changelog/db.changelog-master.yaml \
  update
```

---

## GitHub Actions Setup

Add these secrets to your repository (**Settings → Secrets and variables → Actions**):

| Secret | Value |
|---|---|
| `DB_USERNAME` | Your database username |
| `DB_PASSWORD` | Your database password |

The `DB_URL` is defined directly in the workflow file as it contains no sensitive data.

---

## Adding a New Database Change

1. Create a new file under the appropriate version folder:

```bash
changelog/v1.5.0/001-my-change.sql
```

2. Write your changeset with rollback:

```sql
--liquibase formatted sql

--changeset yourname:v1.5.0-my-change
ALTER TABLE products ADD COLUMN rating_avg NUMERIC(3,2);
--rollback ALTER TABLE products DROP COLUMN rating_avg;
```

3. Register it in the master changelog:

```yaml
# changelog/db.changelog-master.yaml
- include:
    file: changelog/v1.5.0/001-my-change.sql
```

4. Open a PR to `main` — the pipeline validates and applies it automatically on merge.

---

## Rollback Examples

Roll back the last 3 changesets:
> Actions → Run workflow → `rollback-count` → count: `3`

Roll back to a specific deployment:
> Actions → Run workflow → `rollback` → tag: `deploy-abc1234`

Roll back locally:
```bash
docker run --rm \
  -v $(pwd):/liquibase/workspace \
  -w /liquibase/workspace \
  liquibase/liquibase:4.29 \
  --url="..." --username="..." --password="..." \
  --changeLogFile=changelog/db.changelog-master.yaml \
  rollback-count 3
```

---

## Project Structure

```
demo-liquibase/
├── .github/
│   └── workflows/
│       └── liquibase.yml          ← CI/CD pipeline
├── changelog/
│   ├── db.changelog-master.yaml   ← master changelog index
│   ├── baseline/                  ← initial schema (changelogSync only)
│   ├── v1.1.0/                    ← product tags
│   ├── v1.2.0/                    ← wishlist & notifications
│   ├── v1.3.0/                    ← discount rules
│   └── v1.4.0/                    ← audit log
├── scripts/
│   ├── 01-schema.sql              ← initial DDL (run once manually)
│   └── 02-seed.sql                ← initial data (run once manually)
├── liquibase.properties.example   ← local config template
└── README.md
```

---

## Tech Stack

| Tool | Purpose |
|---|---|
| [Liquibase 4.29](https://www.liquibase.com) | Database change management |
| [PostgreSQL 16](https://www.postgresql.org) | Database engine |
| [Neon](https://neon.tech) | Serverless PostgreSQL (free tier) |
| [GitHub Actions](https://github.com/features/actions) | CI/CD pipeline |
| [Docker](https://www.docker.com) | Liquibase runtime |
