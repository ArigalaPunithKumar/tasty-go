package com.tastygo.model;

import java.io.Serializable;

/**
 * POJO mapped to MENU_ITEM table in TastyGoDB.
 */
public class Menu implements Serializable {

	private static final long serialVersionUID = 1L;

	private int menuItemId;
	private int restaurantId;
	private String itemName;
	private String description;
	private double price;
	private String category;
	private boolean isVeg;
	private boolean isAvailable;
	private String imagePath;

	public Menu() {
	}

	public Menu(int restaurantId, String itemName, String description, double price, String category,
			boolean isVeg, boolean isAvailable, String imagePath) {
		this.restaurantId = restaurantId;
		this.itemName = itemName;
		this.description = description;
		this.price = price;
		this.category = category;
		this.isVeg = isVeg;
		this.isAvailable = isAvailable;
		this.imagePath = imagePath;
	}

	public Menu(int menuItemId, int restaurantId, String itemName, String description, double price, String category,
			boolean isVeg, boolean isAvailable, String imagePath) {
		this.menuItemId = menuItemId;
		this.restaurantId = restaurantId;
		this.itemName = itemName;
		this.description = description;
		this.price = price;
		this.category = category;
		this.isVeg = isVeg;
		this.isAvailable = isAvailable;
		this.imagePath = imagePath;
	}

	public int getMenuItemId() {
		return menuItemId;
	}

	public void setMenuItemId(int menuItemId) {
		this.menuItemId = menuItemId;
	}

	public int getRestaurantId() {
		return restaurantId;
	}

	public void setRestaurantId(int restaurantId) {
		this.restaurantId = restaurantId;
	}

	public String getItemName() {
		return itemName;
	}

	public void setItemName(String itemName) {
		this.itemName = itemName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public double getPrice() {
		return price;
	}

	public void setPrice(double price) {
		this.price = price;
	}

	public String getCategory() {
		return category;
	}

	public void setCategory(String category) {
		this.category = category;
	}

	public boolean isVeg() {
		return isVeg;
	}

	public void setVeg(boolean isVeg) {
		this.isVeg = isVeg;
	}

	public boolean isAvailable() {
		return isAvailable;
	}

	public void setAvailable(boolean isAvailable) {
		this.isAvailable = isAvailable;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}

	@Override
	public String toString() {
		return "Menu [menuItemId=" + menuItemId + ", itemName=" + itemName + ", price=" + price + "]";
	}
}
