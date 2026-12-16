package com.tastygo.model;

import java.io.Serializable;

/**
 * POJO mapped to ORDER_ITEM table in TastyGoDB.
 */
public class OrderItem implements Serializable {

	private static final long serialVersionUID = 1L;

	private int orderItemId;
	private int orderId;
	private int menuItemId;
	private String itemName;
	private String itemImagePath;
	private int quantity;
	private double itemPrice;
	private double itemTotal;
	private String cookingRequest;

	public OrderItem() {
	}

	public OrderItem(int orderId, int menuItemId, int quantity, double itemPrice, double itemTotal) {
		this.orderId = orderId;
		this.menuItemId = menuItemId;
		this.quantity = quantity;
		this.itemPrice = itemPrice;
		this.itemTotal = itemTotal;
	}

	public OrderItem(int orderItemId, int orderId, int menuItemId, String itemName, int quantity, double itemPrice,
			double itemTotal) {
		this.orderItemId = orderItemId;
		this.orderId = orderId;
		this.menuItemId = menuItemId;
		this.itemName = itemName;
		this.quantity = quantity;
		this.itemPrice = itemPrice;
		this.itemTotal = itemTotal;
	}

	public int getOrderItemId() {
		return orderItemId;
	}

	public void setOrderItemId(int orderItemId) {
		this.orderItemId = orderItemId;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
	}

	public int getMenuItemId() {
		return menuItemId;
	}

	public void setMenuItemId(int menuItemId) {
		this.menuItemId = menuItemId;
	}

	public String getItemName() {
		return itemName;
	}

	public void setItemName(String itemName) {
		this.itemName = itemName;
	}

	public String getItemImagePath() {
		return itemImagePath;
	}

	public void setItemImagePath(String itemImagePath) {
		this.itemImagePath = itemImagePath;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}

	public double getItemPrice() {
		return itemPrice;
	}

	public void setItemPrice(double itemPrice) {
		this.itemPrice = itemPrice;
	}

	public double getItemTotal() {
		return itemTotal;
	}

	public void setItemTotal(double itemTotal) {
		this.itemTotal = itemTotal;
	}

	public String getCookingRequest() {
		return cookingRequest;
	}

	public void setCookingRequest(String cookingRequest) {
		this.cookingRequest = cookingRequest;
	}

	@Override
	public String toString() {
		return "OrderItem [orderItemId=" + orderItemId + ", orderId=" + orderId + ", menuItemId=" + menuItemId
				+ ", quantity=" + quantity + ", itemTotal=" + itemTotal + "]";
	}
}
