package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.PaymentDAO;
import com.tastygo.model.Payment;
import com.tastygo.util.DBConnection;

public class PaymentDAOImpl implements PaymentDAO {

	private static final String INSERT_PAYMENT_QUERY =
			"INSERT INTO PAYMENT (order_id, customer_id, payment_mode, payment_status, transaction_ref, amount, tip_amount, discount_amount, paid_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String SELECT_PAYMENT_BY_ORDER_QUERY =
			"SELECT * FROM PAYMENT WHERE order_id = ?";
	private static final String SELECT_PAYMENTS_BY_CUSTOMER_QUERY =
			"SELECT * FROM PAYMENT WHERE customer_id = ? ORDER BY paid_at DESC";

	@Override
	public int addPayment(Payment payment) {
		int paymentId = 0;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_PAYMENT_QUERY, Statement.RETURN_GENERATED_KEYS)) {
			pstmt.setInt(1, payment.getOrderId());
			pstmt.setInt(2, payment.getCustomerId());
			pstmt.setString(3, payment.getPaymentMode());
			pstmt.setString(4, payment.getPaymentStatus());
			pstmt.setString(5, payment.getTransactionRef());
			pstmt.setDouble(6, payment.getAmount());
			pstmt.setDouble(7, payment.getTipAmount());
			pstmt.setDouble(8, payment.getDiscountAmount());
			pstmt.setTimestamp(9,
					payment.getPaidAt() != null ? payment.getPaidAt() : new Timestamp(System.currentTimeMillis()));

			int rows = pstmt.executeUpdate();
			if (rows > 0) {
				try (ResultSet keys = pstmt.getGeneratedKeys()) {
					if (keys.next()) {
						paymentId = keys.getInt(1);
						payment.setPaymentId(paymentId);
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return paymentId;
	}

	@Override
	public Payment getPaymentByOrderId(int orderId) {
		Payment payment = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_PAYMENT_BY_ORDER_QUERY)) {
			pstmt.setInt(1, orderId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					payment = extractPaymentFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return payment;
	}

	@Override
	public List<Payment> getPaymentsByCustomer(int customerId) {
		List<Payment> payments = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_PAYMENTS_BY_CUSTOMER_QUERY)) {
			pstmt.setInt(1, customerId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					payments.add(extractPaymentFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return payments;
	}

	private Payment extractPaymentFromResultSet(ResultSet rs) throws SQLException {
		Payment p = new Payment();
		p.setPaymentId(rs.getInt("payment_id"));
		p.setOrderId(rs.getInt("order_id"));
		p.setCustomerId(rs.getInt("customer_id"));
		p.setPaymentMode(rs.getString("payment_mode"));
		p.setPaymentStatus(rs.getString("payment_status"));
		p.setTransactionRef(rs.getString("transaction_ref"));
		p.setAmount(rs.getDouble("amount"));
		p.setTipAmount(rs.getDouble("tip_amount"));
		p.setDiscountAmount(rs.getDouble("discount_amount"));
		p.setPaidAt(rs.getTimestamp("paid_at"));
		return p;
	}
}
