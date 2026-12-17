-- TastyGoDB Schema (designed from the Tastigo ER Diagram)
-- Target DBMS: MySQL 8.0+ (InnoDB, utf8mb4)

CREATE DATABASE IF NOT EXISTS TastyGoDB
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE TastyGoDB;

-- 1. USER_ACCOUNT
CREATE TABLE IF NOT EXISTS USER_ACCOUNT (
    user_id BIGINT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NULL,
    password VARCHAR(255) NULL,
    phone VARCHAR(20) NULL,
    address VARCHAR(255) NULL,
    role VARCHAR(30) NOT NULL DEFAULT 'Customer',
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login_date TIMESTAMP NULL,
    veg_only BOOLEAN NOT NULL DEFAULT FALSE,
    loyalty_points INT NOT NULL DEFAULT 420,
    is_online BOOLEAN NOT NULL DEFAULT TRUE,
    current_lat DOUBLE NULL,
    current_lng DOUBLE NULL,
    location_updated_at TIMESTAMP NULL,
    PRIMARY KEY (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. RESTAURANT
CREATE TABLE IF NOT EXISTS RESTAURANT (
    restaurant_id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    cuisine_type VARCHAR(120) NOT NULL DEFAULT 'Indian & Multi Cuisine',
    delivery_time INT NOT NULL DEFAULT 30,
    address VARCHAR(255) NOT NULL DEFAULT 'Bengaluru',
    admin_user_id BIGINT NULL,
    rating DOUBLE NOT NULL DEFAULT 4.5,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    image_path VARCHAR(512) NOT NULL DEFAULT 'https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg',
    PRIMARY KEY (restaurant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. MENU_ITEM
CREATE TABLE IF NOT EXISTS MENU_ITEM (
    menu_item_id BIGINT NOT NULL AUTO_INCREMENT,
    restaurant_id BIGINT NOT NULL DEFAULT 1,
    item_name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 199.00,
    category VARCHAR(80) NOT NULL DEFAULT 'Recommended',
    is_veg BOOLEAN NOT NULL DEFAULT TRUE,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    image_path VARCHAR(512) NOT NULL DEFAULT 'https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg',
    PRIMARY KEY (menu_item_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. ADMIN_AUDIT_LOG
CREATE TABLE IF NOT EXISTS ADMIN_AUDIT_LOG (
    log_id BIGINT NOT NULL AUTO_INCREMENT,
    actor_user_id BIGINT NOT NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT NULL,
    details JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    INDEX idx_admin_audit_log_actor (actor_user_id),
    INDEX idx_admin_audit_log_entity (entity_type, entity_id),
    CONSTRAINT fk_admin_audit_log_actor
        FOREIGN KEY (actor_user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. CUSTOMER (1-to-0..1 profile of USER_ACCOUNT)
CREATE TABLE IF NOT EXISTS CUSTOMER (
    customer_id BIGINT NOT NULL,
    PRIMARY KEY (customer_id),
    CONSTRAINT fk_customer_user_account
        FOREIGN KEY (customer_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. BRANCH
CREATE TABLE IF NOT EXISTS BRANCH (
    branch_id BIGINT NOT NULL AUTO_INCREMENT,
    restaurant_id BIGINT NOT NULL,
    PRIMARY KEY (branch_id),
    INDEX idx_branch_restaurant (restaurant_id),
    CONSTRAINT fk_branch_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES RESTAURANT (restaurant_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 7. FAVOURITE_RESTAURANT
CREATE TABLE IF NOT EXISTS FAVOURITE_RESTAURANT (
    customer_id BIGINT NOT NULL,
    restaurant_id BIGINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id, restaurant_id),
    INDEX idx_fav_restaurant_restaurant (restaurant_id),
    CONSTRAINT fk_fav_restaurant_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_fav_restaurant_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES RESTAURANT (restaurant_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 8. FAVOURITE_MENU_ITEM
CREATE TABLE IF NOT EXISTS FAVOURITE_MENU_ITEM (
    customer_id BIGINT NOT NULL,
    menu_item_id BIGINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id, menu_item_id),
    INDEX idx_fav_menu_item_item (menu_item_id),
    CONSTRAINT fk_fav_menu_item_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_fav_menu_item_item
        FOREIGN KEY (menu_item_id) REFERENCES MENU_ITEM (menu_item_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 9. FOOD_ORDER
CREATE TABLE IF NOT EXISTS FOOD_ORDER (
    order_id BIGINT NOT NULL AUTO_INCREMENT,
    customer_id BIGINT NOT NULL,
    delivery_agent_id BIGINT NULL,
    restaurant_id BIGINT NOT NULL DEFAULT 1,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status VARCHAR(40) NOT NULL DEFAULT 'PLACED',
    payment_mode VARCHAR(40) NOT NULL DEFAULT 'UPI',
    delivery_address VARCHAR(255) NOT NULL DEFAULT 'Bengaluru',
    customer_lat DOUBLE NULL,
    customer_lng DOUBLE NULL,
    cooking_requests VARCHAR(255) NULL,
    PRIMARY KEY (order_id),
    INDEX idx_food_order_customer (customer_id),
    INDEX idx_food_order_agent (delivery_agent_id),
    CONSTRAINT fk_food_order_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_food_order_delivery_agent
        FOREIGN KEY (delivery_agent_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 10. ORDER_ITEM
CREATE TABLE IF NOT EXISTS ORDER_ITEM (
    order_item_id BIGINT NOT NULL AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    menu_item_id BIGINT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    item_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    item_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    cooking_request VARCHAR(255) NULL,
    PRIMARY KEY (order_item_id),
    INDEX idx_order_item_order (order_id),
    INDEX idx_order_item_menu_item (menu_item_id),
    CONSTRAINT fk_order_item_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_order_item_menu_item
        FOREIGN KEY (menu_item_id) REFERENCES MENU_ITEM (menu_item_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 11. NOTIFICATION
CREATE TABLE IF NOT EXISTS NOTIFICATION (
    notification_id BIGINT NOT NULL AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    order_id BIGINT NULL,
    notification_type VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    read_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (notification_id),
    INDEX idx_notification_user (user_id),
    INDEX idx_notification_order (order_id),
    CONSTRAINT fk_notification_user
        FOREIGN KEY (user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_notification_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 12. RESTAURANT_REVIEW
CREATE TABLE IF NOT EXISTS RESTAURANT_REVIEW (
    review_id BIGINT NOT NULL AUTO_INCREMENT,
    customer_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    rating INT NOT NULL,
    comment TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id),
    UNIQUE KEY uq_restaurant_review_order (order_id),
    INDEX idx_restaurant_review_customer (customer_id),
    INDEX idx_restaurant_review_branch (branch_id),
    CONSTRAINT chk_restaurant_review_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_restaurant_review_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_restaurant_review_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_restaurant_review_branch
        FOREIGN KEY (branch_id) REFERENCES BRANCH (branch_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 13. ITEM_REVIEW
CREATE TABLE IF NOT EXISTS ITEM_REVIEW (
    review_id BIGINT NOT NULL AUTO_INCREMENT,
    customer_id BIGINT NOT NULL,
    order_item_id BIGINT NOT NULL,
    rating INT NOT NULL,
    comment TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id),
    UNIQUE KEY uq_item_review_order_item (order_item_id),
    INDEX idx_item_review_customer (customer_id),
    CONSTRAINT chk_item_review_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_item_review_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_item_review_order_item
        FOREIGN KEY (order_item_id) REFERENCES ORDER_ITEM (order_item_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 14. SUPPORT_TICKET
CREATE TABLE IF NOT EXISTS SUPPORT_TICKET (
    ticket_id BIGINT NOT NULL AUTO_INCREMENT,
    customer_id BIGINT NOT NULL,
    order_id BIGINT NULL,
    assigned_to_user_id BIGINT NULL,
    raised_by_role VARCHAR(30) NOT NULL DEFAULT 'Customer',
    restaurant_id BIGINT NULL,
    subject VARCHAR(255) NOT NULL,
    proof_image_path VARCHAR(255) NULL,
    priority VARCHAR(30) NOT NULL DEFAULT 'MEDIUM',
    status VARCHAR(30) NOT NULL DEFAULT 'OPEN',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at DATETIME NULL,
    PRIMARY KEY (ticket_id),
    INDEX idx_support_ticket_customer (customer_id),
    INDEX idx_support_ticket_order (order_id),
    INDEX idx_support_ticket_assigned_to (assigned_to_user_id),
    CONSTRAINT fk_support_ticket_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_support_ticket_order
        FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_support_ticket_assigned_to
        FOREIGN KEY (assigned_to_user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 15. SUPPORT_MESSAGE
CREATE TABLE IF NOT EXISTS SUPPORT_MESSAGE (
    message_id BIGINT NOT NULL AUTO_INCREMENT,
    ticket_id BIGINT NOT NULL,
    sender_user_id BIGINT NOT NULL,
    message TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (message_id),
    INDEX idx_support_message_ticket (ticket_id),
    INDEX idx_support_message_sender (sender_user_id),
    CONSTRAINT fk_support_message_ticket
        FOREIGN KEY (ticket_id) REFERENCES SUPPORT_TICKET (ticket_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_support_message_sender
        FOREIGN KEY (sender_user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 16. PASSWORD_RESET_TOKEN
CREATE TABLE IF NOT EXISTS PASSWORD_RESET_TOKEN (
    token_id BIGINT NOT NULL AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    token_hash VARCHAR(64) NOT NULL,
    expires_at DATETIME NOT NULL,
    used_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (token_id),
    UNIQUE KEY uq_pwd_reset_hash (token_hash),
    INDEX idx_pwd_reset_user (user_id),
    CONSTRAINT fk_pwd_reset_user
        FOREIGN KEY (user_id) REFERENCES USER_ACCOUNT (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
