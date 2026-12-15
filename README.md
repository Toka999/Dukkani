# Dukkani (دُكّاني) — Multi-Tenant Social Commerce SaaS
<p align="center">
  <img src="./Dukkani-logo.svg" alt="Dukkani logo" width="490">
</p>
**Dukkani** is an all-in-one, multi-tenant SaaS platform built for merchants selling through **Instagram, Facebook, and WhatsApp**. It replaces scattered DM threads and spreadsheets with a unified workspace to manage customers, track orders from inquiry to delivery, monitor finished product stock, and automatically calculate raw-material inventory requirements.

---

## Key Features

### Storefront & Operations (Frontend)
* **Unified Order Pipeline:** Visual order board and table views to move orders across `new`, `inprogress`, `ready`, `delivered`, `not_delivered`, and `cancelled` statuses.
* **Social-First Customer Directory:** Quick lookup and creation of buyers using Instagram/Facebook `@handles`, profile links, or Egyptian WhatsApp numbers.
* **Product & Recipe Builder:** Manage finished goods, set pricing, and link products to raw-material ingredients with automatic low-stock reorder alerts.
* **Payment & Chat Context:** Track payment states (`unpaid`, `deposite`, `fully`) and attach DM conversation notes (`chat_notes`) directly to each order.

### API & Business Logic (Backend)
* **Tenant-Isolated REST API:** JWT/session authentication with middleware enforcing `store_id` scoping on every request so merchants can only access their own store's data.
* **Transactional Order & Stock Processing:** Atomic database transactions for order creation, line-item pricing, and inventory deduction.
* **Input Validation & Security:** Bcrypt password hashing (`>= 60` chars) and strict payload validation aligned with database constraints.

### Data Layer (Database)
* **Strict Multi-Tenant Isolation:** Shared PostgreSQL schema with `store_id` foreign keys and composite unique constraints (`UNIQUE (store_id, ...)`).
* **Domain-Level Integrity:** Custom PostgreSQL `ENUM` types, regex `CHECK` constraints for Egyptian phone numbers/emails/social handles, non-negative numeric guards, and `ON DELETE RESTRICT` referential protection.
* **Query Optimization:** B-Tree indexes across all foreign keys for fast multi-tenant filtering and multi-table joins.

---

## System Architecture & Tech Stack

```text
┌──────────────────────┐      REST / JSON      ┌──────────────────────┐        SQL        ┌──────────────────────┐
│       Frontend       │ ◄───────────────────► │       Backend        │ ◄───────────────► │       Database       │
│  (React / Next.js)   │   JWT + Tenant Auth   │  (Node.js / Express) │   Connection Pool │     (PostgreSQL)     │
└──────────────────────┘                       └──────────────────────┘                   └──────────────────────┘
```

* **Frontend:** React / Next.js, TypeScript, Tailwind CSS *(update with your chosen FE stack)*
* **Backend:** Node.js, Express, `pg` (node-postgres), Bcrypt, JWT *(update with your chosen BE stack)*
* **Database:** PostgreSQL 14+

---

## Project Structure

```text
dukkani/
├── frontend/                  # Web dashboard application
│   ├── src/
│   │   ├── components/        # Reusable UI components (OrderBoard, StockAlert, etc.)
│   │   ├── pages/             # Dashboard, Orders, Customers, Products, Inventory
│   │   └── services/          # API client & auth state
│   └── package.json
│
├── backend/                   # REST API & business logic
│   ├── src/
│   │   ├── config/            # PostgreSQL pool & environment setup
│   │   ├── middleware/        # Auth & multi-tenant store_id guards
│   │   ├── routes/            # /auth, /customers, /orders, /products, /inventory
│   │   └── controllers/       # Request handling & SQL transactions
│   └── package.json
│
├── database/                  # PostgreSQL schema & seed scripts
│   ├── 01_schema.sql          # Custom ENUMs, tables, constraints, and FK indexes
│   └── 02_seed.sql            # Sample multi-tenant data for local development
│
├── .env.example               # Environment variable template
├── .gitignore                 # Excludes secrets, dependencies, and local dumps
└── README.md
```

---

## Database Schema Overview

```text
stores
 ├── customers ─────────┐
 ├── products ──────────┼──► order_items ◄── orders
 └── inventory_items ───┴──► products_ingredients
```

| Table | Role |
| :--- | :--- |
| `stores` | Merchant accounts, store names, and hashed credentials |
| `customers` | Per-store buyer profiles (`platform`, `social_account`, `phone`, `delivery_address`) |
| `products` | Finished products catalog, selling prices, and stock quantities |
| `inventory_items` | Raw materials, unit costs, measuring units (`kg`, `gm`, `liter`, `unit`, etc.), and reorder levels |
| `orders` | Order headers (`delivery_status`, `payment_status`, `checkout_cost`, `delivery_date`, `chat_notes`) |
| `order_items` | M:N junction linking orders to products, quantities, and snapshot `unit_price` |
| `products_ingredients` | M:N junction defining raw material recipes (`quantity_needed`) per product |

---

## Getting Started

### Prerequisites
* **Node.js** 18+
* **PostgreSQL** 14+

### 1. Clone & Configure Environment
```bash
git clone [https://github.com/your-username/dukkani.git](https://github.com/your-username/dukkani.git)
cd dukkani
cp .env.example .env
```
Update `.env` with your PostgreSQL credentials and JWT secret:
```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=dukkani_db
DB_USER=postgres
DB_PASSWORD=your_password_here
JWT_SECRET=your_jwt_secret_here
PORT=5000
```

### 2. Setup the Database
```bash
createdb dukkani_db
psql -d dukkani_db -f database/01_schema.sql
psql -d dukkani_db -f database/02_seed.sql
```

### 3. Run the Backend API
```bash
cd backend
npm install
npm run dev
```
*API runs on `http://localhost:5000`*

### 4. Run the Frontend App
```bash
cd frontend
npm install
npm run dev
```
*Frontend runs on `http://localhost:3000`*

---

## Core API Endpoints (Planned / Implemented)

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/auth/register` | Register a new merchant store |
| `POST` | `/api/auth/login` | Authenticate store owner & issue token |
| `GET` | `/api/orders` | List all orders for the authenticated store |
| `POST` | `/api/orders` | Create a new order with multiple line items |
| `PATCH` | `/api/orders/:id/status` | Update order delivery or payment status |
| `GET` | `/api/customers` | Search store customers by phone or social handle |
| `GET` | `/api/products` | List store products and recipe ingredients |
| `GET` | `/api/inventory` | View raw materials and low-stock reorder alerts |
