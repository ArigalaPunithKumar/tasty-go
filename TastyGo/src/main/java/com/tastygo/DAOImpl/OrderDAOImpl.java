package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.Payment;
import com.tastygo.util.DBConnection;

public class OrderDAOImpl implements OrderDAO {

	private static final String INSERT_ORDER_QUERY =
			"INSERT INTO FOOD_ORDER (customer_id, restaurant_id, order_date, total_amount, status, payment_mode, delivery_address, customer_lat, customer_lng, cooking_requests) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String INSERT_ORDER_ITEM_QUERY =
			"INSERT INTO ORDER_ITEM (order_id, menu_item_id, quantity, item_price, item_total, cooking_request) VALUES (?, ?, ?, ?, ?, ?)";
	private static final String INSERT_PAYMENT_QUERY =
			"INSERT INTO PAYMENT (order_id, customer_id, payment_mode, payment_status, transaction_ref, amount, tip_amount, discount_amount, paid_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String LOCK_MENU_ITEM_QUERY =
			"SELECT price, is_available FROM MENU_ITEM WHERE menu_item_id = ? FOR UPDATE";
	private static final String ADD_LOYALTY_POINTS_QUERY =
			"UPDATE USER_ACCOUNT SET loyalty_points = loyalty_points + ? WHERE user_id = ?";
	private static final String ENSURE_CUSTOMER_QUERY =
			"INSERT IGNORE INTO CUSTOMER (customer_id) VALUES (?)";
	private static final String SELECT_ORDER_BY_ID_QUERY =
			"SELECT o.*, r.name AS restaurant_name, r.address AS restaurant_address, r.lat AS restaurant_lat, r.lng AS restaurant_lng, u.full_name AS customer_name, u.phone AS customer_phone "
			+ "FROM FOOD_ORDER o LEFT JOIN RESTAURANT r ON o.restaurant_id = r.restaurant_id "
			+ "LEFT JOIN USER_ACCOUNT u ON o.customer_id = u.user_id WHERE o.order_id = ?";
	private static final String SELECT_ORDERS_BY_USER_QUERY =
			"SELECT o.*, r.name AS restaurant_name, r.address AS restaurant_address, r.lat AS restaurant_lat, r.lng AS restaurant_lng, u.full_name AS customer_name, u.phone AS customer_phone "
			+ "FROM FOOD_ORDER o LEFT JOIN RESTAURANT r ON o.restaurant_id = r.restaurant_id "
			+ "LEFT JOIN USER_ACCOUNT u ON o.customer_id = u.user_id WHERE o.customer_id = ? ORDER BY o.order_date DESC, o.order_id DESC";
	private static final String SELECT_ORDERS_BY_RESTAURANT_QUERY =
			"SELECT o.*, r.name AS restaurant_name, r.address AS restaurant_address, r.lat AS restaurant_lat, r.lng AS restaurant_lng, u.full_name AS customer_name, u.phone AS customer_phone "
			+ "FROM FOOD_ORDER o LEFT JOIN RESTAURANT r ON o.restaurant_id = r.restaurant_id "
			+ "LEFT JOIN USER_ACCOUNT u ON o.customer_id = u.user_id WHERE o.restaurant_id = ? ORDER BY o.order_date DESC, o.order_id DESC";
	private static final String SELECT_ALL_ORDERS_QUERY =
			"SELECT o.*, r.name AS restaurant_name, r.address AS restaurant_address, r.lat AS restaurant_lat, r.lng AS restaurant_lng, u.full_name AS customer_name, u.phone AS customer_phone "
			+ "FROM FOOD_ORDER o LEFT JOIN RESTAURANT r ON o.restaurant_id = r.restaurant_id "
			+ "LEFT JOIN USER_ACCOUNT u ON o.customer_id = u.user_id ORDER BY o.order_date DESC, o.order_id DESC";
	private static final String SELECT_ORDERS_VISIBLE_TO_AGENT_QUERY =
			"SELECT o.*, r.name AS restaurant_name, r.address AS restaurant_address, r.lat AS restaurant_lat, r.lng AS restaurant_lng, u.full_name AS customer_name, u.phone AS customer_phone "
			+ "FROM FOOD_ORDER o LEFT JOIN RESTAURANT r ON o.restaurant_id = r.restaurant_id "
			+ "LEFT JOIN USER_ACCOUNT u ON o.customer_id = u.user_id "
			+ "WHERE o.delivery_agent_id IS NULL OR o.delivery_agent_id = ? "
			+ "ORDER BY o.order_date DESC, o.order_id DESC";
	private static final String SELECT_CLAIMED_BY_OTHER_IDS_QUERY =
			"SELECT order_id FROM FOOD_ORDER WHERE delivery_agent_id IS NOT NULL AND delivery_agent_id <> ?";
	private static final String CLAIM_ORDER_FOR_AGENT_QUERY =
			"UPDATE FOOD_ORDER SET delivery_agent_id = ? "
			+ "WHERE order_id = ? AND delivery_agent_id IS NULL AND status NOT IN ('DELIVERED', 'CANCELLED', 'REFUNDED')";
	private static final String UPDATE_ORDER_STATUS_FOR_AGENT_QUERY =
			"UPDATE FOOD_ORDER SET status = ?, delivery_agent_id = COALESCE(delivery_agent_id, ?) "
			+ "WHERE order_id = ? AND (delivery_agent_id IS NULL OR delivery_agent_id = ?)";
	private static final String UPDATE_ORDER_STATUS_QUERY =
			"UPDATE FOOD_ORDER SET status = ? WHERE order_id = ?";
	private static final String DELETE_ORDER_QUERY =
			"DELETE FROM FOOD_ORDER WHERE order_id = ?";

	@Override
	public int addOrder(Order order) {
		int orderId = 0;
		try (Connection con = DBConnection.getConnection()) {
			try (PreparedStatement custStmt = con.prepareStatement(ENSURE_CUSTOMER_QUERY)) {
				custStmt.setInt(1, order.getCustomerId());
				custStmt.executeUpdate();
			}
			try (PreparedStatement pstmt = con.prepareStatement(INSERT_ORDER_QUERY, Statement.RETURN_GENERATED_KEYS)) {
				pstmt.setInt(1, order.getCustomerId());
				pstmt.setInt(2, order.getRestaurantId());
				pstmt.setTimestamp(3,
						order.getOrderDate() != null ? order.getOrderDate() : new Timestamp(System.currentTimeMillis()));
				pstmt.setDouble(4, order.getTotalAmount());
				pstmt.setString(5, order.getStatus() != null ? order.getStatus() : "PLACED");
				pstmt.setString(6, order.getPaymentMode());
				pstmt.setString(7, order.getDeliveryAddress());
				if (order.getCustomerLat() != null && order.getCustomerLng() != null) {
					pstmt.setDouble(8, order.getCustomerLat());
					pstmt.setDouble(9, order.getCustomerLng());
				} else {
					pstmt.setNull(8, java.sql.Types.DOUBLE);
					pstmt.setNull(9, java.sql.Types.DOUBLE);
				}
				pstmt.setString(10, order.getCookingRequests());

				int affectedRows = pstmt.executeUpdate();
				if (affectedRows > 0) {
					try (ResultSet res = pstmt.getGeneratedKeys()) {
						if (res.next()) {
							orderId = res.getInt(1);
							order.setOrderId(orderId);
						}
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return orderId;
	}

	@Override
	public int placeOrderWithItems(Order order, List<OrderItem> orderItems) {
		return placeOrderWithItemsAndPayment(order, orderItems, null);
	}

	@Override
	public int placeOrderWithItemsAndPayment(Order order, List<OrderItem> orderItems, Payment payment) {
		int orderId = 0;
		Connection con = null;
		try {
			con = DBConnection.getConnection();
			con.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
			con.setAutoCommit(false);

			try (PreparedStatement custStmt = con.prepareStatement(ENSURE_CUSTOMER_QUERY)) {
				custStmt.setInt(1, order.getCustomerId());
				custStmt.executeUpdate();
			}

			// Lock and re-verify menu items inside the transaction (Isolation & Consistency)
			if (orderItems != null && !orderItems.isEmpty()) {
				try (PreparedStatement lockStmt = con.prepareStatement(LOCK_MENU_ITEM_QUERY)) {
					for (OrderItem item : orderItems) {
						if (item.getQuantity() <= 0) {
							throw new SQLException("Invalid item quantity: " + item.getQuantity());
						}
						lockStmt.setInt(1, item.getMenuItemId());
						try (ResultSet rs = lockStmt.executeQuery()) {
							if (!rs.next() || !rs.getBoolean("is_available")) {
								throw new SQLException("Menu item unavailable or missing: " + item.getMenuItemId());
							}
							double lockedPrice = rs.getDouble("price");
							item.setItemPrice(lockedPrice);
							item.setItemTotal(lockedPrice * item.getQuantity());
						}
					}
				}
			}

			try (PreparedStatement orderStmt = con.prepareStatement(INSERT_ORDER_QUERY, Statement.RETURN_GENERATED_KEYS)) {
				orderStmt.setInt(1, order.getCustomerId());
				orderStmt.setInt(2, order.getRestaurantId());
				orderStmt.setTimestamp(3,
						order.getOrderDate() != null ? order.getOrderDate() : new Timestamp(System.currentTimeMillis()));
				orderStmt.setDouble(4, order.getTotalAmount());
				orderStmt.setString(5, order.getStatus() != null ? order.getStatus() : "PLACED");
				orderStmt.setString(6, order.getPaymentMode());
				orderStmt.setString(7, order.getDeliveryAddress());
				if (order.getCustomerLat() != null && order.getCustomerLng() != null) {
					orderStmt.setDouble(8, order.getCustomerLat());
					orderStmt.setDouble(9, order.getCustomerLng());
				} else {
					orderStmt.setNull(8, java.sql.Types.DOUBLE);
					orderStmt.setNull(9, java.sql.Types.DOUBLE);
				}
				orderStmt.setString(10, order.getCookingRequests());

				int affectedRows = orderStmt.executeUpdate();
				if (affectedRows > 0) {
					try (ResultSet res = orderStmt.getGeneratedKeys()) {
						if (res.next()) {
							orderId = res.getInt(1);
							order.setOrderId(orderId);
						}
					}
				}
			}

			if (orderId <= 0) {
				throw new SQLException("Failed to generate FOOD_ORDER key.");
			}

			if (orderItems != null && !orderItems.isEmpty()) {
				try (PreparedStatement itemStmt = con.prepareStatement(INSERT_ORDER_ITEM_QUERY)) {
					for (OrderItem item : orderItems) {
						item.setOrderId(orderId);
						itemStmt.setInt(1, orderId);
						itemStmt.setInt(2, item.getMenuItemId());
						itemStmt.setInt(3, item.getQuantity());
						itemStmt.setDouble(4, item.getItemPrice());
						itemStmt.setDouble(5, item.getItemTotal());
						itemStmt.setString(6, item.getCookingRequest());
						itemStmt.addBatch();
					}
					itemStmt.executeBatch();
				}
			}

			if (payment != null) {
				if (payment.getAmount() < 0) {
					throw new SQLException("Payment amount cannot be negative.");
				}
				payment.setOrderId(orderId);
				payment.setCustomerId(order.getCustomerId());
				try (PreparedStatement payStmt = con.prepareStatement(INSERT_PAYMENT_QUERY, Statement.RETURN_GENERATED_KEYS)) {
					payStmt.setInt(1, orderId);
					payStmt.setInt(2, payment.getCustomerId());
					payStmt.setString(3, payment.getPaymentMode());
					payStmt.setString(4, payment.getPaymentStatus() != null ? payment.getPaymentStatus() : "SUCCESS");
					payStmt.setString(5, payment.getTransactionRef());
					payStmt.setDouble(6, payment.getAmount());
					payStmt.setDouble(7, payment.getTipAmount());
					payStmt.setDouble(8, payment.getDiscountAmount());
					payStmt.setTimestamp(9,
							payment.getPaidAt() != null ? payment.getPaidAt() : new Timestamp(System.currentTimeMillis()));
					payStmt.executeUpdate();
					try (ResultSet payKeys = payStmt.getGeneratedKeys()) {
						if (payKeys.next()) {
							payment.setPaymentId(payKeys.getInt(1));
						}
					}
				}
			}

		if (orderId > 0) {
			try (PreparedStatement ptsStmt = con.prepareStatement(ADD_LOYALTY_POINTS_QUERY)) {
				ptsStmt.setInt(1, 25);
				ptsStmt.setInt(2, order.getCustomerId());
				ptsStmt.executeUpdate();
			}
		}

			con.commit();
		} catch (SQLException e) {
			orderId = 0;
			if (con != null) {
				try {
					con.rollback();
				} catch (SQLException ex) {
					ex.printStackTrace();
				}
			}
			e.printStackTrace();
		} finally {
			if (con != null) {
				try {
					con.setAutoCommit(true);
					con.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		}
		return orderId;
	}

	@Override
	public Order getOrder(int orderId) {
		Order order = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ORDER_BY_ID_QUERY)) {
			pstmt.setInt(1, orderId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					order = extractOrderFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return order;
	}

	@Override
	public List<Order> getAllOrdersByUser(int customerId) {
		List<Order> orders = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ORDERS_BY_USER_QUERY)) {
			pstmt.setInt(1, customerId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					orders.add(extractOrderFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return orders;
	}

	@Override
	public List<Order> getAllOrdersByRestaurant(int restaurantId) {
		List<Order> orders = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ORDERS_BY_RESTAURANT_QUERY)) {
			pstmt.setInt(1, restaurantId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					orders.add(extractOrderFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return orders;
	}

	@Override
	public List<Order> getAllOrders() {
		List<Order> orders = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ALL_ORDERS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			while (rs.next()) {
				orders.add(extractOrderFromResultSet(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return orders;
	}

	@Override
	public List<Order> getOrdersVisibleToDeliveryAgent(int deliveryAgentId) {
		List<Order> orders = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ORDERS_VISIBLE_TO_AGENT_QUERY)) {
			pstmt.setInt(1, deliveryAgentId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					orders.add(extractOrderFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return orders;
	}

	@Override
	public List<Integer> getOrderIdsClaimedByOtherAgent(int deliveryAgentId) {
		List<Integer> ids = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_CLAIMED_BY_OTHER_IDS_QUERY)) {
			pstmt.setInt(1, deliveryAgentId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					ids.add(rs.getInt("order_id"));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return ids;
	}

	@Override
	public boolean claimOrderForDelivery(int orderId, int deliveryAgentId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(CLAIM_ORDER_FOR_AGENT_QUERY)) {
			pstmt.setInt(1, deliveryAgentId);
			pstmt.setInt(2, orderId);
			return pstmt.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return false;
	}

	@Override
	public boolean updateOrderStatusForDeliveryAgent(int orderId, int deliveryAgentId, String status) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_ORDER_STATUS_FOR_AGENT_QUERY)) {
			pstmt.setString(1, status);
			pstmt.setInt(2, deliveryAgentId);
			pstmt.setInt(3, orderId);
			pstmt.setInt(4, deliveryAgentId);
			return pstmt.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return false;
	}

	@Override
	public void updateOrderStatus(int orderId, String status) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_ORDER_STATUS_QUERY)) {
			pstmt.setString(1, status);
			pstmt.setInt(2, orderId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public boolean assignDeliveryAgent(int orderId, int deliveryAgentId) {
		String sql = "UPDATE FOOD_ORDER SET delivery_agent_id = ? WHERE order_id = ?";
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(sql)) {
			if (deliveryAgentId > 0) {
				pstmt.setInt(1, deliveryAgentId);
			} else {
				pstmt.setNull(1, java.sql.Types.BIGINT);
			}
			pstmt.setInt(2, orderId);
			return pstmt.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return false;
	}

	@Override
	public boolean updateOrderDeliveryAddress(int orderId, int customerId, String deliveryAddress) {
		String sql = "UPDATE FOOD_ORDER SET delivery_address = ? WHERE order_id = ? AND customer_id = ?";
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(sql)) {
			pstmt.setString(1, deliveryAddress);
			pstmt.setInt(2, orderId);
			pstmt.setInt(3, customerId);
			return pstmt.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return false;
	}

	@Override
	public boolean updateOrderCustomerLocation(int orderId, int customerId, String deliveryAddress, double lat, double lng) {
		String sql = "UPDATE FOOD_ORDER SET delivery_address = ?, customer_lat = ?, customer_lng = ? WHERE order_id = ? AND customer_id = ?";
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(sql)) {
			pstmt.setString(1, deliveryAddress);
			pstmt.setDouble(2, lat);
			pstmt.setDouble(3, lng);
			pstmt.setInt(4, orderId);
			pstmt.setInt(5, customerId);
			return pstmt.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return false;
	}

	@Override
	public void deleteOrder(int orderId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(DELETE_ORDER_QUERY)) {
			pstmt.setInt(1, orderId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	private Order extractOrderFromResultSet(ResultSet rs) throws SQLException {
		Order order = new Order();
		order.setOrderId(rs.getInt("order_id"));
		order.setCustomerId(rs.getInt("customer_id"));
		try {
			Object rawAgent = rs.getObject("delivery_agent_id");
			order.setDeliveryAgentId(rawAgent != null ? ((Number) rawAgent).intValue() : null);
		} catch (SQLException ignored) {
		}
		order.setRestaurantId(rs.getInt("restaurant_id"));
		order.setRestaurantName(rs.getString("restaurant_name"));
		try {
			order.setRestaurantAddress(rs.getString("restaurant_address"));
			order.setCustomerName(rs.getString("customer_name"));
			order.setCustomerPhone(rs.getString("customer_phone"));
		} catch (SQLException ignored) {
		}
		order.setOrderDate(rs.getTimestamp("order_date"));
		order.setTotalAmount(rs.getDouble("total_amount"));
		order.setStatus(rs.getString("status"));
		order.setPaymentMode(rs.getString("payment_mode"));
		order.setDeliveryAddress(rs.getString("delivery_address"));
		try {
			Object cLat = rs.getObject("customer_lat");
			Object cLng = rs.getObject("customer_lng");
			order.setCustomerLat(cLat != null ? ((Number) cLat).doubleValue() : null);
			order.setCustomerLng(cLng != null ? ((Number) cLng).doubleValue() : null);
			Object rLat = rs.getObject("restaurant_lat");
			Object rLng = rs.getObject("restaurant_lng");
			order.setRestaurantLat(rLat != null ? ((Number) rLat).doubleValue() : null);
			order.setRestaurantLng(rLng != null ? ((Number) rLng).doubleValue() : null);
		} catch (SQLException ignored) {
		}
		try {
			order.setCookingRequests(rs.getString("cooking_requests"));
		} catch (SQLException ignored) {
		}
		return order;
	}
}
