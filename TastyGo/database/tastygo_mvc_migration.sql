-- ============================================================================
-- TastyGoDB MVC Backend Migration Script (MySQL 8.0+)
-- Safely adds image_path & MVC columns to existing TastyGoDB tables and
-- populates restaurant, menu, user, and order metadata WITHOUT overwriting
-- your existing restaurant/menu/user names.
-- ============================================================================

USE TastyGoDB;

DROP PROCEDURE IF EXISTS sp_add_col_if_missing;
DELIMITER $$
CREATE PROCEDURE sp_add_col_if_missing(
    IN p_table VARCHAR(64),
    IN p_column VARCHAR(64),
    IN p_definition VARCHAR(500)
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = p_table
          AND COLUMN_NAME = p_column
    ) THEN
        SET @ddl = CONCAT('ALTER TABLE ', p_table, ' ADD COLUMN ', p_column, ' ', p_definition);
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END $$
DELIMITER ;

-- 1. USER_ACCOUNT MVC authentication & profile columns
CALL sp_add_col_if_missing('USER_ACCOUNT', 'email', 'VARCHAR(150) NULL AFTER full_name');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'password', 'VARCHAR(255) NULL AFTER email');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'phone', 'VARCHAR(20) NULL AFTER password');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'address', 'VARCHAR(255) NULL AFTER phone');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'role', "VARCHAR(30) NOT NULL DEFAULT 'Customer' AFTER address");
CALL sp_add_col_if_missing('USER_ACCOUNT', 'created_date', 'TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP AFTER role');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'last_login_date', 'TIMESTAMP NULL AFTER created_date');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'veg_only', 'BOOLEAN NOT NULL DEFAULT FALSE AFTER last_login_date');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'loyalty_points', 'INT NOT NULL DEFAULT 420 AFTER veg_only');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'is_online', 'BOOLEAN NOT NULL DEFAULT TRUE AFTER loyalty_points');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'current_lat', 'DOUBLE NULL AFTER is_online');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'current_lng', 'DOUBLE NULL AFTER current_lat');
CALL sp_add_col_if_missing('USER_ACCOUNT', 'location_updated_at', 'TIMESTAMP NULL AFTER current_lng');

-- 2. RESTAURANT MVC listing columns (including image_path)
CALL sp_add_col_if_missing('RESTAURANT', 'cuisine_type', "VARCHAR(120) NOT NULL DEFAULT 'Indian & Multi Cuisine' AFTER name");
CALL sp_add_col_if_missing('RESTAURANT', 'delivery_time', 'INT NOT NULL DEFAULT 30 AFTER cuisine_type');
CALL sp_add_col_if_missing('RESTAURANT', 'address', "VARCHAR(255) NOT NULL DEFAULT 'Bengaluru' AFTER delivery_time");
CALL sp_add_col_if_missing('RESTAURANT', 'admin_user_id', 'BIGINT NULL AFTER address');
CALL sp_add_col_if_missing('RESTAURANT', 'rating', 'DOUBLE NOT NULL DEFAULT 4.5 AFTER admin_user_id');
CALL sp_add_col_if_missing('RESTAURANT', 'is_active', 'BOOLEAN NOT NULL DEFAULT TRUE AFTER rating');
CALL sp_add_col_if_missing('RESTAURANT', 'image_path', "VARCHAR(255) NOT NULL DEFAULT 'assets/images/dish-biryani.jpg' AFTER is_active");

-- 3. MENU_ITEM MVC catalog columns (including image_path)
CALL sp_add_col_if_missing('MENU_ITEM', 'restaurant_id', 'BIGINT NOT NULL DEFAULT 1 AFTER menu_item_id');
CALL sp_add_col_if_missing('MENU_ITEM', 'description', 'TEXT NULL AFTER item_name');
CALL sp_add_col_if_missing('MENU_ITEM', 'price', 'DECIMAL(10,2) NOT NULL DEFAULT 199.00 AFTER description');
CALL sp_add_col_if_missing('MENU_ITEM', 'category', "VARCHAR(80) NOT NULL DEFAULT 'Recommended' AFTER price");
CALL sp_add_col_if_missing('MENU_ITEM', 'is_veg', 'BOOLEAN NOT NULL DEFAULT TRUE AFTER category');
CALL sp_add_col_if_missing('MENU_ITEM', 'is_available', 'BOOLEAN NOT NULL DEFAULT TRUE AFTER is_veg');
CALL sp_add_col_if_missing('MENU_ITEM', 'image_path', "VARCHAR(255) NOT NULL DEFAULT 'assets/images/dish-biryani.jpg' AFTER is_available");

-- 4. FOOD_ORDER MVC order lifecycle columns
CALL sp_add_col_if_missing('FOOD_ORDER', 'delivery_agent_id', 'BIGINT NULL AFTER customer_id');
CALL sp_add_col_if_missing('FOOD_ORDER', 'restaurant_id', 'BIGINT NOT NULL DEFAULT 1 AFTER delivery_agent_id');
CALL sp_add_col_if_missing('FOOD_ORDER', 'order_date', 'TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP AFTER restaurant_id');
CALL sp_add_col_if_missing('FOOD_ORDER', 'total_amount', 'DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER order_date');
CALL sp_add_col_if_missing('FOOD_ORDER', 'status', "VARCHAR(40) NOT NULL DEFAULT 'PLACED' AFTER total_amount");
CALL sp_add_col_if_missing('FOOD_ORDER', 'payment_mode', "VARCHAR(40) NOT NULL DEFAULT 'UPI' AFTER status");
CALL sp_add_col_if_missing('FOOD_ORDER', 'delivery_address', "VARCHAR(255) NOT NULL DEFAULT 'Bengaluru' AFTER payment_mode");
CALL sp_add_col_if_missing('FOOD_ORDER', 'cooking_requests', 'VARCHAR(255) NULL AFTER delivery_address');

-- 5. ORDER_ITEM MVC line-item pricing columns
CALL sp_add_col_if_missing('ORDER_ITEM', 'quantity', 'INT NOT NULL DEFAULT 1 AFTER menu_item_id');
CALL sp_add_col_if_missing('ORDER_ITEM', 'item_price', 'DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER quantity');
CALL sp_add_col_if_missing('ORDER_ITEM', 'item_total', 'DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER item_price');
CALL sp_add_col_if_missing('ORDER_ITEM', 'cooking_request', 'VARCHAR(255) NULL AFTER item_total');

-- 5b. SUPPORT_TICKET raised_by_role, restaurant_id & proof_image_path
CALL sp_add_col_if_missing('SUPPORT_TICKET', 'raised_by_role', "VARCHAR(30) NOT NULL DEFAULT 'Customer' AFTER customer_id");
CALL sp_add_col_if_missing('SUPPORT_TICKET', 'restaurant_id', 'BIGINT NULL AFTER raised_by_role');
CALL sp_add_col_if_missing('SUPPORT_TICKET', 'proof_image_path', 'VARCHAR(255) NULL AFTER subject');

DROP PROCEDURE IF EXISTS sp_add_col_if_missing;

-- Populate USER_ACCOUNT credentials matching existing user_ids (1..5), plus Partner & Delivery users if absent
UPDATE USER_ACCOUNT
SET email = 'punith@tastygo.in', password = 'tastygo123', phone = '9876543210', address = 'Indiranagar, Bengaluru', role = 'Customer'
WHERE user_id = 1 AND (email IS NULL OR email = '' OR password LIKE 'PLAIN:%');

UPDATE USER_ACCOUNT
SET email = 'rahul@tastygo.in', password = 'tastygo123', phone = '9876543211', address = 'Koramangala 4th Block, Bengaluru', role = 'Customer'
WHERE user_id = 2 AND (email IS NULL OR email = '' OR password LIKE 'PLAIN:%');

UPDATE USER_ACCOUNT
SET email = 'sneha@tastygo.in', password = 'tastygo123', phone = '9876543212', address = 'HSR Layout Sector 2, Bengaluru', role = 'Customer'
WHERE user_id = 3 AND (email IS NULL OR email = '' OR password LIKE 'PLAIN:%');

UPDATE USER_ACCOUNT
SET email = 'arjun@tastygo.in', password = 'tastygo123', phone = '9876543213', address = 'Jayanagar 3rd Block, Bengaluru', role = 'Customer'
WHERE user_id = 4 AND (email IS NULL OR email = '' OR password LIKE 'PLAIN:%');

UPDATE USER_ACCOUNT
SET email = 'admin@tastygo.in', password = 'tastygo123', phone = '9876500001', address = 'MG Road HQ, Bengaluru', role = 'Admin'
WHERE user_id = 5 AND (email IS NULL OR email = '' OR password LIKE 'PLAIN:%');

UPDATE USER_ACCOUNT
SET password = SUBSTRING(password, 7)
WHERE password LIKE 'PLAIN:%';

INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role)
SELECT 'Chef Partner Kitchen', 'partner@tastygo.in', 'tastygo123', '9876500002', 'Indiranagar 12th Main, Bengaluru', 'RestaurantOwner'
WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in');

INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role)
SELECT 'Rohan Delivery Partner', 'rohan@tastygo.in', 'tastygo123', '9876500003', 'Domlur Hub, Bengaluru', 'DeliveryAgent'
WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT WHERE email = 'rohan@tastygo.in');

-- Populate CUSTOMER rows for existing users 1..5 so FOOD_ORDER foreign key succeeds
INSERT IGNORE INTO CUSTOMER (customer_id) SELECT user_id FROM USER_ACCOUNT WHERE user_id <= 5;

-- Assign Partner user_id cleanly for admin_user_id
SET @partner_id = COALESCE((SELECT user_id FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in' LIMIT 1), 5);

-- Populate RESTAURANT metadata & image_path matching existing restaurants (Spice Garden, The Biryani House, Pizza Palace, South Indian Express, Burger Junction)
UPDATE RESTAURANT
SET cuisine_type = 'North Indian, Tandoor, Mughlai',
    delivery_time = 28,
    address = '12th Main, Indiranagar, Bengaluru',
    admin_user_id = @partner_id,
    rating = 4.7,
    is_active = TRUE,
    image_path = 'assets/images/dish-north-indian.jpg'
WHERE restaurant_id = 1;

UPDATE RESTAURANT
SET cuisine_type = 'Hyderabadi Biryani, Kebabs',
    delivery_time = 25,
    address = 'Koramangala 5th Block, Bengaluru',
    admin_user_id = @partner_id,
    rating = 4.8,
    is_active = TRUE,
    image_path = 'assets/images/dish-biryani.jpg'
WHERE restaurant_id = 2;

UPDATE RESTAURANT
SET cuisine_type = 'Wood-Fired Pizza, Italian, Pasta',
    delivery_time = 24,
    address = 'Church Street, Bengaluru',
    admin_user_id = @partner_id,
    rating = 4.6,
    is_active = TRUE,
    image_path = 'assets/images/dish-pizza.jpg'
WHERE restaurant_id = 3;

UPDATE RESTAURANT
SET cuisine_type = 'South Indian, Dosa, Filter Coffee',
    delivery_time = 20,
    address = 'Jayanagar 4th Block, Bengaluru',
    admin_user_id = @partner_id,
    rating = 4.9,
    is_active = TRUE,
    image_path = 'assets/images/dish-south-indian.jpg'
WHERE restaurant_id = 4;

UPDATE RESTAURANT
SET cuisine_type = 'Gourmet Burgers, Fries, Shakes',
    delivery_time = 22,
    address = 'HSR Layout Sector 1, Bengaluru',
    admin_user_id = @partner_id,
    rating = 4.5,
    is_active = TRUE,
    image_path = 'assets/images/dish-burger.jpg'
WHERE restaurant_id = 5;

-- Populate MENU_ITEM metadata & image_path linked to each restaurant
UPDATE MENU_ITEM
SET restaurant_id = 2,
    description = 'Authentic Hyderabadi slow-cooked saffron dum biryani with tender marinated chicken and burani raita.',
    price = 349.00,
    category = 'Biryani',
    is_veg = FALSE,
    is_available = TRUE,
    image_path = 'assets/images/dish-biryani.jpg'
WHERE menu_item_id = 1;

UPDATE MENU_ITEM
SET restaurant_id = 1,
    description = 'Rich creamy tomato-cashew makhani gravy with char-grilled paneer cubes and fresh cream.',
    price = 289.00,
    category = 'Main Course',
    is_veg = TRUE,
    is_available = TRUE,
    image_path = 'assets/images/dish-north-indian.jpg'
WHERE menu_item_id = 2;

UPDATE MENU_ITEM
SET restaurant_id = 3,
    description = 'Hand-stretched sourdough crust baked with San Marzano sauce, fresh mozzarella, and sweet basil.',
    price = 399.00,
    category = 'Pizza',
    is_veg = TRUE,
    is_available = TRUE,
    image_path = 'assets/images/dish-pizza.jpg'
WHERE menu_item_id = 3;

UPDATE MENU_ITEM
SET restaurant_id = 4,
    description = 'Crispy golden ghee roast masala dosa served hot with coconut chutney and flavourful sambar.',
    price = 169.00,
    category = 'South Indian',
    is_veg = TRUE,
    is_available = TRUE,
    image_path = 'assets/images/dish-south-indian.jpg'
WHERE menu_item_id = 4;

UPDATE MENU_ITEM
SET restaurant_id = 5,
    description = 'Double-seared chicken patty with melted cheddar, caramelized onions, and house burger sauce.',
    price = 259.00,
    category = 'Burgers',
    is_veg = FALSE,
    is_available = TRUE,
    image_path = 'assets/images/dish-burger.jpg'
WHERE menu_item_id = 5;

-- Add extra signature dishes if restaurants only have 1 item each (so every menu page looks full)
INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 1, 'Butter Garlic Naan (2 pcs)', 'Clay-oven naan brushed with melted garlic butter and herbs.', 99.00, 'Breads', TRUE, TRUE, 'assets/images/dish-north-indian.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 1 AND item_name = 'Butter Garlic Naan (2 pcs)');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 1, 'Smoky Paneer Tikka Roll', 'Flaky paratha wrapped with tandoori paneer and mint mayo.', 199.00, 'Rolls', TRUE, TRUE, 'assets/images/dish-rolls.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 1 AND item_name = 'Smoky Paneer Tikka Roll');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 2, 'Subz Zafrani Dum Biryani', 'Fragrant basmati rice cooked on dum with seasonal vegetables and saffron.', 279.00, 'Biryani', TRUE, TRUE, 'assets/images/dish-biryani.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 2 AND item_name = 'Subz Zafrani Dum Biryani');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 2, 'Saffron Pistachio Kulfi', 'Creamy earthen-pot kulfi topped with roasted pistachios and saffron strands.', 139.00, 'Desserts', TRUE, TRUE, 'assets/images/dish-icecream.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 2 AND item_name = 'Saffron Pistachio Kulfi');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 3, 'Molten Chocolate Lava Cake', 'Warm dark Belgian chocolate cake with molten fudge center.', 189.00, 'Desserts', TRUE, TRUE, 'assets/images/dish-dessert.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 3 AND item_name = 'Molten Chocolate Lava Cake');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 4, 'Classic Iced Filter Coffee', 'Authentic South Indian coffee-chicory decoction over chilled frothy milk.', 119.00, 'Beverages', TRUE, TRUE, 'assets/images/dish-beverage.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 4 AND item_name = 'Classic Iced Filter Coffee');

INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path)
SELECT 5, 'Peri-Peri Crispy Fries & Shake', 'Golden spiced fries paired with a chilled mango cooler.', 179.00, 'Beverages', TRUE, TRUE, 'assets/images/dish-beverage.jpg'
WHERE NOT EXISTS (SELECT 1 FROM MENU_ITEM WHERE restaurant_id = 5 AND item_name = 'Peri-Peri Crispy Fries & Shake');

-- Populate existing FOOD_ORDER & ORDER_ITEM pricing/restaurant links cleanly
UPDATE FOOD_ORDER SET restaurant_id = 1, total_amount = 638.00, status = 'DELIVERED', payment_mode = 'UPI', delivery_address = 'Indiranagar, Bengaluru' WHERE order_id = 1 AND total_amount = 0;
UPDATE FOOD_ORDER SET restaurant_id = 3, total_amount = 399.00, status = 'DELIVERED', payment_mode = 'CARD', delivery_address = 'Koramangala 4th Block, Bengaluru' WHERE order_id = 2 AND total_amount = 0;
UPDATE FOOD_ORDER SET restaurant_id = 4, total_amount = 169.00, status = 'PREPARING', payment_mode = 'UPI', delivery_address = 'HSR Layout Sector 2, Bengaluru' WHERE order_id = 3 AND total_amount = 0;
UPDATE FOOD_ORDER SET restaurant_id = 5, total_amount = 259.00, status = 'READY', payment_mode = 'COD', delivery_address = 'Jayanagar 3rd Block, Bengaluru' WHERE order_id = 4 AND total_amount = 0;
UPDATE FOOD_ORDER SET restaurant_id = 2, total_amount = 349.00, status = 'PLACED', payment_mode = 'UPI', delivery_address = 'MG Road HQ, Bengaluru' WHERE order_id = 5 AND total_amount = 0;

UPDATE ORDER_ITEM oi
JOIN MENU_ITEM m ON oi.menu_item_id = m.menu_item_id
SET oi.item_price = m.price,
    oi.item_total = oi.quantity * m.price
WHERE oi.item_price = 0;

-- 6. PAYMENT table for ACID payment persistence (1-to-1 with FOOD_ORDER)
CREATE TABLE IF NOT EXISTS PAYMENT (
    payment_id BIGINT NOT NULL AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    payment_mode VARCHAR(40) NOT NULL,
    payment_status VARCHAR(30) NOT NULL DEFAULT 'SUCCESS',
    transaction_ref VARCHAR(100) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    tip_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (payment_id),
    UNIQUE KEY uq_payment_order (order_id),
    UNIQUE KEY uq_payment_tx_ref (transaction_ref),
    INDEX idx_payment_customer (customer_id),
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT chk_payment_tip CHECK (tip_amount >= 0),
    CONSTRAINT chk_payment_discount CHECK (discount_amount >= 0),
    CONSTRAINT fk_payment_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_payment_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 7. Enforce Consistency CHECK constraints on FOOD_ORDER and ORDER_ITEM if absent
DROP PROCEDURE IF EXISTS sp_add_chk_if_missing;
DELIMITER $$
CREATE PROCEDURE sp_add_chk_if_missing(
    IN p_table VARCHAR(64),
    IN p_constraint VARCHAR(64),
    IN p_expr VARCHAR(300)
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = p_table
          AND CONSTRAINT_NAME = p_constraint
    ) THEN
        SET @ddl = CONCAT('ALTER TABLE ', p_table, ' ADD CONSTRAINT ', p_constraint, ' CHECK (', p_expr, ')');
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END $$
DELIMITER ;

CALL sp_add_chk_if_missing('FOOD_ORDER', 'chk_food_order_total', 'total_amount >= 0');
CALL sp_add_chk_if_missing('ORDER_ITEM', 'chk_order_item_qty', 'quantity > 0');
CALL sp_add_chk_if_missing('ORDER_ITEM', 'chk_order_item_price', 'item_price >= 0 AND item_total >= 0');

DROP PROCEDURE IF EXISTS sp_add_chk_if_missing;

-- Seed initial PAYMENT records for existing orders 1..5
INSERT IGNORE INTO PAYMENT (order_id, customer_id, payment_mode, payment_status, transaction_ref, amount, tip_amount, discount_amount)
SELECT order_id, customer_id, payment_mode, 'SUCCESS', CONCAT('TXN-SEED-', order_id), total_amount, 0.00, 0.00
FROM FOOD_ORDER;

-- Ensure partner user has a CUSTOMER bridge row so partner-raised support tickets satisfy FK cleanly
INSERT IGNORE INTO CUSTOMER (customer_id)
SELECT user_id FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in';

-- Seed sample Restaurant Partner tickets if none exist yet
INSERT INTO SUPPORT_TICKET (customer_id, raised_by_role, restaurant_id, order_id, assigned_to_user_id, subject, priority, status)
SELECT u.user_id, 'RestaurantOwner', 1, NULL, 5, 'Menu category image sync for Spice Garden', 'MEDIUM', 'OPEN'
FROM USER_ACCOUNT u
WHERE u.email = 'partner@tastygo.in'
  AND NOT EXISTS (SELECT 1 FROM SUPPORT_TICKET WHERE raised_by_role = 'RestaurantOwner' AND restaurant_id = 1);

INSERT INTO SUPPORT_TICKET (customer_id, raised_by_role, restaurant_id, order_id, assigned_to_user_id, subject, priority, status)
SELECT u.user_id, 'RestaurantOwner', 2, 5, 5, 'Settlement payout verification for The Biryani House', 'HIGH', 'IN_PROGRESS'
FROM USER_ACCOUNT u
WHERE u.email = 'partner@tastygo.in'
  AND NOT EXISTS (SELECT 1 FROM SUPPORT_TICKET WHERE raised_by_role = 'RestaurantOwner' AND restaurant_id = 2);

-- 8. DELIVERY_CHAT_MESSAGE table for live customer <-> delivery partner chat
CREATE TABLE IF NOT EXISTS DELIVERY_CHAT_MESSAGE (
    message_id BIGINT NOT NULL AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    sender_user_id BIGINT NOT NULL,
    sender_role VARCHAR(30) NOT NULL,
    message TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (message_id),
    INDEX idx_delivery_chat_order (order_id),
    CONSTRAINT fk_delivery_chat_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_delivery_chat_sender
        FOREIGN KEY (sender_user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
