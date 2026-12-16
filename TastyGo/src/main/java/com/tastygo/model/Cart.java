package com.tastygo.model;

import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;

/**
 * Session-scoped shopping Cart backed by HashMap&lt;Integer, CartItem&gt; for O(1) lookup,
 * following the traditional MVC food delivery cart design.
 */
public class Cart implements Serializable {

	private static final long serialVersionUID = 1L;

	private final Map<Integer, CartItem> items;
	private String cookingRequests = "";

	public Cart() {
		this.items = new HashMap<>();
	}

	public String getCookingRequests() {
		return cookingRequests;
	}

	public void setCookingRequests(String cookingRequests) {
		this.cookingRequests = cookingRequests == null ? "" : cookingRequests.trim();
	}

	public void addItem(CartItem item) {
		if (item == null || item.getQuantity() <= 0) {
			return;
		}
		int itemId = item.getItemId();
		if (items.containsKey(itemId)) {
			CartItem existingItem = items.get(itemId);
			existingItem.setQuantity(existingItem.getQuantity() + item.getQuantity());
		} else {
			items.put(itemId, item);
		}
	}

	/**
	 * Sets the exact quantity for an item; removes it if quantity &lt;= 0.
	 */
	public void updateItem(int itemId, int quantity) {
		if (items.containsKey(itemId)) {
			if (quantity <= 0) {
				items.remove(itemId);
			} else {
				CartItem existingItem = items.get(itemId);
				existingItem.setQuantity(quantity);
			}
		}
	}

	public void removeItem(int itemId) {
		items.remove(itemId);
	}

	public Map<Integer, CartItem> getItems() {
		return items;
	}

	public void clear() {
		items.clear();
		cookingRequests = "";
	}

	public boolean isEmpty() {
		return items.isEmpty();
	}

	public int getTotalItems() {
		int total = 0;
		for (CartItem item : items.values()) {
			total += item.getQuantity();
		}
		return total;
	}

	public double getTotalPrice() {
		double total = 0.0;
		for (CartItem item : items.values()) {
			total += item.getTotalPrice();
		}
		return total;
	}
}
