package com.tastygo.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * POJO mapped to PAYMENT table in TastyGoDB for ACID payment tracking.
 */
public class Payment implements Serializable {

	private static final long serialVersionUID = 1L;

	private int paymentId;
	private int orderId;
	private int customerId;
	private String paymentMode;
	private String paymentStatus;
	private String transactionRef;
	private double amount;
	private double tipAmount;
	private double discountAmount;
	private Timestamp paidAt;

	public Payment() {
	}

	public Payment(int orderId, int customerId, String paymentMode, String paymentStatus, String transactionRef,
			double amount, double tipAmount, double discountAmount) {
		this.orderId = orderId;
		this.customerId = customerId;
		this.paymentMode = paymentMode;
		this.paymentStatus = paymentStatus;
		this.transactionRef = transactionRef;
		this.amount = amount;
		this.tipAmount = tipAmount;
		this.discountAmount = discountAmount;
	}

	public Payment(int paymentId, int orderId, int customerId, String paymentMode, String paymentStatus,
			String transactionRef, double amount, double tipAmount, double discountAmount, Timestamp paidAt) {
		this.paymentId = paymentId;
		this.orderId = orderId;
		this.customerId = customerId;
		this.paymentMode = paymentMode;
		this.paymentStatus = paymentStatus;
		this.transactionRef = transactionRef;
		this.amount = amount;
		this.tipAmount = tipAmount;
		this.discountAmount = discountAmount;
		this.paidAt = paidAt;
	}

	public int getPaymentId() {
		return paymentId;
	}

	public void setPaymentId(int paymentId) {
		this.paymentId = paymentId;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
	}

	public int getCustomerId() {
		return customerId;
	}

	public void setCustomerId(int customerId) {
		this.customerId = customerId;
	}

	public String getPaymentMode() {
		return paymentMode;
	}

	public void setPaymentMode(String paymentMode) {
		this.paymentMode = paymentMode;
	}

	public String getPaymentStatus() {
		return paymentStatus;
	}

	public void setPaymentStatus(String paymentStatus) {
		this.paymentStatus = paymentStatus;
	}

	public String getTransactionRef() {
		return transactionRef;
	}

	public void setTransactionRef(String transactionRef) {
		this.transactionRef = transactionRef;
	}

	public double getAmount() {
		return amount;
	}

	public void setAmount(double amount) {
		this.amount = amount;
	}

	public double getTipAmount() {
		return tipAmount;
	}

	public void setTipAmount(double tipAmount) {
		this.tipAmount = tipAmount;
	}

	public double getDiscountAmount() {
		return discountAmount;
	}

	public void setDiscountAmount(double discountAmount) {
		this.discountAmount = discountAmount;
	}

	public Timestamp getPaidAt() {
		return paidAt;
	}

	public void setPaidAt(Timestamp paidAt) {
		this.paidAt = paidAt;
	}

	@Override
	public String toString() {
		return "Payment [paymentId=" + paymentId + ", orderId=" + orderId + ", paymentMode=" + paymentMode
				+ ", paymentStatus=" + paymentStatus + ", amount=" + amount + "]";
	}
}
