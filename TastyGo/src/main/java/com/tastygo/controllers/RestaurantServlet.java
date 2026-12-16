package com.tastygo.controllers;

import java.io.IOException;
import java.util.List;

import com.tastygo.DAO.MenuDAO;
import com.tastygo.DAO.RestaurantDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.MenuDAOImpl;
import com.tastygo.DAOImpl.RestaurantDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.Menu;
import com.tastygo.model.Restaurant;
import com.tastygo.model.User;
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet({ "/home", "/restaurants" })
public class RestaurantServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private RestaurantDAO restaurantDAO;
	private MenuDAO menuDAO;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.restaurantDAO = new RestaurantDAOImpl();
		this.menuDAO = new MenuDAOImpl();
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}

		HttpSession session = req.getSession();
		String vegParam = req.getParameter("vegOnly");
		boolean vegMode;
		if (vegParam != null) {
			vegMode = "true".equalsIgnoreCase(vegParam) || "on".equalsIgnoreCase(vegParam);
			session.setAttribute("vegMode", vegMode);
			User user = (User) session.getAttribute("user");
			if (user != null) {
				User fresh = userDAO.getUser(user.getUserId());
				if (fresh != null) {
					fresh.setVegOnly(vegMode);
					userDAO.updateUser(fresh);
					session.setAttribute("user", fresh);
				}
			}
		} else {
			Object stored = session.getAttribute("vegMode");
			if (stored instanceof Boolean) {
				vegMode = (Boolean) stored;
			} else {
				User user = (User) session.getAttribute("user");
				vegMode = (user != null && user.isVegOnly());
				session.setAttribute("vegMode", vegMode);
			}
		}

		String searchQuery = req.getParameter("q");
		double minRating = parseDoubleOrZero(req.getParameter("minRating"));
		double maxPrice = parseDoubleOrZero(req.getParameter("maxPrice"));
		int maxDelivery = parseIntOrZero(req.getParameter("maxDelivery"));
		String sort = req.getParameter("sort");
		if (sort == null || sort.trim().isEmpty()) {
			sort = "recommended";
		}

		List<Restaurant> restaurants = restaurantDAO.filterRestaurants(
				searchQuery, vegMode, minRating, maxPrice, maxDelivery, sort);
		List<Menu> filteredDishes = menuDAO.filterMenus(searchQuery, vegMode, maxPrice);

		if (searchQuery != null && !searchQuery.trim().isEmpty()) {
			req.setAttribute("searchQuery", searchQuery.trim());
		}
		req.setAttribute("vegMode", vegMode);
		req.setAttribute("minRating", minRating);
		req.setAttribute("maxPrice", maxPrice);
		req.setAttribute("maxDelivery", maxDelivery);
		req.setAttribute("sort", sort);
		req.setAttribute("restaurants", restaurants);
		req.setAttribute("filteredDishes", filteredDishes);
		RequestDispatcher dispatcher = req.getRequestDispatcher("restaurants.jsp");
		dispatcher.forward(req, resp);
	}

	private double parseDoubleOrZero(String val) {
		try {
			return (val == null || val.trim().isEmpty()) ? 0.0 : Double.parseDouble(val.trim());
		} catch (Exception e) {
			return 0.0;
		}
	}

	private int parseIntOrZero(String val) {
		try {
			return (val == null || val.trim().isEmpty()) ? 0 : Integer.parseInt(val.trim());
		} catch (Exception e) {
			return 0;
		}
	}
}
