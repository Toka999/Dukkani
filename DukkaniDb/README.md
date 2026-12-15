# Dukkani — Database Layer

PostgreSQL schema, constraints, indexes, and seed data powering the **Dukkani** multi-tenant social commerce SaaS.

---

## Entity Relationship Diagram (ERD)

> **Full ERD File:** [View Dukkani ERD](./Dukkani%20ERD_2026-12-12T13_58_32.472Z.md)

![Dukkani database ERD](./dukkani-erd.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
%%{init: {
  'theme': 'base',
  'themeVariables': {
    'darkMode': true,
    'background': '#0a1018',
    'primaryColor': '#06384a',
    'primaryTextColor': '#ffffff',
    'primaryBorderColor': '#1d7f99',
    'lineColor': '#22b8d6',
    'attributeBackgroundColorOdd': '#0f1a26',
    'attributeBackgroundColorEven': '#132232',
    'textColor': '#e3ebf3'
  }
}}%%
erDiagram
    STORES ||--o{ CUSTOMERS : "has"
    STORES ||--o{ PRODUCTS : "owns"
    STORES ||--o{ INVENTORY_ITEMS : "tracks"
    STORES ||--o{ ORDERS : "manages"
    CUSTOMERS ||--o{ ORDERS : "places"
    ORDERS ||--|{ ORDER_ITEMS : "contains"
    PRODUCTS ||--o{ ORDER_ITEMS : "included in"
    PRODUCTS ||--o{ PRODUCTS_INGREDIENTS : "requires"
    INVENTORY_ITEMS ||--o{ PRODUCTS_INGREDIENTS : "used in"

    STORES {
        serial id PK
        text store_name UK
        varchar store_owner_name
        varchar email UK
        varchar owner_password
        varchar phone UK
        timestamptz created_at
    }

    CUSTOMERS {
        serial id PK
        int store_id FK
        varchar customer_name
        varchar email
        varchar phone
        varchar delivery_address
        order_platform platform
        varchar social_account
    }

    PRODUCTS {
        serial id PK
        int store_id FK
        text product_name
        numeric price
        int quantity_in_stock
        int quantity_required
    }

    INVENTORY_ITEMS {
        serial id PK
        int store_id FK
        text inventory_item_name
        numeric price_per_unit
        measuring_unit measuring_unit
        numeric quantity_in_stock
        numeric reorder_level
    }

    ORDERS {
        serial id PK
        int customer_id FK
        int store_id FK
        delivery_status delivery_status
        paid payment_status
        numeric checkout_cost
        timestamptz created_at
        timestamptz delivery_date
        text chat_notes
    }

    ORDER_ITEMS {
        serial id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
    }

    PRODUCTS_INGREDIENTS {
        serial id PK
        int inventory_item_id FK
        int product_id FK
        numeric quantity_needed
    }
```

</details>

---

## Files in This Directory

| File | Description |
| :--- | :--- |
| [`01_schema.sql`](./01_schema.sql) | Custom `ENUM` types, tables, multi-tenant composite `UNIQUE` keys, regex `CHECK` constraints, and foreign key indexes |
| [`02_seed.sql`](./02_seed.sql) | Sample multi-tenant stores, customers, products, inventory items, and orders for local testing |
| [`Dukkani ERD_2026-12-12T13_58_32.472Z.md`](./Dukkani%20ERD_2026-12-12T13_58_32.472Z.md) | Detailed ERD specification |

---

## Key Design Decisions

* **Multi-Tenant Isolation:** Every domain table carries a `store_id` foreign key, and uniqueness rules (`UNIQUE (store_id, ...)`) are scoped per store so separate merchants never collide.
* **Custom Domain Types:** Uses PostgreSQL `ENUM` types (`DELIVERY_STATUS`, `ORDER_PLATFORM`, `PAID`, `MEASURING_UNIT`) to enforce valid application states at the database level.
* **Data & Format Validation:** Enforces Egyptian mobile numbers (`010`/`011`/`012`/`015`), `@gmail.com` addresses, social handles/URLs, and non-negative monetary/stock values via `CHECK` constraints.
* **Referential Protection:** Uses `ON DELETE RESTRICT` across all foreign keys to prevent accidental deletion of records tied to historical orders.
* **Index Coverage:** Explicit B-Tree indexes on all foreign keys (`store_id`, `customer_id`, `order_id`, `product_id`, `inventory_item_id`) for fast multi-tenant filtering and `JOIN` performance.

---

## Setup & Execution

```bash
# 1. Create the database
createdb dukkani_db

# 2. Apply schema, constraints, and indexes
psql -d dukkani_db -f 01_schema.sql

# 3. Populate sample test data
psql -d dukkani_db -f 02_seed.sql
```