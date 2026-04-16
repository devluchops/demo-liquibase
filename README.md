# Demo Liquibase — Control de Versiones para Base de Datos E-Commerce

Este repositorio demuestra cómo usar **Liquibase** para aplicar control de versiones a una base de datos PostgreSQL existente, con un pipeline CI/CD completamente automatizado mediante GitHub Actions.

---

## ¿Qué es Liquibase?

Liquibase es una herramienta open-source de gestión de cambios en bases de datos. Permite rastrear, versionar y desplegar cambios de BD de la misma forma en que se gestiona el código fuente — a través del control de versiones.

![Cómo funciona Liquibase](https://images.ctfassets.net/pwh015rnjb4s/5A07800h2FrlaK8yfGqDQ6/5c123b64245c47edf2b244e2ba5cb9ba/how_liquibase_works_509x249.png)

En lugar de ejecutar scripts SQL manualmente en cada ambiente, Liquibase registra qué cambios ya fueron aplicados y solo ejecuta los que son nuevos.

---

## Conceptos Clave

### Changelog
Es el archivo que lista todos los cambios de la base de datos en orden. En este proyecto usamos un archivo YAML maestro que incluye archivos SQL individuales por versión:

```
changelog/
├── db.changelog-master.yaml       ← índice maestro
├── baseline/
│   └── 001-baseline.sql           ← esquema existente registrado (no se ejecuta)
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
Es la unidad mínima de cambio. Liquibase rastrea cada changeset por `autor:id` en una tabla llamada `DATABASECHANGELOG` y nunca ejecuta el mismo changeset dos veces.

```sql
--changeset luisvalencia:v1.2.0-create-wishlist
CREATE TABLE wishlists (
    id          SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id),
    name        VARCHAR(100) NOT NULL DEFAULT 'Mi Lista',
    is_public   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--rollback DROP TABLE wishlists;
```

### Tabla DATABASECHANGELOG
Liquibase la crea automáticamente en tu base de datos. Registra cada changeset aplicado:

| ID | AUTHOR | FILENAME | DATEEXECUTED | MD5SUM |
|---|---|---|---|---|
| baseline-countries | luisvalencia | baseline/001-baseline.sql | 2026-04-15 | 8:abc... |
| v1.2.0-create-wishlist | luisvalencia | v1.2.0/001-customer-wishlist.sql | 2026-04-16 | 8:def... |

### Rollback
Cada changeset en este proyecto define un rollback explícito. Liquibase los ejecuta en orden inverso al hacer rollback.

```sql
--changeset luisvalencia:v1.3.0-add-discount-price
ALTER TABLE product_variants ADD COLUMN discount_price NUMERIC(12,2);
--rollback ALTER TABLE product_variants DROP COLUMN discount_price;
```

---

## Esquema de la Base de Datos

Esta demo usa un dominio e-commerce con 20 tablas:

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

**Las versiones del changelog agregan lo siguiente sobre el esquema base:**

| Versión | Cambios |
|---|---|
| `baseline` | 20 tablas registradas (ya existían, no se ejecutan) |
| `v1.1.0` | Sistema de etiquetas de productos + columna `weight_kg` |
| `v1.2.0` | Wishlists, notificaciones, puntos de lealtad, 3 vistas |
| `v1.3.0` | Reglas de descuento, historial de precios, 2 vistas |
| `v1.4.0` | Auditoría, historial de logins, soft delete, 2 vistas |

---

## Pipeline CI/CD

![Database CI/CD](https://cdn.prod.website-files.com/65c3a844357606c1b08a1e98/6679f2766602fd5347cbccfe_AD_4nXc03VPjXoQsxo6ke_ty0npQLwubd8dMJUcDrL5KtvFXU3lrCz4E4JN7snhtJEWKfB6p7zcZiFvEGJXi1q6cVgSUoGZ5x5B72MOV0eYXm9A3F7TFeiIafhg2QnEyKJ6xyQQqx-8ph170hdGY2U-emP0JuWw.png)

El workflow de GitHub Actions (`.github/workflows/liquibase.yml`) se ejecuta automáticamente en cada push a `main` que modifique archivos dentro de `changelog/`.

### Flujo automático (push a main)

```
Push a main
     │
     ▼
┌─────────────┐    falla     ┌──────────────┐
│   validate  │ ────────────▶│  ✗ bloqueado │
│   + status  │              └──────────────┘
└─────────────┘
     │ pasa
     ▼
┌─────────────┐
│   update    │  ← aplica los changesets pendientes
└─────────────┘
     │
     ▼
┌──────────────────────────┐
│  tag deploy-{git-sha}    │  ← marca punto de rollback
└──────────────────────────┘
```

### Operaciones manuales (workflow_dispatch)

Desde **Actions → Liquibase Migrations → Run workflow** se puede lanzar cualquier operación:

| Operación | Descripción |
|---|---|
| `update` | Aplica todos los changesets pendientes |
| `status` | Muestra qué changesets están pendientes sin aplicarlos |
| `validate` | Verifica la sintaxis e integridad del changelog |
| `changelog-sync` | Marca todos los changesets como aplicados sin ejecutarlos (setup de baseline) |
| `rollback-count` | Revierte los últimos N changesets |
| `rollback` | Revierte hasta un tag específico |
| `tag` | Crea un tag manual en el estado actual |

---

## Cómo Empezar

### Requisitos
- Docker (para ejecutar Liquibase localmente)
- Base de datos PostgreSQL (esta demo usa [Neon](https://neon.tech))

### 1. Inicializar la base de datos (una sola vez)

Ejecutar los scripts iniciales manualmente en tu base de datos:

```bash
psql $DATABASE_URL -f scripts/01-schema.sql
psql $DATABASE_URL -f scripts/02-seed.sql
```

### 2. Configurar credenciales locales

```bash
cp liquibase.properties.example liquibase.properties
# Editar liquibase.properties con tus credenciales
```

### 3. Registrar el baseline

Indicarle a Liquibase que el esquema inicial ya existe y no debe ejecutarse nuevamente:

```bash
docker run --rm \
  -v $(pwd):/liquibase/workspace \
  -w /liquibase/workspace \
  liquibase/liquibase:4.29 \
  --url="jdbc:postgresql://tu-host/tu-db?sslmode=require" \
  --username=tu_usuario \
  --password=tu_password \
  --changeLogFile=changelog/db.changelog-master.yaml \
  changelog-sync
```

O disparar `changelog-sync` desde **GitHub Actions → Run workflow**.

### 4. Aplicar cambios

```bash
docker run --rm \
  -v $(pwd):/liquibase/workspace \
  -w /liquibase/workspace \
  liquibase/liquibase:4.29 \
  --url="jdbc:postgresql://tu-host/tu-db?sslmode=require" \
  --username=tu_usuario \
  --password=tu_password \
  --changeLogFile=changelog/db.changelog-master.yaml \
  update
```

---

## Configuración de GitHub Actions

Agregar estos secrets en el repositorio (**Settings → Secrets and variables → Actions**):

| Secret | Valor |
|---|---|
| `DB_USERNAME` | Usuario de la base de datos |
| `DB_PASSWORD` | Contraseña de la base de datos |

La `DB_URL` está definida directamente en el archivo del workflow ya que no contiene datos sensibles.

---

## Cómo Agregar un Nuevo Cambio

1. Crear un nuevo archivo en la carpeta de la versión correspondiente:

```bash
changelog/v1.5.0/001-mi-cambio.sql
```

2. Escribir el changeset con su rollback:

```sql
--liquibase formatted sql

--changeset tunombre:v1.5.0-mi-cambio
ALTER TABLE products ADD COLUMN rating_avg NUMERIC(3,2);
--rollback ALTER TABLE products DROP COLUMN rating_avg;
```

3. Registrarlo en el changelog maestro:

```yaml
# changelog/db.changelog-master.yaml
- include:
    file: changelog/v1.5.0/001-mi-cambio.sql
```

4. Abrir un PR hacia `main` — el pipeline valida y aplica el cambio automáticamente al hacer merge.

---

## Ejemplos de Rollback

Revertir los últimos 3 changesets:
> Actions → Run workflow → `rollback-count` → count: `3`

Revertir hasta un deployment específico:
> Actions → Run workflow → `rollback` → tag: `deploy-abc1234`

Revertir localmente:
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

## Trabajo en Equipo y Conflictos

Cuando dos personas trabajan en requerimientos distintos en paralelo, cada una crea su propia feature branch con su propio changelog. El único archivo que puede generar conflicto es `db.changelog-master.yaml` si ambas lo modifican al mismo tiempo.

La solución es hacer rebase antes del merge:

```bash
git fetch origin
git rebase origin/main
# resolver conflicto en db.changelog-master.yaml si existe
git push origin feature/mi-rama --force-with-lease
```

**Regla importante:** el orden de los changesets en el master changelog debe respetarse. Nunca reordenar changesets que ya fueron aplicados en producción.

---

## Estructura del Proyecto

```
demo-liquibase/
├── .github/
│   └── workflows/
│       └── liquibase.yml          ← pipeline CI/CD
├── changelog/
│   ├── db.changelog-master.yaml   ← índice maestro del changelog
│   ├── baseline/                  ← esquema inicial (solo changelogSync)
│   ├── v1.1.0/                    ← etiquetas de productos
│   ├── v1.2.0/                    ← wishlist y notificaciones
│   ├── v1.3.0/                    ← reglas de descuento
│   └── v1.4.0/                    ← auditoría
├── scripts/
│   ├── 01-schema.sql              ← DDL inicial (ejecutar una vez a mano)
│   └── 02-seed.sql                ← datos iniciales (ejecutar una vez a mano)
├── liquibase.properties.example   ← plantilla de configuración local
└── README.md
```

---

## Stack Tecnológico

| Herramienta | Propósito |
|---|---|
| [Liquibase 4.29](https://www.liquibase.com) | Gestión de cambios de base de datos |
| [PostgreSQL 16](https://www.postgresql.org) | Motor de base de datos |
| [Neon](https://neon.tech) | PostgreSQL serverless (capa gratuita) |
| [GitHub Actions](https://github.com/features/actions) | Pipeline CI/CD |
| [Docker](https://www.docker.com) | Runtime de Liquibase |
