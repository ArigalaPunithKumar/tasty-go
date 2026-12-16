package com.tastygo.model;

import java.io.Serializable;

/**
 * Represents a single line item inside the session shopping Cart.
 */
public class CartItem implements Serializable {

	private static final long serialVersionUID = 1L;

	private int itemId;
	private int restaurantId;
	private String name;
	private double price;
	private int quantity;
	private String imagePath;
	private String cookingRequest = "";

	public CartItem() {
	}

	public CartItem(int itemId, int restaurantId, String name, double price, int quantity, String imagePath) {
		this.itemId = itemId;
		this.restaurantId = restaurantId;
		this.name = name;
		this.price = price;
		this.quantity = quantity;
		this.imagePath = imagePath;
	}

	public int getItemId() {
		return itemId;
	}

	public void setItemId(int itemId) {
		this.itemId = itemId;
	}

	public int getRestaurantId() {
		return restaurantId;
	}

	public void setRestaurantId(int restaurantId) {
		this.restaurantId = restaurantId;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public double getPrice() {
		return price;
	}

	public void setPrice(double price) {
		this.price = price;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}

	public String getCookingRequest() {
		return cookingRequest;
	}

	public void setCookingRequest(String cookingRequest) {
		this.cookingRequest = cookingRequest == null ? "" : cookingRequest.trim();
	}

	public double getTotalPrice() {
		return this.price * this.quantity;
	}

	@Override
	public String toString() {
		return "CartItem [itemId=" + itemId + ", name=" + name + ", price=" + price + ", quantity=" + quantity + "]";
	}
}
