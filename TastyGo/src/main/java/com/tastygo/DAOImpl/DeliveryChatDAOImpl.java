package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.model.DeliveryChatMessage;
import com.tastygo.util.DBConnection;

public class DeliveryChatDAOImpl {

	private static final String INSERT_CHAT_QUERY =
			"INSERT INTO DELIVERY_CHAT_MESSAGE (order_id, sender_user_id, sender_role, message, created_at) VALUES (?, ?, ?, ?, ?)";
	private static final String SELECT_CHAT_BY_ORDER_QUERY =
			"SELECT c.*, u.full_name AS sender_name FROM DELIVERY_CHAT_MESSAGE c "
			+ "LEFT JOIN USER_ACCOUNT u ON c.sender_user_id = u.user_id "
			+ "WHERE c.order_id = ? ORDER BY c.created_at ASC, c.message_id ASC";

	public void addMessage(int orderId, int senderUserId, String senderRole, String message) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_CHAT_QUERY)) {
			pstmt.setInt(1, orderId);
			pstmt.setInt(2, senderUserId);
			pstmt.setString(3, senderRole);
			pstmt.setString(4, message);
			pstmt.setTimestamp(5, new Timestamp(System.currentTimeMillis()));
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	public List<DeliveryChatMessage> getMessagesByOrderId(int orderId) {
		List<DeliveryChatMessage> messages = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_CHAT_BY_ORDER_QUERY)) {
			pstmt.setInt(1, orderId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					DeliveryChatMessage m = new DeliveryChatMessage();
					m.setMessageId(rs.getInt("message_id"));
					m.setOrderId(rs.getInt("order_id"));
					m.setSenderUserId(rs.getInt("sender_user_id"));
					m.setSenderName(rs.getString("sender_name"));
					m.setSenderRole(rs.getString("sender_role"));
					m.setMessage(rs.getString("message"));
					m.setCreatedAt(rs.getTimestamp("created_at"));
					messages.add(m);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return messages;
	}
}
