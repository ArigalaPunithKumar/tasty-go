package com.tastygo.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Ensures required TastyGo tables, columns, and initial catalog data exist automatically
 * when deploying to a fresh cloud MySQL database (e.g., Aiven defaultdb on Render).
 */
@WebListener
public class DatabaseBootstrapListener implements ServletContextListener {

	@Override
	public void contextInitialized(ServletContextEvent sce) {
		try {
			ensureSchemaReady();
		} catch (Exception e) {
			System.err.println("[TastyGo] Startup DB bootstrap skipped: " + e.getMessage());
		}
	}

	public static synchronized String ensureSchemaReady() {
		try (Connection con = DBConnection.getConnection()) {
			try (Statement st = con.createStatement()) {
				st.execute("CREATE TABLE IF NOT EXISTS USER_ACCOUNT ("
						+ "user_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "full_name VARCHAR(150) NOT NULL, "
						+ "email VARCHAR(150) NULL, "
						+ "password VARCHAR(255) NULL, "
						+ "phone VARCHAR(20) NULL, "
						+ "address VARCHAR(255) NULL, "
						+ "role VARCHAR(30) NOT NULL DEFAULT 'Customer', "
						+ "created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "last_login_date TIMESTAMP NULL, "
						+ "veg_only BOOLEAN NOT NULL DEFAULT FALSE, "
						+ "loyalty_points INT NOT NULL DEFAULT 420, "
						+ "is_online BOOLEAN NOT NULL DEFAULT TRUE, "
						+ "current_lat DOUBLE NULL, "
						+ "current_lng DOUBLE NULL, "
						+ "location_updated_at TIMESTAMP NULL, "
						+ "PRIMARY KEY (user_id)"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS CUSTOMER ("
						+ "customer_id BIGINT NOT NULL, "
						+ "PRIMARY KEY (customer_id), "
						+ "CONSTRAINT fk_customer_user_account FOREIGN KEY (customer_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE CASCADE"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS RESTAURANT ("
						+ "restaurant_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "name VARCHAR(150) NOT NULL, "
						+ "cuisine_type VARCHAR(120) NOT NULL DEFAULT 'Indian & Multi Cuisine', "
						+ "delivery_time INT NOT NULL DEFAULT 30, "
						+ "address VARCHAR(255) NOT NULL DEFAULT 'Bengaluru', "
						+ "admin_user_id BIGINT NULL, "
						+ "rating DOUBLE NOT NULL DEFAULT 4.5, "
						+ "is_active BOOLEAN NOT NULL DEFAULT TRUE, "
						+ "image_path VARCHAR(512) NOT NULL DEFAULT 'https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg', "
						+ "PRIMARY KEY (restaurant_id)"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS MENU_ITEM ("
						+ "menu_item_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "restaurant_id BIGINT NOT NULL DEFAULT 1, "
						+ "item_name VARCHAR(150) NOT NULL, "
						+ "description TEXT NULL, "
						+ "price DECIMAL(10,2) NOT NULL DEFAULT 199.00, "
						+ "category VARCHAR(80) NOT NULL DEFAULT 'Recommended', "
						+ "is_veg BOOLEAN NOT NULL DEFAULT TRUE, "
						+ "is_available BOOLEAN NOT NULL DEFAULT TRUE, "
						+ "image_path VARCHAR(512) NOT NULL DEFAULT 'https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg', "
						+ "PRIMARY KEY (menu_item_id)"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS FOOD_ORDER ("
						+ "order_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "customer_id BIGINT NOT NULL, "
						+ "delivery_agent_id BIGINT NULL, "
						+ "restaurant_id BIGINT NOT NULL DEFAULT 1, "
						+ "order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00, "
						+ "status VARCHAR(40) NOT NULL DEFAULT 'PLACED', "
						+ "payment_mode VARCHAR(40) NOT NULL DEFAULT 'UPI', "
						+ "delivery_address VARCHAR(255) NOT NULL DEFAULT 'Bengaluru', "
						+ "cooking_requests VARCHAR(255) NULL, "
						+ "PRIMARY KEY (order_id), "
						+ "INDEX idx_food_order_customer (customer_id), "
						+ "INDEX idx_food_order_agent (delivery_agent_id), "
						+ "CONSTRAINT fk_food_order_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id) ON UPDATE CASCADE ON DELETE RESTRICT, "
						+ "CONSTRAINT fk_food_order_delivery_agent FOREIGN KEY (delivery_agent_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE SET NULL"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS ORDER_ITEM ("
						+ "order_item_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "order_id BIGINT NOT NULL, "
						+ "menu_item_id BIGINT NOT NULL, "
						+ "quantity INT NOT NULL DEFAULT 1, "
						+ "item_price DECIMAL(10,2) NOT NULL DEFAULT 0.00, "
						+ "item_total DECIMAL(10,2) NOT NULL DEFAULT 0.00, "
						+ "cooking_request VARCHAR(255) NULL, "
						+ "PRIMARY KEY (order_item_id), "
						+ "INDEX idx_order_item_order (order_id), "
						+ "INDEX idx_order_item_menu_item (menu_item_id), "
						+ "CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_order_item_menu_item FOREIGN KEY (menu_item_id) REFERENCES MENU_ITEM (menu_item_id) ON UPDATE CASCADE ON DELETE RESTRICT"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS PAYMENT ("
						+ "payment_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "order_id BIGINT NOT NULL, "
						+ "customer_id BIGINT NOT NULL, "
						+ "payment_mode VARCHAR(40) NOT NULL, "
						+ "payment_status VARCHAR(30) NOT NULL DEFAULT 'SUCCESS', "
						+ "transaction_ref VARCHAR(100) NOT NULL, "
						+ "amount DECIMAL(10,2) NOT NULL, "
						+ "tip_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00, "
						+ "discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00, "
						+ "paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (payment_id), "
						+ "UNIQUE KEY uq_payment_order (order_id), "
						+ "UNIQUE KEY uq_payment_tx_ref (transaction_ref), "
						+ "INDEX idx_payment_customer (customer_id), "
						+ "CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_payment_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id) ON UPDATE CASCADE ON DELETE RESTRICT"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS NOTIFICATION ("
						+ "notification_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "user_id BIGINT NOT NULL, "
						+ "order_id BIGINT NULL, "
						+ "notification_type VARCHAR(50) NOT NULL, "
						+ "title VARCHAR(200) NOT NULL, "
						+ "message TEXT NOT NULL, "
						+ "read_at DATETIME NULL, "
						+ "created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (notification_id), "
						+ "INDEX idx_notification_user (user_id), "
						+ "INDEX idx_notification_order (order_id), "
						+ "CONSTRAINT fk_notification_user FOREIGN KEY (user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_notification_order FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id) ON UPDATE CASCADE ON DELETE SET NULL"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS SUPPORT_TICKET ("
						+ "ticket_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "customer_id BIGINT NOT NULL, "
						+ "order_id BIGINT NULL, "
						+ "assigned_to_user_id BIGINT NULL, "
						+ "raised_by_role VARCHAR(30) NOT NULL DEFAULT 'Customer', "
						+ "restaurant_id BIGINT NULL, "
						+ "subject VARCHAR(255) NOT NULL, "
						+ "proof_image_path VARCHAR(255) NULL, "
						+ "priority VARCHAR(30) NOT NULL DEFAULT 'MEDIUM', "
						+ "status VARCHAR(30) NOT NULL DEFAULT 'OPEN', "
						+ "created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "closed_at DATETIME NULL, "
						+ "PRIMARY KEY (ticket_id), "
						+ "INDEX idx_support_ticket_customer (customer_id), "
						+ "INDEX idx_support_ticket_order (order_id), "
						+ "INDEX idx_support_ticket_assigned_to (assigned_to_user_id), "
						+ "CONSTRAINT fk_support_ticket_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMER (customer_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_support_ticket_order FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id) ON UPDATE CASCADE ON DELETE SET NULL, "
						+ "CONSTRAINT fk_support_ticket_assigned_to FOREIGN KEY (assigned_to_user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE SET NULL"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS SUPPORT_MESSAGE ("
						+ "message_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "ticket_id BIGINT NOT NULL, "
						+ "sender_user_id BIGINT NOT NULL, "
						+ "message TEXT NOT NULL, "
						+ "created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (message_id), "
						+ "INDEX idx_support_message_ticket (ticket_id), "
						+ "INDEX idx_support_message_sender (sender_user_id), "
						+ "CONSTRAINT fk_support_message_ticket FOREIGN KEY (ticket_id) REFERENCES SUPPORT_TICKET (ticket_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_support_message_sender FOREIGN KEY (sender_user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE RESTRICT"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS ADMIN_AUDIT_LOG ("
						+ "log_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "actor_user_id BIGINT NOT NULL, "
						+ "action VARCHAR(100) NOT NULL, "
						+ "entity_type VARCHAR(100) NOT NULL, "
						+ "entity_id BIGINT NULL, "
						+ "details JSON NULL, "
						+ "created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (log_id), "
						+ "INDEX idx_admin_audit_log_actor (actor_user_id), "
						+ "INDEX idx_admin_audit_log_entity (entity_type, entity_id), "
						+ "CONSTRAINT fk_admin_audit_log_actor FOREIGN KEY (actor_user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE RESTRICT"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS DELIVERY_CHAT_MESSAGE ("
						+ "message_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "order_id BIGINT NOT NULL, "
						+ "sender_user_id BIGINT NOT NULL, "
						+ "sender_role VARCHAR(30) NOT NULL, "
						+ "message TEXT NOT NULL, "
						+ "created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (message_id), "
						+ "INDEX idx_delivery_chat_order (order_id), "
						+ "CONSTRAINT fk_delivery_chat_order FOREIGN KEY (order_id) REFERENCES FOOD_ORDER (order_id) ON UPDATE CASCADE ON DELETE CASCADE, "
						+ "CONSTRAINT fk_delivery_chat_sender FOREIGN KEY (sender_user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE RESTRICT"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

				st.execute("CREATE TABLE IF NOT EXISTS PASSWORD_RESET_TOKEN ("
						+ "token_id BIGINT NOT NULL AUTO_INCREMENT, "
						+ "user_id BIGINT NOT NULL, "
						+ "token_hash VARCHAR(128) NOT NULL, "
						+ "expires_at DATETIME NOT NULL, "
						+ "used_at DATETIME NULL, "
						+ "created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, "
						+ "PRIMARY KEY (token_id), "
						+ "UNIQUE KEY uq_password_reset_hash (token_hash), "
						+ "INDEX idx_password_reset_user (user_id), "
						+ "CONSTRAINT fk_password_reset_user FOREIGN KEY (user_id) REFERENCES USER_ACCOUNT (user_id) ON UPDATE CASCADE ON DELETE CASCADE"
						+ ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
			}

			addColumnIfMissing(con, "FOOD_ORDER", "delivery_agent_id", "BIGINT NULL AFTER customer_id");
			addColumnIfMissing(con, "ORDER_ITEM", "cooking_request", "VARCHAR(255) NULL AFTER item_total");
			addColumnIfMissing(con, "SUPPORT_TICKET", "raised_by_role", "VARCHAR(30) NOT NULL DEFAULT 'Customer' AFTER customer_id");
			addColumnIfMissing(con, "SUPPORT_TICKET", "restaurant_id", "BIGINT NULL AFTER raised_by_role");
			addColumnIfMissing(con, "SUPPORT_TICKET", "proof_image_path", "VARCHAR(255) NULL AFTER subject");

			widenImagePathColumn(con, "RESTAURANT");
			widenImagePathColumn(con, "MENU_ITEM");
			seedInitialCatalogIfEmpty(con);
			assignDistinctRestaurantImages(con);
			syncMatchingMenuItemImagesAndDescriptions(con);
			return "OK";
		} catch (SQLException e) {
			return e.getMessage();
		}
	}

	private static void addColumnIfMissing(Connection con, String table, String column, String definition) throws SQLException {
		String sql = "SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?";
		try (PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, table);
			ps.setString(2, column);
			try (ResultSet rs = ps.executeQuery()) {
				if (!rs.next()) {
					try (Statement st = con.createStatement()) {
						st.execute("ALTER TABLE " + table + " ADD COLUMN " + column + " " + definition);
					}
				}
			}
		}
	}

	private static void seedInitialCatalogIfEmpty(Connection con) throws SQLException {
		int restaurantCount = 0;
		try (Statement st = con.createStatement();
			 ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM RESTAURANT")) {
			if (rs.next()) {
				restaurantCount = rs.getInt(1);
			}
		}
		if (restaurantCount > 0) {
			return;
		}

		try (Statement st = con.createStatement()) {
			st.executeUpdate("INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role, is_online) "
					+ "SELECT 'Admin TastyGo', 'admin@tastygo.in', '" + PasswordUtil.hashPassword("tastygo123") + "', '9876500001', 'Bengaluru HQ', 'Admin', TRUE "
					+ "WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT WHERE email = 'admin@tastygo.in')");
			st.executeUpdate("INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role, is_online) "
					+ "SELECT 'Vikram Kitchen Partner', 'partner@tastygo.in', '" + PasswordUtil.hashPassword("tastygo123") + "', '9876500002', 'Indiranagar, Bengaluru', 'RestaurantOwner', TRUE "
					+ "WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in')");
			st.executeUpdate("INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role, is_online, current_lat, current_lng, location_updated_at) "
					+ "SELECT 'Rohan Delivery Partner', 'rohan@tastygo.in', '" + PasswordUtil.hashPassword("tastygo123") + "', '9876500003', 'Domlur Hub, Bengaluru', 'DeliveryAgent', TRUE, 12.9716, 77.6412, CURRENT_TIMESTAMP "
					+ "WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT WHERE email = 'rohan@tastygo.in')");

			st.executeUpdate("INSERT IGNORE INTO CUSTOMER (customer_id) SELECT user_id FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in'");

			int partnerId = 1;
			try (ResultSet rs = st.executeQuery("SELECT user_id FROM USER_ACCOUNT WHERE email = 'partner@tastygo.in' LIMIT 1")) {
				if (rs.next()) {
					partnerId = rs.getInt(1);
				}
			}

			st.executeUpdate("INSERT INTO RESTAURANT (restaurant_id, name, cuisine_type, delivery_time, address, admin_user_id, rating, is_active, image_path) VALUES "
					+ "(1, 'Spice Garden', 'North Indian, Tandoor, Mughlai', 28, '12th Main, Indiranagar, Bengaluru', " + partnerId + ", 4.7, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg/960px-Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg'), "
					+ "(2, 'The Biryani House', 'Hyderabadi Biryani, Kebabs', 32, 'Koramangala 5th Block, Bengaluru', " + partnerId + ", 4.8, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg'), "
					+ "(3, 'Pizza Palace', 'Wood-Fired Pizza, Italian, Pasta', 25, 'Church Street, Bengaluru', " + partnerId + ", 4.6, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg'), "
					+ "(4, 'South Indian Express', 'Dosa, Idli, Filter Coffee', 20, 'Jayanagar 4th Block, Bengaluru', " + partnerId + ", 4.7, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg'), "
					+ "(5, 'Burger Junction', 'Smash Burgers, Fries, Shakes', 22, 'HSR Layout Sector 1, Bengaluru', " + partnerId + ", 4.5, TRUE, 'https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg')");

			st.executeUpdate("INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path) VALUES "
					+ "(1, 'Paneer Butter Masala', 'Rich creamy tomato-cashew makhani gravy with char-grilled paneer cubes.', 289.00, 'Main Course', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Shahi_panner.jpg/960px-Shahi_panner.jpg'), "
					+ "(1, 'Butter Garlic Naan (2 pcs)', 'Clay-oven naan brushed with melted garlic butter and fresh coriander.', 99.00, 'Breads', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Annapurna_Naan.jpg/960px-Annapurna_Naan.jpg'), "
					+ "(1, 'Smoky Paneer Tikka Roll', 'Flaky paratha wrapped with smoky tandoori paneer and house mint chutney.', 199.00, 'Rolls', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Kolkata_Rolls.jpg/960px-Kolkata_Rolls.jpg'), "
					+ "(2, 'Chicken Biryani', 'Royal Hyderabadi dum biryani layered with saffron basmati and tender spiced chicken.', 349.00, 'Biryani', FALSE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg'), "
					+ "(2, 'Subz Zafrani Dum Biryani', 'Fragrant spiced vegetable tehri-style dum rice served with fresh salad.', 279.00, 'Biryani', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Tehri_With_Kachumbar_Salad.JPG/960px-Tehri_With_Kachumbar_Salad.JPG'), "
					+ "(2, 'Saffron Pistachio Kulfi', 'Traditional matka kulfi topped with roasted pistachios and saffron strands.', 139.00, 'Desserts', TRUE, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Matka_kulfi.jpg'), "
					+ "(3, 'Margherita Pizza', 'Wood-fired sourdough pizza topped with tomato sauce, fresh mozzarella, and basil.', 399.00, 'Pizza', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg'), "
					+ "(3, 'Molten Chocolate Lava Cake', 'Warm dark chocolate fudge cake layered with rich chocolate ganache.', 189.00, 'Desserts', TRUE, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/5/55/Chocolate_fudge_cake.jpg'), "
					+ "(4, 'Masala Dosa', 'Crispy golden ghee roast dosa served with potato masala, coconut chutney, and sambar.', 169.00, 'South Indian', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg'), "
					+ "(4, 'Classic Iced Filter Coffee', 'Authentic South Indian coffee-chicory decoction served with frothy milk.', 119.00, 'Beverages', TRUE, TRUE, 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Filter_kaapi.JPG/960px-Filter_kaapi.JPG'), "
					+ "(5, 'Classic Chicken Burger', 'Double-seared burger patty with melted cheddar, crisp lettuce, and brioche bun.', 259.00, 'Burgers', FALSE, TRUE, 'https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg'), "
					+ "(5, 'Peri-Peri Crispy Fries', 'Golden crisp French fries seasoned with tangy peri-peri spice.', 179.00, 'Starters', TRUE, TRUE, 'https://upload.wikimedia.org/wikipedia/commons/8/83/French_Fries.JPG')");
		}
	}

	private static void widenImagePathColumn(Connection con, String table) throws SQLException {
		String sql = "SELECT CHARACTER_MAXIMUM_LENGTH FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = 'image_path'";
		try (PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, table);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					int len = rs.getInt(1);
					if (len > 0 && len < 512) {
						try (Statement st = con.createStatement()) {
							st.execute("ALTER TABLE " + table + " MODIFY COLUMN image_path VARCHAR(512) NOT NULL DEFAULT 'https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg'");
						}
					}
				}
			}
		}
	}

	private static void assignDistinctRestaurantImages(Connection con) throws SQLException {
		List<String> southIndianPool = Arrays.asList(
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg",
				"https://www.themealdb.com/images/media/meals/wuxrtu1483564410.jpg",
				"https://www.themealdb.com/images/media/meals/xxpqsy1511452222.jpg"
		);
		List<String> biryaniPool = Arrays.asList(
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5a/%22Hyderabadi_Dum_Biryani%22.jpg/960px-%22Hyderabadi_Dum_Biryani%22.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kolkata_mutton_biryani.jpg/960px-Kolkata_mutton_biryani.jpg",
				"https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg",
				"https://www.themealdb.com/images/media/meals/er4d081765186828.jpg"
		);
		List<String> northIndianPool = Arrays.asList(
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg/960px-Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Shahi_panner.jpg/960px-Shahi_panner.jpg",
				"https://www.themealdb.com/images/media/meals/xxpqsy1511452222.jpg",
				"https://www.themealdb.com/images/media/meals/qptpvt1487339892.jpg",
				"https://www.themealdb.com/images/media/meals/wuxrtu1483564410.jpg"
		);
		List<String> andhraPool = Arrays.asList(
				"https://www.themealdb.com/images/media/meals/wyxwsp1486979827.jpg",
				"https://upload.wikimedia.org/wikipedia/commons/e/e1/Chickentandoori.jpg",
				"https://www.themealdb.com/images/media/meals/er4d081765186828.jpg",
				"https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg"
		);
		List<String> pizzaPool = Arrays.asList(
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg",
				"https://www.themealdb.com/images/media/meals/lrfdwz1764438393.jpg"
		);
		List<String> burgerPool = Arrays.asList(
				"https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg",
				"https://www.themealdb.com/images/media/meals/lgmnff1763789847.jpg"
		);
		List<String> allPool = Arrays.asList(
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg",
				"https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg",
				"https://upload.wikimedia.org/wikipedia/commons/e/e1/Chickentandoori.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg/960px-Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg",
				"https://www.themealdb.com/images/media/meals/wyxwsp1486979827.jpg",
				"https://www.themealdb.com/images/media/meals/er4d081765186828.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Shahi_panner.jpg/960px-Shahi_panner.jpg",
				"https://www.themealdb.com/images/media/meals/xxpqsy1511452222.jpg",
				"https://www.themealdb.com/images/media/meals/qptpvt1487339892.jpg",
				"https://www.themealdb.com/images/media/meals/wuxrtu1483564410.jpg",
				"https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg",
				"https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg",
				"https://www.themealdb.com/images/media/meals/sstssx1487349585.jpg",
				"https://upload.wikimedia.org/wikipedia/commons/c/c1/Gulab-jamun-wallpaper-1.jpg"
		);

		List<Object[]> rows = new ArrayList<>();
		Set<String> usedUrls = new HashSet<>();
		try (Statement st = con.createStatement();
			 ResultSet rs = st.executeQuery("SELECT restaurant_id, name, cuisine_type, image_path FROM RESTAURANT ORDER BY restaurant_id ASC")) {
			while (rs.next()) {
				int id = rs.getInt("restaurant_id");
				String name = rs.getString("name");
				String cuisine = rs.getString("cuisine_type");
				String img = rs.getString("image_path");
				rows.add(new Object[] { id, name, cuisine, img });
				if (img != null && img.startsWith("http") && !usedUrls.contains(img)) {
					usedUrls.add(img);
				}
			}
		}

		Set<String> seenAssigned = new HashSet<>();
		try (PreparedStatement upd = con.prepareStatement("UPDATE RESTAURANT SET image_path = ? WHERE restaurant_id = ?")) {
			int fallbackIdx = 0;
			for (Object[] row : rows) {
				int id = (Integer) row[0];
				String name = ((String) row[1] != null ? (String) row[1] : "").toLowerCase();
				String cuisine = ((String) row[2] != null ? (String) row[2] : "").toLowerCase();
				String img = (String) row[3];
				String text = name + " " + cuisine;
				boolean isBiryaniPlace = text.contains("biryani") || text.contains("biriyani") || text.contains("hyderabadi") || text.contains("paradise") || text.contains("aromas");
				boolean biryaniMismatch = isBiryaniPlace && img != null && !biryaniPool.contains(img);

				boolean needsDirectUrl = (img == null || img.trim().isEmpty() || img.startsWith("assets/") || seenAssigned.contains(img) || biryaniMismatch);
				if (!needsDirectUrl) {
					seenAssigned.add(img);
					continue;
				}

				List<String> preferred;
				if (text.contains("pizza") || text.contains("italian")) {
					preferred = pizzaPool;
				} else if (text.contains("burger") || text.contains("smash")) {
					preferred = burgerPool;
				} else if (text.contains("south indian") || text.contains("dosa") || text.contains("idli") || text.contains("ruchis")) {
					preferred = southIndianPool;
				} else if (isBiryaniPlace) {
					preferred = biryaniPool;
				} else if (text.contains("andhra") || text.contains("nagarjuna") || text.contains("shanmukha")) {
					preferred = andhraPool;
				} else {
					preferred = northIndianPool;
				}

				String chosen = pickUnused(preferred, usedUrls, seenAssigned);
				if (chosen == null) {
					chosen = pickUnused(allPool, usedUrls, seenAssigned);
				}
				if (chosen == null) {
					chosen = allPool.get(fallbackIdx % allPool.size());
					fallbackIdx++;
				}

				usedUrls.add(chosen);
				seenAssigned.add(chosen);
				upd.setString(1, chosen);
				upd.setInt(2, id);
				upd.executeUpdate();
			}
		}
	}

	private static String pickUnused(List<String> pool, Set<String> usedUrls, Set<String> seenAssigned) {
		for (String candidate : pool) {
			if (!usedUrls.contains(candidate) && !seenAssigned.contains(candidate)) {
				return candidate;
			}
		}
		for (String candidate : pool) {
			if (!seenAssigned.contains(candidate)) {
				return candidate;
			}
		}
		return null;
	}

	private static void syncMatchingMenuItemImagesAndDescriptions(Connection con) throws SQLException {
		List<Object[]> items = new ArrayList<>();
		try (Statement st = con.createStatement();
			 ResultSet rs = st.executeQuery("SELECT menu_item_id, item_name, description, image_path FROM MENU_ITEM ORDER BY menu_item_id ASC")) {
			while (rs.next()) {
				items.add(new Object[] {
						rs.getInt("menu_item_id"),
						rs.getString("item_name"),
						rs.getString("description"),
						rs.getString("image_path")
				});
			}
		}

		try (PreparedStatement upd = con.prepareStatement("UPDATE MENU_ITEM SET item_name = ?, image_path = ?, description = ? WHERE menu_item_id = ?")) {
			for (Object[] row : items) {
				int id = (Integer) row[0];
				String itemName = row[1] != null ? (String) row[1] : "";
				String desc = row[2] != null ? (String) row[2] : "";
				String curImg = row[3] != null ? (String) row[3] : "";
				String lower = itemName.toLowerCase();

				String targetName = itemName;
				String targetImg = null;
				String targetDesc = desc;
				boolean forceMismatchFix = false;

				if (lower.contains("naan")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4e/Annapurna_Naan.jpg/960px-Annapurna_Naan.jpg";
				} else if (lower.contains("dosa")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg";
				} else if (lower.contains("idli")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/1/11/Idli_Sambar.JPG";
				} else if (lower.contains("vada")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/Medu_Vadas.JPG/960px-Medu_Vadas.JPG";
				} else if (lower.contains("samosa")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/c/c4/Samosas%2C_snack_food_at_Wikipedia%27s_16th_Birthday_celebration_in_Chittagong_%2801%29.jpg/960px-Samosas%2C_snack_food_at_Wikipedia%27s_16th_Birthday_celebration_in_Chittagong_%2801%29.jpg";
				} else if (lower.contains("kulfi")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/8/8a/Matka_kulfi.jpg";
				} else if (lower.contains("payasam") || lower.contains("kheer")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Kheer.jpg/960px-Kheer.jpg";
				} else if (lower.contains("gulab") || lower.contains("jamun")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/c/c1/Gulab-jamun-wallpaper-1.jpg";
				} else if (lower.contains("lava cake") || lower.contains("chocolate")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/5/55/Chocolate_fudge_cake.jpg";
				} else if (lower.contains("pizza")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg";
				} else if (lower.contains("burger")) {
					targetImg = "https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg";
				} else if (lower.contains("fries")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/8/83/French_Fries.JPG";
					if ("Peri-Peri Crispy Fries & Shake".equalsIgnoreCase(itemName)) {
						targetName = "Peri-Peri Crispy Fries";
						forceMismatchFix = true;
					}
					if (desc.toLowerCase().contains("mango cooler")) {
						targetDesc = "Golden crisp French fries seasoned with tangy peri-peri spice.";
					}
				} else if (lower.contains("butter chicken")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg/960px-Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg";
				} else if (lower.contains("matar paneer")) {
					targetImg = "https://www.themealdb.com/images/media/meals/xxpqsy1511452222.jpg";
				} else if (lower.contains("paneer") && (lower.contains("butter") || lower.contains("shahi") || lower.contains("combo"))) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ad/Shahi_panner.jpg/960px-Shahi_panner.jpg";
				} else if (lower.contains("roll")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Kolkata_Rolls.jpg/960px-Kolkata_Rolls.jpg";
					if (curImg.contains("Tandoorimumbai") || desc.toLowerCase().contains("skewers")) {
						targetDesc = "Flaky paratha wrapped with smoky tandoori paneer and house mint chutney.";
						forceMismatchFix = true;
					}
				} else if (lower.contains("tikka") || lower.contains("tandoori")) {
					targetImg = "https://upload.wikimedia.org/wikipedia/commons/b/bd/Tandoorimumbai.jpg";
				} else if ((lower.contains("veg") || lower.contains("subz")) && lower.contains("biryani")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Tehri_With_Kachumbar_Salad.JPG/960px-Tehri_With_Kachumbar_Salad.JPG";
					if (curImg.contains("Hyderabadi_Chicken_Biryani")) {
						forceMismatchFix = true;
					}
				} else if (lower.contains("mutton") && (lower.contains("biryani") || lower.contains("biriyani"))) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1a/Kolkata_mutton_biryani.jpg/960px-Kolkata_mutton_biryani.jpg";
				} else if (lower.contains("biryani") || lower.contains("biriyani")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg";
				} else if (lower.contains("dal") || lower.contains("thali") || lower.contains("meal")) {
					targetImg = "https://www.themealdb.com/images/media/meals/wuxrtu1483564410.jpg";
				} else if (lower.contains("chow mein") || lower.contains("noodles")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a6/Homemade_Chow_mein_with_shrimps_and_meat_with_a_choy_and_Choung.jpg/960px-Homemade_Chow_mein_with_shrimps_and_meat_with_a_choy_and_Choung.jpg";
				} else if (lower.contains("coffee")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Filter_kaapi.JPG/960px-Filter_kaapi.JPG";
					if (curImg.contains("Salt_lassi")) {
						forceMismatchFix = true;
					}
				} else if (lower.contains("lassi") || lower.contains("shake")) {
					targetImg = "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f1/Salt_lassi.jpg/960px-Salt_lassi.jpg";
				}

				if (targetImg != null && (curImg.trim().isEmpty() || curImg.startsWith("assets/") || forceMismatchFix || !desc.equals(targetDesc))) {
					upd.setString(1, targetName);
					upd.setString(2, targetImg);
					upd.setString(3, targetDesc);
					upd.setInt(4, id);
					upd.executeUpdate();
				}
			}
		}
	}
}
