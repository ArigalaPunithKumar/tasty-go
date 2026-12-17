package com.tastygo.DAOImpl;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Base64;

import com.tastygo.util.DBConnection;

public class PasswordResetDAOImpl {

	private static final SecureRandom RANDOM = new SecureRandom();
	private static final long TOKEN_TTL_MS = 30L * 60L * 1000L;

	public String createResetToken(int userId) throws SQLException {
		byte[] bytes = new byte[32];
		RANDOM.nextBytes(bytes);
		String rawToken = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
		String tokenHash = sha256Hex(rawToken);
		Timestamp now = new Timestamp(System.currentTimeMillis());
		Timestamp expires = new Timestamp(System.currentTimeMillis() + TOKEN_TTL_MS);

		try (Connection con = DBConnection.getConnection()) {
			con.setAutoCommit(false);
			try {
				try (PreparedStatement del = con.prepareStatement(
						"UPDATE PASSWORD_RESET_TOKEN SET used_at = ? WHERE user_id = ? AND used_at IS NULL")) {
					del.setTimestamp(1, now);
					del.setInt(2, userId);
					del.executeUpdate();
				}
				try (PreparedStatement ins = con.prepareStatement(
						"INSERT INTO PASSWORD_RESET_TOKEN (user_id, token_hash, expires_at, created_at) VALUES (?, ?, ?, ?)")) {
					ins.setInt(1, userId);
					ins.setString(2, tokenHash);
					ins.setTimestamp(3, expires);
					ins.setTimestamp(4, now);
					ins.executeUpdate();
				}
				con.commit();
			} catch (SQLException ex) {
				con.rollback();
				throw ex;
			} finally {
				con.setAutoCommit(true);
			}
		}
		return rawToken;
	}

	public int findValidUserIdByToken(String rawToken) {
		if (rawToken == null || rawToken.trim().isEmpty()) {
			return 0;
		}
		String tokenHash = sha256Hex(rawToken.trim());
		String sql = "SELECT user_id FROM PASSWORD_RESET_TOKEN WHERE token_hash = ? AND used_at IS NULL AND expires_at > ? LIMIT 1";
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, tokenHash);
			ps.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getInt("user_id");
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0;
	}

	public boolean resetPasswordWithToken(String rawToken, String newHashedPassword) {
		if (rawToken == null || rawToken.trim().isEmpty() || newHashedPassword == null) {
			return false;
		}
		String tokenHash = sha256Hex(rawToken.trim());
		Timestamp now = new Timestamp(System.currentTimeMillis());
		try (Connection con = DBConnection.getConnection()) {
			con.setAutoCommit(false);
			try {
				int userId = 0;
				try (PreparedStatement sel = con.prepareStatement(
						"SELECT user_id FROM PASSWORD_RESET_TOKEN WHERE token_hash = ? AND used_at IS NULL AND expires_at > ? FOR UPDATE")) {
					sel.setString(1, tokenHash);
					sel.setTimestamp(2, now);
					try (ResultSet rs = sel.executeQuery()) {
						if (rs.next()) {
							userId = rs.getInt("user_id");
						}
					}
				}
				if (userId <= 0) {
					con.rollback();
					return false;
				}
				try (PreparedStatement updUser = con.prepareStatement("UPDATE USER_ACCOUNT SET password = ? WHERE user_id = ?")) {
					updUser.setString(1, newHashedPassword);
					updUser.setInt(2, userId);
					updUser.executeUpdate();
				}
				try (PreparedStatement updTok = con.prepareStatement("UPDATE PASSWORD_RESET_TOKEN SET used_at = ? WHERE token_hash = ?")) {
					updTok.setTimestamp(1, now);
					updTok.setString(2, tokenHash);
					updTok.executeUpdate();
				}
				con.commit();
				return true;
			} catch (SQLException ex) {
				con.rollback();
				ex.printStackTrace();
				return false;
			} finally {
				con.setAutoCommit(true);
			}
		} catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
	}

	private static String sha256Hex(String val) {
		try {
			MessageDigest md = MessageDigest.getInstance("SHA-256");
			byte[] digest = md.digest(val.getBytes(StandardCharsets.UTF_8));
			StringBuilder sb = new StringBuilder();
			for (byte b : digest) {
				sb.append(String.format("%02x", b));
			}
			return sb.toString();
		} catch (NoSuchAlgorithmException e) {
			throw new IllegalStateException("SHA-256 unavailable", e);
		}
	}
}
