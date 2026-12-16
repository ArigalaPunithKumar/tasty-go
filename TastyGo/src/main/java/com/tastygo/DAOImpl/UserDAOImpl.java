package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.UserDAO;
import com.tastygo.model.User;
import com.tastygo.util.DBConnection;

public class UserDAOImpl implements UserDAO {

	private static final String INSERT_USER_QUERY =
			"INSERT INTO USER_ACCOUNT (full_name, email, password, phone, address, role, created_date) VALUES (?, ?, ?, ?, ?, ?, ?)";
	private static final String INSERT_CUSTOMER_QUERY =
			"INSERT IGNORE INTO CUSTOMER (customer_id) VALUES (?)";
	private static final String SELECT_USER_BY_ID_QUERY =
			"SELECT * FROM USER_ACCOUNT WHERE user_id = ?";
	private static final String SELECT_USER_BY_EMAIL_QUERY =
			"SELECT * FROM USER_ACCOUNT WHERE LOWER(TRIM(email)) = LOWER(TRIM(?))";
	private static final String UPDATE_USER_QUERY =
			"UPDATE USER_ACCOUNT SET full_name = ?, email = ?, password = ?, phone = ?, address = ?, role = ?, last_login_date = ?, veg_only = ? WHERE user_id = ?";
	private static final String UPDATE_LAST_LOGIN_QUERY =
			"UPDATE USER_ACCOUNT SET last_login_date = ? WHERE user_id = ?";
	private static final String UPDATE_ONLINE_STATUS_QUERY =
			"UPDATE USER_ACCOUNT SET is_online = ? WHERE user_id = ?";
	private static final String UPDATE_LIVE_LOCATION_QUERY =
			"UPDATE USER_ACCOUNT SET current_lat = ?, current_lng = ?, location_updated_at = ? WHERE user_id = ?";
	private static final String COUNT_ONLINE_AGENTS_QUERY =
			"SELECT COUNT(*) FROM USER_ACCOUNT WHERE role = 'DeliveryAgent' AND is_online = TRUE";
	private static final String SELECT_ACTIVE_AGENT_QUERY =
			"SELECT * FROM USER_ACCOUNT WHERE role = 'DeliveryAgent' AND is_online = TRUE ORDER BY user_id ASC LIMIT 1";
	private static final String DELETE_USER_QUERY =
			"DELETE FROM USER_ACCOUNT WHERE user_id = ?";
	private static final String SELECT_ALL_USERS_QUERY =
			"SELECT * FROM USER_ACCOUNT ORDER BY user_id ASC";

	private static final ThreadLocal<String> LAST_ERROR = new ThreadLocal<>();

	public static String getLastError() {
		String err = LAST_ERROR.get();
		LAST_ERROR.remove();
		return err;
	}

	@Override
	public int addUser(User user) {
		LAST_ERROR.remove();
		int generatedUserId = 0;
		Connection con = null;
		try {
			con = DBConnection.getConnection();
			con.setAutoCommit(false);

			try (PreparedStatement pstmt = con.prepareStatement(INSERT_USER_QUERY, Statement.RETURN_GENERATED_KEYS)) {
				pstmt.setString(1, user.getFullName());
				pstmt.setString(2, user.getEmail());
				pstmt.setString(3, user.getPassword());
				pstmt.setString(4, user.getPhone());
				pstmt.setString(5, user.getAddress());
				pstmt.setString(6, (user.getRole() != null && !user.getRole().isEmpty()) ? user.getRole() : "Customer");
				pstmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));

				int rowsAffected = pstmt.executeUpdate();
				if (rowsAffected > 0) {
					try (ResultSet keys = pstmt.getGeneratedKeys()) {
						if (keys.next()) {
							generatedUserId = keys.getInt(1);
							user.setUserId(generatedUserId);
						}
					}
				}
			}

			if (generatedUserId > 0) {
				try (PreparedStatement custStmt = con.prepareStatement(INSERT_CUSTOMER_QUERY)) {
					custStmt.setInt(1, generatedUserId);
					custStmt.executeUpdate();
				}
			}

			con.commit();
		} catch (SQLException e) {
			LAST_ERROR.set(e.getMessage());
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
		return generatedUserId;
	}

	@Override
	public User getUser(int userId) {
		User user = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_USER_BY_ID_QUERY)) {
			pstmt.setInt(1, userId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					user = extractUserFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return user;
	}

	@Override
	public User getUserByEmail(String email) {
		User user = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_USER_BY_EMAIL_QUERY)) {
			pstmt.setString(1, email);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					user = extractUserFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return user;
	}

	@Override
	public void updateUser(User user) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_USER_QUERY)) {
			pstmt.setString(1, user.getFullName());
			pstmt.setString(2, user.getEmail());
			pstmt.setString(3, user.getPassword());
			pstmt.setString(4, user.getPhone());
			pstmt.setString(5, user.getAddress());
			pstmt.setString(6, user.getRole());
			pstmt.setTimestamp(7, user.getLastLoginDate());
			pstmt.setBoolean(8, user.isVegOnly());
			pstmt.setInt(9, user.getUserId());
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void updateLastLogin(int userId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_LAST_LOGIN_QUERY)) {
			pstmt.setTimestamp(1, new Timestamp(System.currentTimeMillis()));
			pstmt.setInt(2, userId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void updateOnlineStatus(int userId, boolean isOnline) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_ONLINE_STATUS_QUERY)) {
			pstmt.setBoolean(1, isOnline);
			pstmt.setInt(2, userId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void updateLiveLocation(int userId, double lat, double lng) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_LIVE_LOCATION_QUERY)) {
			pstmt.setDouble(1, lat);
			pstmt.setDouble(2, lng);
			pstmt.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
			pstmt.setInt(4, userId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public int countOnlineDeliveryAgents() {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(COUNT_ONLINE_AGENTS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			if (rs.next()) {
				return rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0;
	}

	@Override
	public User getActiveDeliveryAgent() {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ACTIVE_AGENT_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			if (rs.next()) {
				return extractUserFromResultSet(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	@Override
	public void deleteUser(int userId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(DELETE_USER_QUERY)) {
			pstmt.setInt(1, userId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public List<User> getAllUsers() {
		List<User> userList = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ALL_USERS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			while (rs.next()) {
				userList.add(extractUserFromResultSet(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return userList;
	}

	private User extractUserFromResultSet(ResultSet rs) throws SQLException {
		User user = new User();
		user.setUserId(rs.getInt("user_id"));
		user.setFullName(rs.getString("full_name"));
		user.setEmail(rs.getString("email"));
		user.setPassword(rs.getString("password"));
		user.setPhone(rs.getString("phone"));
		user.setAddress(rs.getString("address"));
		user.setRole(rs.getString("role"));
		user.setCreatedDate(rs.getTimestamp("created_date"));
		user.setLastLoginDate(rs.getTimestamp("last_login_date"));
		try {
			user.setVegOnly(rs.getBoolean("veg_only"));
			user.setLoyaltyPoints(rs.getInt("loyalty_points"));
			user.setOnline(rs.getBoolean("is_online"));
			Object latObj = rs.getObject("current_lat");
			Object lngObj = rs.getObject("current_lng");
			user.setCurrentLat(latObj != null ? ((Number) latObj).doubleValue() : null);
			user.setCurrentLng(lngObj != null ? ((Number) lngObj).doubleValue() : null);
			user.setLocationUpdatedAt(rs.getTimestamp("location_updated_at"));
		} catch (SQLException ignored) {
		}
		return user;
	}
}
