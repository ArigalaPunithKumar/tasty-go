package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.Menu;

public interface MenuDAO {

	int addMenu(Menu menu);

	Menu getMenu(int menuItemId);

	List<Menu> getAllMenusByRestaurant(int restaurantId);

	List<Menu> searchMenus(String keyword);

	List<Menu> filterMenus(String keyword, boolean vegOnly, double maxPrice);

	void updateMenu(Menu menu);

	void deleteMenu(int menuItemId);
}
