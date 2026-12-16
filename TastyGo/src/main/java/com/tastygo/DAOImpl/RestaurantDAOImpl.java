package com.tastygo.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tastygo.DAO.RestaurantDAO;
import com.tastygo.model.Restaurant;
import com.tastygo.util.DBConnection;

public class RestaurantDAOImpl implements RestaurantDAO {

	private static final String INSERT_RESTAURANT_QUERY =
			"INSERT INTO RESTAURANT (name, cuisine_type, delivery_time, address, admin_user_id, rating, is_active, image_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	private static final String SELECT_RESTAURANT_BY_ID_QUERY =
			"SELECT * FROM RESTAURANT WHERE restaurant_id = ?";
	private static final String SELECT_ALL_RESTAURANTS_QUERY =
			"SELECT * FROM RESTAURANT ORDER BY restaurant_id ASC";
	private static final String SEARCH_RESTAURANTS_QUERY =
			"SELECT * FROM RESTAURANT WHERE LOWER(name) LIKE ? OR LOWER(cuisine_type) LIKE ? OR LOWER(address) LIKE ? ORDER BY rating DESC";
	private static final String SELECT_VEG_RESTAURANTS_QUERY =
			"SELECT DISTINCT r.* FROM RESTAURANT r "
			+ "INNER JOIN MENU_ITEM m ON r.restaurant_id = m.restaurant_id "
			+ "WHERE m.is_veg = TRUE AND m.is_available = TRUE "
			+ "AND (? = '' OR LOWER(r.name) LIKE ? OR LOWER(r.cuisine_type) LIKE ? OR LOWER(m.item_name) LIKE ?) "
			+ "ORDER BY r.restaurant_id ASC";
	private static final String SELECT_RESTAURANTS_BY_ADMIN_QUERY =
			"SELECT * FROM RESTAURANT WHERE admin_user_id = ? ORDER BY restaurant_id ASC";
	private static final String UPDATE_RESTAURANT_QUERY =
			"UPDATE RESTAURANT SET name = ?, cuisine_type = ?, delivery_time = ?, address = ?, admin_user_id = ?, rating = ?, is_active = ?, image_path = ? WHERE restaurant_id = ?";
	private static final String DELETE_RESTAURANT_QUERY =
			"DELETE FROM RESTAURANT WHERE restaurant_id = ?";

	@Override
	public int addRestaurant(Restaurant restaurant) {
		int generatedId = 0;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(INSERT_RESTAURANT_QUERY, Statement.RETURN_GENERATED_KEYS)) {
			pstmt.setString(1, restaurant.getName());
			pstmt.setString(2, restaurant.getCuisineType());
			pstmt.setInt(3, restaurant.getDeliveryTime());
			pstmt.setString(4, restaurant.getAddress());
			pstmt.setInt(5, restaurant.getAdminUserId());
			pstmt.setDouble(6, restaurant.getRating());
			pstmt.setBoolean(7, restaurant.isActive());
			pstmt.setString(8, restaurant.getImagePath());

			int rows = pstmt.executeUpdate();
			if (rows > 0) {
				try (ResultSet keys = pstmt.getGeneratedKeys()) {
					if (keys.next()) {
						generatedId = keys.getInt(1);
						restaurant.setRestaurantId(generatedId);
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return generatedId;
	}

	@Override
	public Restaurant getRestaurant(int restaurantId) {
		Restaurant restaurant = null;
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_RESTAURANT_BY_ID_QUERY)) {
			pstmt.setInt(1, restaurantId);
			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					restaurant = extractRestaurantFromResultSet(rs);
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return restaurant;
	}

	@Override
	public List<Restaurant> getAllRestaurants() {
		List<Restaurant> restaurants = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_ALL_RESTAURANTS_QUERY);
			 ResultSet rs = pstmt.executeQuery()) {
			while (rs.next()) {
				restaurants.add(extractRestaurantFromResultSet(rs));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return restaurants;
	}

	@Override
	public List<Restaurant> searchRestaurants(String keyword) {
		List<Restaurant> restaurants = new ArrayList<>();
		String pattern = "%" + (keyword == null ? "" : keyword.trim().toLowerCase()) + "%";
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SEARCH_RESTAURANTS_QUERY)) {
			pstmt.setString(1, pattern);
			pstmt.setString(2, pattern);
			pstmt.setString(3, pattern);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					restaurants.add(extractRestaurantFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return restaurants;
	}

	@Override
	public List<Restaurant> getVegRestaurants(String keyword) {
		return filterRestaurants(keyword, true, 0.0, 0.0, 0, "recommended");
	}

	@Override
	public List<Restaurant> filterRestaurants(String keyword, boolean vegOnly, double minRating, double maxPrice,
			int maxDelivery, String sort) {
		List<Restaurant> restaurants = new ArrayList<>();
		StringBuilder sql = new StringBuilder("SELECT DISTINCT r.* FROM RESTAURANT r WHERE 1=1");
		List<Object> params = new ArrayList<>();

		String clean = (keyword == null) ? "" : keyword.trim().toLowerCase();
		if (!clean.isEmpty()) {
			String pattern = "%" + clean + "%";
			sql.append(" AND (LOWER(r.name) LIKE ? OR LOWER(r.cuisine_type) LIKE ? OR LOWER(r.address) LIKE ? "
					+ "OR EXISTS (SELECT 1 FROM MENU_ITEM km WHERE km.restaurant_id = r.restaurant_id AND LOWER(km.item_name) LIKE ?))");
			params.add(pattern);
			params.add(pattern);
			params.add(pattern);
			params.add(pattern);
		}
		if (vegOnly) {
			sql.append(" AND EXISTS (SELECT 1 FROM MENU_ITEM vm WHERE vm.restaurant_id = r.restaurant_id AND vm.is_veg = TRUE AND vm.is_available = TRUE)");
			sql.append(" AND NOT EXISTS (SELECT 1 FROM MENU_ITEM nv WHERE nv.restaurant_id = r.restaurant_id AND nv.is_veg = FALSE AND nv.is_available = TRUE)");
		}
		if (minRating > 0) {
			sql.append(" AND r.rating >= ?");
			params.add(minRating);
		}
		if (maxPrice > 0) {
			sql.append(" AND EXISTS (SELECT 1 FROM MENU_ITEM pm WHERE pm.restaurant_id = r.restaurant_id AND pm.is_available = TRUE AND pm.price <= ?");
			if (vegOnly) {
				sql.append(" AND pm.is_veg = TRUE");
			}
			sql.append(")");
			params.add(maxPrice);
		}
		if (maxDelivery > 0) {
			sql.append(" AND r.delivery_time <= ?");
			params.add(maxDelivery);
		}

		if ("rating".equalsIgnoreCase(sort)) {
			sql.append(" ORDER BY r.rating DESC, r.restaurant_id ASC");
		} else if ("delivery".equalsIgnoreCase(sort)) {
			sql.append(" ORDER BY r.delivery_time ASC, r.rating DESC");
		} else {
			sql.append(" ORDER BY r.restaurant_id ASC");
		}

		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(sql.toString())) {
			for (int i = 0; i < params.size(); i++) {
				pstmt.setObject(i + 1, params.get(i));
			}
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					restaurants.add(extractRestaurantFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return restaurants;
	}

	@Override
	public List<Restaurant> getRestaurantsByAdmin(int adminUserId) {
		List<Restaurant> restaurants = new ArrayList<>();
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(SELECT_RESTAURANTS_BY_ADMIN_QUERY)) {
			pstmt.setInt(1, adminUserId);
			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					restaurants.add(extractRestaurantFromResultSet(rs));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return restaurants;
	}

	@Override
	public void updateRestaurant(Restaurant restaurant) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(UPDATE_RESTAURANT_QUERY)) {
			pstmt.setString(1, restaurant.getName());
			pstmt.setString(2, restaurant.getCuisineType());
			pstmt.setInt(3, restaurant.getDeliveryTime());
			pstmt.setString(4, restaurant.getAddress());
			pstmt.setInt(5, restaurant.getAdminUserId());
			pstmt.setDouble(6, restaurant.getRating());
			pstmt.setBoolean(7, restaurant.isActive());
			pstmt.setString(8, restaurant.getImagePath());
			pstmt.setInt(9, restaurant.getRestaurantId());
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	@Override
	public void deleteRestaurant(int restaurantId) {
		try (Connection con = DBConnection.getConnection();
			 PreparedStatement pstmt = con.prepareStatement(DELETE_RESTAURANT_QUERY)) {
			pstmt.setInt(1, restaurantId);
			pstmt.executeUpdate();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	private Restaurant extractRestaurantFromResultSet(ResultSet rs) throws SQLException {
		Restaurant restaurant = new Restaurant();
		restaurant.setRestaurantId(rs.getInt("restaurant_id"));
		restaurant.setName(rs.getString("name"));
		restaurant.setCuisineType(rs.getString("cuisine_type"));
		restaurant.setDeliveryTime(rs.getInt("delivery_time"));
		restaurant.setAddress(rs.getString("address"));
		restaurant.setAdminUserId(rs.getInt("admin_user_id"));
		restaurant.setRating(rs.getDouble("rating"));
		restaurant.setActive(rs.getBoolean("is_active"));
		restaurant.setImagePath(rs.getString("image_path"));
		return restaurant;
	}
}
