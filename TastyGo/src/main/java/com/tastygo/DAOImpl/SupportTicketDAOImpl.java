package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.SupportTicketDAO;
import com.tastygo.model.SupportMessage;
import com.tastygo.model.SupportTicket;
import com.tastygo.util.DBConnection;

public class SupportTicketDAOImpl implements SupportTicketDAO {

	private static final String ENSURE_CUSTOMER_QUERY =
			"INSERT IGNORE INTO CUSTOMER (customer_id) VALUES (?)";
	private static final String INSERT_TICKET_QUERY =
			"INSERT INTO SUPPORT_TICKET (customer_id, raised_by_role, restaurant_id, order_id, subject, proof_image_path, priority, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String INSERT_MESSAGE_QUERY =
			"INSERT INTO SUPPORT_MESSAGE (ticket_id, sender_user_id, message, created_at) VALUES (?, ?, ?, ?)";
	private static final String SELECT_ALL_TICKETS_QUERY =
			"SELECT t.*, u.full_name AS raised_by_name, u.role AS user_role, r.name AS restaurant_name "
			+ "FROM SUPPORT_TICKET t "
			+ "LEFT JOIN USER_ACCOUNT u ON t.customer_id = u.user_id "
			+ "LEFT JOIN RESTAURANT r ON t.restaurant_id = r.restaurant_id "
			+ "ORDER BY t.created_at DESC, t.ticket_id DESC";
	private static final String SELECT_TICKETS_BY_USER_QUERY =
			"SELECT t.*, u.full_name AS raised_by_name, u.role AS user_role, r.name AS restaurant_name "
			+ "FROM SUPPORT_TICKET t "
			+ "LEFT JOIN USER_ACCOUNT u ON t.customer_id = u.user_id "
			+ "LEFT JOIN RESTAURANT r ON t.restaurant_id = r.restaurant_id "
			+ "WHERE t.customer_id = ? "
			+ "ORDER BY t.created_at DESC, t.ticket_id DESC";
	private static final String SELECT_MESSAGES_BY_TICKET_QUERY =
			"SELECT m.*, u.full_name AS sender_name, u.role AS sender_role "
			+ "FROM SUPPORT_MESSAGE m "
			+ "LEFT JOIN USER_ACCOUNT u ON m.sender_user_id = u.user_id "
			+ "WHERE m.ticket_id = ? ORDER BY m.created_at ASC, m.message_id ASC";
	private static final String UPDATE_TICKET_STATUS_QUERY =
			"UPDATE SUPPORT_TICKET SET status = ?, closed_at = ? WHERE ticket_id = ?";

	@Override
	public int createTicket(SupportTicket ticket, String initialMessage) {
		int ticketId = 0;
		Connection con = null;
		try {
			con = DBConnection.getConnection();
			con.setAutoCommit(false);

			try (PreparedStatement custStmt = con.prepareStatement(ENSURE_CUSTOMER_QUERY)) {
				custStmt.setInt(1, ticket.getCustomerId());
				custStmt.executeUpdate();
			}

			try (PreparedStatement pstmt = con.prepareStatement(INSERT_TICKET_QUERY, Statement.RETURN_GENERATED_KEYS)) {
				pstmt.setInt(1, ticket.getCustomerId());
				pstmt.setString(2, ticket.getRaisedByRole() != null ? ticket.getRaisedByRole() : "Customer");
				if (ticket.getRestaurantId() > 0) {
					pstmt.setInt(3, ticket.getRestaurantId());
				} else {
					pstmt.setNull(3, Types.BIGINT);
				}
				if (ticket.getOrderId() > 0) {
					pstmt.setInt(4, ticket.getOrderId());
				} else {
					pstmt.setNull(4, Types.BIGINT);
				}
				pstmt.setString(5, ticket.getSubject());
				pstmt.setString(6, ticket.getProofImagePath());
				pstmt.setString(7, ticket.getPriority() != null ? ticket.getPriority() : "MEDIUM");
				pstmt.setString(8, ticket.getStatus() != null ? ticket.getStatus() : "OPEN");
				pstmt.setTimestamp(9, new Timestamp(System.currentTimeMillis()));

				int rows = pstmt.executeUpdate();
				if (rows > 0) {
					try (ResultSet keys = pstmt.getGeneratedKeys()) {
						if (keys.next()) {
							ticketId = keys.getInt(1);
							ticket.setTicketId(ticketId);
						}
					}
				}
			}

			if (ticketId > 0 && initialMessage != null && !initialMessage.trim().isEmpty()) {
				try (PreparedStatement msgStmt = con.prepareStatement(INSERT_MESSAGE_QUERY)) {
					msgStmt.setInt(1, ticketId);
					msgStmt.setInt(2, ticket.getCustomerId());
					msgStmt.setString(3, initialMessage.trim());
					msgStmt.setTimestamp(4, new Timestamp(System.currentTimeMillis()));
					msgStmt.executeUpdate();
				}
			}

			con.commit();
		} catch (SQLException e) {
			ticketId = 0;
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
		return ticketId;
	}

	@Override
	public List<SupportTicket> getAllTickets() {
		List<SupportTicket> tickets = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ALL_TICKETS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			while (rs.next()) {
				tickets.add(extractTicketFromResultSet(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return tickets;
	}

	@Override
	public List<SupportTicket> getTicketsByUser(int userId) {
		List<SupportTicket> tickets = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_TICKETS_BY_USER_QUERY)) {
			pstmt.setInt(1, userId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					tickets.add(extractTicketFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return tickets;
	}

	@Override
	public List<SupportMessage> getMessagesByTicket(int ticketId) {
		List<SupportMessage> messages = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_MESSAGES_BY_TICKET_QUERY)) {
			pstmt.setInt(1, ticketId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					messages.add(extractMessageFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return messages;
	}

	@Override
	public void addMessage(int ticketId, int senderUserId, String message) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_MESSAGE_QUERY)) {
			pstmt.setInt(1, ticketId);
			pstmt.setInt(2, senderUserId);
			pstmt.setString(3, message);
			pstmt.setTimestamp(4, new Timestamp(System.currentTimeMillis()));
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void updateTicketStatus(int ticketId, String status) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_TICKET_STATUS_QUERY)) {
			boolean closed = "CLOSED".equalsIgnoreCase(status) || "RESOLVED".equalsIgnoreCase(status);
			pstmt.setString(1, status);
			if (closed) {
				pstmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
			} else {
				pstmt.setNull(2, Types.TIMESTAMP);
			}
			pstmt.setInt(3, ticketId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	private SupportTicket extractTicketFromResultSet(ResultSet rs) throws SQLException {
		SupportTicket ticket = new SupportTicket();
		ticket.setTicketId(rs.getInt("ticket_id"));
		ticket.setCustomerId(rs.getInt("customer_id"));
		ticket.setRaisedByName(rs.getString("raised_by_name"));
		String roleCol = rs.getString("raised_by_role");
		String userRole = rs.getString("user_role");
		ticket.setRaisedByRole((roleCol != null && !roleCol.isEmpty()) ? roleCol : userRole);
		ticket.setRestaurantId(rs.getInt("restaurant_id"));
		ticket.setRestaurantName(rs.getString("restaurant_name"));
		ticket.setOrderId(rs.getInt("order_id"));
		ticket.setAssignedToUserId(rs.getInt("assigned_to_user_id"));
		ticket.setSubject(rs.getString("subject"));
		try {
			ticket.setProofImagePath(rs.getString("proof_image_path"));
		} catch (SQLException ignored) {
		}
		ticket.setPriority(rs.getString("priority"));
		ticket.setStatus(rs.getString("status"));
		ticket.setCreatedAt(rs.getTimestamp("created_at"));
		ticket.setClosedAt(rs.getTimestamp("closed_at"));
		return ticket;
	}

	private SupportMessage extractMessageFromResultSet(ResultSet rs) throws SQLException {
		SupportMessage m = new SupportMessage();
		m.setMessageId(rs.getInt("message_id"));
		m.setTicketId(rs.getInt("ticket_id"));
		m.setSenderUserId(rs.getInt("sender_user_id"));
		m.setSenderName(rs.getString("sender_name"));
		m.setSenderRole(rs.getString("sender_role"));
		m.setMessage(rs.getString("message"));
		m.setCreatedAt(rs.getTimestamp("created_at"));
		return m;
	}
}
