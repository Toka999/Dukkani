CREATE TYPE DELIVERY_STATUS AS  ENUM ('delivered','cancelled','not_delivered','new','inprogress','ready');
CREATE TYPE ORDER_PLATFORM AS ENUM ('instagram','facebook','whatsapp','other');
CREATE TYPE PAID AS ENUM ('fully','deposite','unpaid');
CREATE TYPE MEASURING_UNIT AS ENUM ('kg','gm','mg','liter','ml','m','km','m2','m3','cm','unit');


/*STORE TABLE SCHEMA*/
CREATE TABLE stores (
    id SERIAL PRIMARY KEY  ,
    store_name TEXT UNIQUE NOT NULL,
    store_owner_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) CHECK (email ~* '^[A-Za-z0-9._%+-]+@gmail\.com$') UNIQUE NOT NULL,
    owner_password VARCHAR UNIQUE NOT NULL CHECK(LENGTH(owner_password) >=60),
    phone VARCHAR(255) UNIQUE NOT NULL CHECK(phone ~ '^01[0125][0-9]{8}$'),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

/*CUSTOMERS TABLE SCHEMA*/
CREATE TABLE customers (
    id SERIAL PRIMARY KEY ,
    store_id INTEGER NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    customer_name VARCHAR(255) NOT NULL ,
    email VARCHAR(255) NOT NULL  CHECK(email ~* '^[A-Za-z0-9._%+-]+@gmail\.com$'),
    phone VARCHAR(255)  NOT NULL CHECK(phone ~ '^01[0125][0-9]{8}$'),
    delivery_address VARCHAR(255) NOT NULL,
    platform ORDER_PLATFORM NOT NULL,
    social_account VARCHAR(255) NOT NULL  CHECK(social_account ~ '^(01[0125][0-9]{8}|\+201[0125][0-9]{8}|@?[A-Za-z0-9._]{2,50}|https?://(www\.)?(instagram\.com|facebook\.com|fb\.com|wa\.me)/[A-Za-z0-9._/?=&%-]+)$'),
    UNIQUE(store_id,email),
    UNIQUE(store_id,phone),
    UNIQUE(store_id,social_account)
);

/*ORDERS TABLE SCHEMA*/
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
    store_id INTEGER NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    delivery_status DELIVERY_STATUS NOT NULL ,
    payment_status PAID NOT NULL,
    checkout_cost NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (checkout_cost>=0), 
    created_at TIMESTAMPTZ DEFAULT NOW(),
    delivery_date TIMESTAMPTZ ,
    chat_notes TEXT
);

/*PRODUCTS TABLE SCHEMA*/
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    product_name TEXT NOT NULL ,
    price NUMERIC (10,2) NOT NULL DEFAULT 0 CHECK(price >=0),
    quantity_in_stock INTEGER NOT NULL DEFAULT 0 CHECK(quantity_in_stock >=0),
    quantity_required INTEGER NOT NULL DEFAULT 0 CHECK(quantity_required >=0),
    UNIQUE (store_id,product_name)
);

/*INVENTORY_ITEMS TABLE SCHEMA*/
CREATE TABLE inventory_items(
    id SERIAL PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES stores(id) ON DELETE RESTRICT,
    inventory_item_name TEXT NOT NULL,
    price_per_unit NUMERIC (10,2) NOT NULL DEFAULT 0 CHECK(price_per_unit >=0) ,
    measuring_unit MEASURING_UNIT NOT NULL,
    quantity_in_stock NUMERIC (10,2) NOT NULL DEFAULT 0 CHECK(quantity_in_stock >=0),
    reorder_level NUMERIC (10,2) NOT NULL DEFAULT 1 CHECK(reorder_level >0),
    UNIQUE(store_id,inventory_item_name)
);


/*JUNCTION TABLES*/


/*ORDER-PRODUCTS*/
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL DEFAULT 1 CHECK(quantity >0) ,
    unit_price NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK(unit_price >=0) 
);


/*PRODUCTS - INVENTORY ITEMS*/
CREATE TABLE products_ingredients(
    id SERIAL PRIMARY KEY ,
    inventory_item_id INTEGER NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity_needed NUMERIC (10,2) NOT NULL DEFAULT 1 CHECK(quantity_needed>0),
    UNIQUE(product_id, inventory_item_id)
);


/*Indexes for basic fk searching*/


/*
    B-tree indexing--->comaprison operators, join range queries and order by 
 */
CREATE INDEX idx_customers_store_id ON customers(store_id);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_store_id ON orders(store_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_inventory_items_store_id ON inventory_items(store_id);
CREATE INDEX idx_products_store_id ON products(store_id);
CREATE INDEX idx_products_ingredients_inventory_item_id ON products_ingredients(inventory_item_id);
CREATE INDEX idx_products_ingredients_product_id ON products_ingredients(product_id);

