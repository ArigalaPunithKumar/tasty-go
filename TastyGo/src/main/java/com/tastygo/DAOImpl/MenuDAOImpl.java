package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.MenuDAO;
import com.tastygo.model.Menu;
import com.tastygo.util.DBConnection;

public class MenuDAOImpl implements MenuDAO {

	private static final String INSERT_MENU_QUERY =
			"INSERT INTO MENU_ITEM (restaurant_id, item_name, description, price, category, is_veg, is_available, image_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String SELECT_MENU_BY_ID_QUERY =
			"SELECT * FROM MENU_ITEM WHERE menu_item_id = ?";
	private static final String SELECT_MENUS_BY_RESTAURANT_QUERY =
			"SELECT * FROM MENU_ITEM WHERE restaurant_id = ? ORDER BY category ASC, menu_item_id ASC";
	private static final String SEARCH_MENUS_QUERY =
			"SELECT * FROM MENU_ITEM WHERE LOWER(item_name) LIKE ? OR LOWER(category) LIKE ? OR LOWER(description) LIKE ? ORDER BY menu_item_id ASC";
	private static final String UPDATE_MENU_QUERY =
			"UPDATE MENU_ITEM SET restaurant_id = ?, item_name = ?, description = ?, price = ?, category = ?, is_veg = ?, is_available = ?, image_path = ? WHERE menu_item_id = ?";
	private static final String DELETE_MENU_QUERY =
			"DELETE FROM MENU_ITEM WHERE menu_item_id = ?";

	@Override
	public int addMenu(Menu menu) {
		int generatedId = 0;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_MENU_QUERY, Statement.RETURN_GENERATED_KEYS)) {
			pstmt.setInt(1, menu.getRestaurantId());
			pstmt.setString(2, menu.getItemName());
			pstmt.setString(3, menu.getDescription());
			pstmt.setDouble(4, menu.getPrice());
			pstmt.setString(5, menu.getCategory());
			pstmt.setBoolean(6, menu.isVeg());
			pstmt.setBoolean(7, menu.isAvailable());
			pstmt.setString(8, menu.getImagePath());

			int rows = pstmt.executeUpdate();
			if (rows > 0) {
				try (ResultSet keys = pstmt.getGeneratedKeys()) {
					if (keys.next()) {
						generatedId = keys.getInt(1);
						menu.setMenuItemId(generatedId);
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return generatedId;
	}

	@Override
	public Menu getMenu(int menuItemId) {
		Menu menu = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_MENU_BY_ID_QUERY)) {
			pstmt.setInt(1, menuItemId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					menu = extractMenuFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return menu;
	}

	@Override
	public List<Menu> getAllMenusByRestaurant(int restaurantId) {
		List<Menu> menuList = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_MENUS_BY_RESTAURANT_QUERY)) {
			pstmt.setInt(1, restaurantId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					menuList.add(extractMenuFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return menuList;
	}

	@Override
	public List<Menu> searchMenus(String keyword) {
		return filterMenus(keyword, false, 0.0);
	}

	@Override
	public List<Menu> filterMenus(String keyword, boolean vegOnly, double maxPrice) {
		List<Menu> menuList = new ArrayList<>();
		StringBuilder sql = new StringBuilder("SELECT * FROM MENU_ITEM WHERE is_available = TRUE");
		List<Object> params = new ArrayList<>();

		String clean = (keyword == null) ? "" : keyword.trim().toLowerCase();
		if (!clean.isEmpty()) {
			String pattern = "%" + clean + "%";
			sql.append(" AND (LOWER(item_name) LIKE ? OR LOWER(category) LIKE ? OR LOWER(description) LIKE ?)");
			params.add(pattern);
			params.add(pattern);
			params.add(pattern);
		}
		if (vegOnly) {
			sql.append(" AND is_veg = TRUE");
		}
		if (maxPrice > 0) {
			sql.append(" AND price <= ?");
			params.add(maxPrice);
		}
		sql.append(" ORDER BY price ASC, menu_item_id ASC");

		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				pstmt.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					menuList.add(extractMenuFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return menuList;
	}

	@Override
	public void updateMenu(Menu menu) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_MENU_QUERY)) {
			pstmt.setInt(1, menu.getRestaurantId());
			pstmt.setString(2, menu.getItemName());
			pstmt.setString(3, menu.getDescription());
			pstmt.setDouble(4, menu.getPrice());
			pstmt.setString(5, menu.getCategory());
			pstmt.setBoolean(6, menu.isVeg());
			pstmt.setBoolean(7, menu.isAvailable());
			pstmt.setString(8, menu.getImagePath());
			pstmt.setInt(9, menu.getMenuItemId());
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void deleteMenu(int menuItemId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(DELETE_MENU_QUERY)) {
			pstmt.setInt(1, menuItemId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	private Menu extractMenuFromResultSet(ResultSet rs) throws SQLException {
		Menu menu = new Menu();
		menu.setMenuItemId(rs.getInt("menu_item_id"));
		menu.setRestaurantId(rs.getInt("restaurant_id"));
		menu.setItemName(rs.getString("item_name"));
		menu.setDescription(rs.getString("description"));
		menu.setPrice(rs.getDouble("price"));
		menu.setCategory(rs.getString("category"));
		menu.setVeg(rs.getBoolean("is_veg"));
		menu.setAvailable(rs.getBoolean("is_available"));
		menu.setImagePath(rs.getString("image_path"));
		return menu;
	}
}
