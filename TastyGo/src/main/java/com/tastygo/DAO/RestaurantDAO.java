package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.Restaurant;

public interface RestaurantDAO {

	int addRestaurant(Restaurant restaurant);

	Restaurant getRestaurant(int restaurantId);

	List<Restaurant> getAllRestaurants();

	List<Restaurant> searchRestaurants(String keyword);

	List<Restaurant> getVegRestaurants(String keyword);

	List<Restaurant> filterRestaurants(String keyword, boolean vegOnly, double minRating, double maxPrice,
			int maxDelivery, String sort);

	List<Restaurant> getRestaurantsByAdmin(int adminUserId);

	void updateRestaurant(Restaurant restaurant);

	void deleteRestaurant(int restaurantId);
}
