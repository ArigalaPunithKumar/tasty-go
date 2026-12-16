package com.tastygo.model;

import java.sql.Timestamp;

/**
 * POJO mapped to SUPPORT_TICKET table in TastyGoDB.
 */
public class SupportTicket {

	private int ticketId;
	private int customerId;
	private String raisedByName;
	private String raisedByRole;
	private int restaurantId;
	private String restaurantName;
	private int orderId;
	private int assignedToUserId;
	private String subject;
	private String proofImagePath;
	private String priority;
	private String status;
	private Timestamp createdAt;
	private Timestamp closedAt;

	public SupportTicket() {
	}

	public int getTicketId() {
		return ticketId;
	}

	public void setTicketId(int ticketId) {
		this.ticketId = ticketId;
	}

	public int getCustomerId() {
		return customerId;
	}

	public void setCustomerId(int customerId) {
		this.customerId = customerId;
	}

	public String getRaisedByName() {
		return raisedByName;
	}

	public void setRaisedByName(String raisedByName) {
		this.raisedByName = raisedByName;
	}

	public String getRaisedByRole() {
		return raisedByRole;
	}

	public void setRaisedByRole(String raisedByRole) {
		this.raisedByRole = raisedByRole;
	}

	public int getRestaurantId() {
		return restaurantId;
	}

	public void setRestaurantId(int restaurantId) {
		this.restaurantId = restaurantId;
	}

	public String getRestaurantName() {
		return restaurantName;
	}

	public void setRestaurantName(String restaurantName) {
		this.restaurantName = restaurantName;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
	}

	public int getAssignedToUserId() {
		return assignedToUserId;
	}

	public void setAssignedToUserId(int assignedToUserId) {
		this.assignedToUserId = assignedToUserId;
	}

	public String getSubject() {
		return subject;
	}

	public void setSubject(String subject) {
		this.subject = subject;
	}

	public String getProofImagePath() {
		return proofImagePath;
	}

	public void setProofImagePath(String proofImagePath) {
		this.proofImagePath = proofImagePath;
	}

	public String getPriority() {
		return priority;
	}

	public void setPriority(String priority) {
		this.priority = priority;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Timestamp getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Timestamp createdAt) {
		this.createdAt = createdAt;
	}

	public Timestamp getClosedAt() {
		return closedAt;
	}

	public void setClosedAt(Timestamp closedAt) {
		this.closedAt = closedAt;
	}
}
