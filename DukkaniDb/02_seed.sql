\encoding UTF8

BEGIN;
TRUNCATE TABLE stores,customers,orders,products,inventory_items,order_items,products_ingredients RESTART IDENTITY CASCADE ;
INSERT INTO stores(store_name,store_owner_name,email,owner_password,phone) VALUES
    (
    'Nile Roast Coffee', 
    'Youssef El-Menshawy', 
    'nileroast.eg@gmail.com', 
    '$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 
    '01012345678'
    ),
    (
    'كيميت للمنتجات اليدوية', 
    'سلمى عبد الرحمن', 
    'kemethandmade@gmail.com', 
    '$2b$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 
    '01198765432'
    );

INSERT INTO customers (store_id, customer_name, email, phone, delivery_address, platform, social_account) VALUES
  (
    1, 
    'Ahmed Mahmoud', 
    'ahmed.mahmoud@gmail.com', 
    '01234567890', 
    '15 Fawzy Moaz St, Smouha, Alexandria', 
    'instagram', 
    '@ahmed_mahmoud95'
  ),
  (
    2, 
    'نورهان طارق', 
    'nourhan.tarek@gmail.com', 
    '01554321098', 
    '22 شارع النصر، المعادي، القاهرة', 
    'whatsapp', 
    '+201554321098'
  );

INSERT INTO inventory_items (store_id, inventory_item_name, price_per_unit, measuring_unit, quantity_in_stock, reorder_level) VALUES
  (1, 'Roasted Brazilian Coffee Beans', 0.65, 'gm', 5000.00, 1000.00),
  (2, 'جلد بقري طبيعي مصبوغ', 45.00, 'cm', 120.00, 150.00);

INSERT INTO products (store_id, product_name, price, quantity_in_stock, quantity_required) VALUES
  (1, 'Dark Roast Espresso Pack 250g', 280.00, 20, 5),
  (2, 'محفظة جلد طبيعي هاند ميد', 450.00, 8, 2);

INSERT INTO products_ingredients (inventory_item_id, product_id, quantity_needed) VALUES
  (1, 1, 250.00),
  (2, 2, 30.00);

INSERT INTO orders (customer_id, store_id, delivery_status, payment_status, checkout_cost, delivery_date, chat_notes) VALUES
  (
    1, 
    1, 
    'delivered', 
    'fully', 
    560.00, 
    NOW() + INTERVAL '2 days', 
    'Customer requested fine espresso grind and evening delivery'
  ),
  (
    2, 
    2, 
    'inprogress', 
    'deposite', 
    450.00, 
    NOW() + INTERVAL '4 days', 
    'تم دفع عربون 200 جنيه فودافون كاش ومطلوب حفر اسم نورهان'
  );

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 2, 280.00),
  (2, 2, 1, 450.00);

COMMIT;