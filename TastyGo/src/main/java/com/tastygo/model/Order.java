package com.tastygo.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * POJO mapped to FOOD_ORDER table in TastyGoDB.
 */
public class Order implements Serializable {

	private static final long serialVersionUID = 1L;

	private int orderId;
	private int customerId;
	private Integer deliveryAgentId;
	private String deliveryAgentName;
	private String customerName;
	private String customerPhone;
	private int restaurantId;
	private String restaurantName;
	private String restaurantAddress;
	private Timestamp orderDate;
	private double totalAmount;
	private String status;
	private String paymentMode;
	private String deliveryAddress;
	private Double customerLat;
	private Double customerLng;
	private Double restaurantLat;
	private Double restaurantLng;
	private String cookingRequests;

	public Order() {
	}

	public Order(int customerId, int restaurantId, double totalAmount, String status, String paymentMode,
			String deliveryAddress) {
		this.customerId = customerId;
		this.restaurantId = restaurantId;
		this.totalAmount = totalAmount;
		this.status = status;
		this.paymentMode = paymentMode;
		this.deliveryAddress = deliveryAddress;
	}

	public Order(int orderId, int customerId, int restaurantId, Timestamp orderDate, double totalAmount,
			String status, String paymentMode, String deliveryAddress) {
		this.orderId = orderId;
		this.customerId = customerId;
		this.restaurantId = restaurantId;
		this.orderDate = orderDate;
		this.totalAmount = totalAmount;
		this.status = status;
		this.paymentMode = paymentMode;
		this.deliveryAddress = deliveryAddress;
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

	public String getCustomerName() {
		return customerName;
	}

	public void setCustomerName(String customerName) {
		this.customerName = customerName;
	}

	public String getCustomerPhone() {
		return customerPhone;
	}

	public void setCustomerPhone(String customerPhone) {
		this.customerPhone = customerPhone;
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

	public String getRestaurantAddress() {
		return restaurantAddress;
	}

	public void setRestaurantAddress(String restaurantAddress) {
		this.restaurantAddress = restaurantAddress;
	}

	public Timestamp getOrderDate() {
		return orderDate;
	}

	public void setOrderDate(Timestamp orderDate) {
		this.orderDate = orderDate;
	}

	public double getTotalAmount() {
		return totalAmount;
	}

	public void setTotalAmount(double totalAmount) {
		this.totalAmount = totalAmount;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getPaymentMode() {
		return paymentMode;
	}

	public void setPaymentMode(String paymentMode) {
		this.paymentMode = paymentMode;
	}

	public String getDeliveryAddress() {
		return deliveryAddress;
	}

	public void setDeliveryAddress(String deliveryAddress) {
		this.deliveryAddress = deliveryAddress;
	}

	public Double getCustomerLat() {
		return customerLat;
	}

	public void setCustomerLat(Double customerLat) {
		this.customerLat = customerLat;
	}

	public Double getCustomerLng() {
		return customerLng;
	}

	public void setCustomerLng(Double customerLng) {
		this.customerLng = customerLng;
	}

	public Double getRestaurantLat() {
		return restaurantLat;
	}

	public void setRestaurantLat(Double restaurantLat) {
		this.restaurantLat = restaurantLat;
	}

	public Double getRestaurantLng() {
		return restaurantLng;
	}

	public void setRestaurantLng(Double restaurantLng) {
		this.restaurantLng = restaurantLng;
	}

	public String getCookingRequests() {
		return cookingRequests;
	}

	public void setCookingRequests(String cookingRequests) {
		this.cookingRequests = cookingRequests;
	}

	public Integer getDeliveryAgentId() {
		return deliveryAgentId;
	}

	public void setDeliveryAgentId(Integer deliveryAgentId) {
		this.deliveryAgentId = deliveryAgentId;
	}

	public String getDeliveryAgentName() {
		return deliveryAgentName;
	}

	public void setDeliveryAgentName(String deliveryAgentName) {
		this.deliveryAgentName = deliveryAgentName;
	}

	@Override
	public String toString() {
		return "Order [orderId=" + orderId + ", customerId=" + customerId + ", totalAmount=" + totalAmount
				+ ", status=" + status + "]";
	}
}
