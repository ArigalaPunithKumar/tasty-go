package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.OrderItemDAO;
import com.tastygo.model.OrderItem;
import com.tastygo.util.DBConnection;

public class OrderItemDAOImpl implements OrderItemDAO {

	private static final String INSERT_ORDER_ITEM_QUERY =
			"INSERT INTO ORDER_ITEM (order_id, menu_item_id, quantity, item_price, item_total, cooking_request) VALUES (?, ?, ?, ?, ?, ?)";
	private static final String SELECT_ITEMS_BY_ORDER_QUERY =
			"SELECT oi.*, m.item_name, m.image_path AS item_image FROM ORDER_ITEM oi LEFT JOIN MENU_ITEM m ON oi.menu_item_id = m.menu_item_id WHERE oi.order_id = ? ORDER BY oi.order_item_id ASC";

	@Override
	public void addOrderItem(OrderItem orderItem) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_ORDER_ITEM_QUERY)) {
			pstmt.setInt(1, orderItem.getOrderId());
			pstmt.setInt(2, orderItem.getMenuItemId());
			pstmt.setInt(3, orderItem.getQuantity());
			pstmt.setDouble(4, orderItem.getItemPrice());
			pstmt.setDouble(5, orderItem.getItemTotal());
			pstmt.setString(6, orderItem.getCookingRequest());
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void addOrderItemsBatch(List<OrderItem> orderItems) {
		if (orderItems == null || orderItems.isEmpty()) {
			return;
		}
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_ORDER_ITEM_QUERY)) {
			for (OrderItem item : orderItems) {
				pstmt.setInt(1, item.getOrderId());
				pstmt.setInt(2, item.getMenuItemId());
				pstmt.setInt(3, item.getQuantity());
				pstmt.setDouble(4, item.getItemPrice());
				pstmt.setDouble(5, item.getItemTotal());
				pstmt.setString(6, item.getCookingRequest());
				pstmt.addBatch();
			}
			pstmt.executeBatch();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public List<OrderItem> getOrderItems(int orderId) {
		List<OrderItem> items = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ITEMS_BY_ORDER_QUERY)) {
			pstmt.setInt(1, orderId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					items.add(extractOrderItemFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return items;
	}

	private OrderItem extractOrderItemFromResultSet(ResultSet rs) throws SQLException {
		OrderItem item = new OrderItem();
		item.setOrderItemId(rs.getInt("order_item_id"));
		item.setOrderId(rs.getInt("order_id"));
		item.setMenuItemId(rs.getInt("menu_item_id"));
		item.setItemName(rs.getString("item_name"));
		try {
			item.setItemImagePath(rs.getString("item_image"));
		} catch (SQLException ignored) {
		}
		item.setQuantity(rs.getInt("quantity"));
		item.setItemPrice(rs.getDouble("item_price"));
		item.setItemTotal(rs.getDouble("item_total"));
		try {
			item.setCookingRequest(rs.getString("cooking_request"));
		} catch (SQLException ignored) {
		}
		return item;
	}
}
