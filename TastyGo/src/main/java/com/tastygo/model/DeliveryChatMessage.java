package com.tastygo.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * POJO mapped to DELIVERY_CHAT_MESSAGE table in TastyGoDB.
 */
public class DeliveryChatMessage implements Serializable {

	private static final long serialVersionUID = 1L;

	private int messageId;
	private int orderId;
	private int senderUserId;
	private String senderName;
	private String senderRole;
	private String message;
	private Timestamp createdAt;

	public DeliveryChatMessage() {
	}

	public int getMessageId() {
		return messageId;
	}

	public void setMessageId(int messageId) {
		this.messageId = messageId;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
	}

	public int getSenderUserId() {
		return senderUserId;
	}

	public void setSenderUserId(int senderUserId) {
		this.senderUserId = senderUserId;
	}

	public String getSenderName() {
		return senderName;
	}

	public void setSenderName(String senderName) {
		this.senderName = senderName;
	}

	public String getSenderRole() {
		return senderRole;
	}

	public void setSenderRole(String senderRole) {
		this.senderRole = senderRole;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Timestamp getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Timestamp createdAt) {
		this.createdAt = createdAt;
	}
}
