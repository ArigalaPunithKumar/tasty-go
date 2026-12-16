package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.model.AdminAuditLog;
import com.tastygo.util.DBConnection;

public class AdminAuditLogDAOImpl {

	private static final String INSERT_LOG_QUERY =
			"INSERT INTO ADMIN_AUDIT_LOG (actor_user_id, action, entity_type, entity_id, details) VALUES (?, ?, ?, ?, ?)";
	private static final String SELECT_RECENT_LOGS_QUERY =
			"SELECT a.*, u.full_name AS actor_name FROM ADMIN_AUDIT_LOG a "
			+ "LEFT JOIN USER_ACCOUNT u ON a.actor_user_id = u.user_id "
			+ "ORDER BY a.created_at DESC, a.log_id DESC LIMIT 25";

	public void logAction(int actorUserId, String action, String entityType, int entityId, String jsonDetails) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_LOG_QUERY)) {
			pstmt.setInt(1, actorUserId);
			pstmt.setString(2, action);
			pstmt.setString(3, entityType);
			if (entityId > 0) {
				pstmt.setInt(4, entityId);
			} else {
				pstmt.setNull(4, Types.BIGINT);
			}
			pstmt.setString(5, jsonDetails);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	public List<AdminAuditLog> getRecentLogs() {
		List<AdminAuditLog> logs = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_RECENT_LOGS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			while (rs.next()) {
				AdminAuditLog log = new AdminAuditLog();
				log.setLogId(rs.getInt("log_id"));
				log.setActorUserId(rs.getInt("actor_user_id"));
				log.setActorName(rs.getString("actor_name"));
				log.setAction(rs.getString("action"));
				log.setEntityType(rs.getString("entity_type"));
				log.setEntityId(rs.getInt("entity_id"));
				log.setDetails(rs.getString("details"));
				log.setCreatedAt(rs.getTimestamp("created_at"));
				logs.add(log);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return logs;
	}
}
