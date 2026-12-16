package com.tastygo.controllers;

import java.io.IOException;
import java.util.ArrayList;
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

@WebServlet("/menu")
public class MenuServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private MenuDAO menuDAO;
	private RestaurantDAO restaurantDAO;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.menuDAO = new MenuDAOImpl();
		this.restaurantDAO = new RestaurantDAOImpl();
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}

		String idParam = req.getParameter("restaurantId");
		int restaurantId;
		try {
			restaurantId = Integer.parseInt(idParam);
		} catch (NumberFormatException e) {
			resp.sendRedirect("home");
			return;
		}

		Restaurant restaurant = restaurantDAO.getRestaurant(restaurantId);
		if (restaurant == null) {
			resp.sendRedirect("home");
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
			vegMode = Boolean.TRUE.equals(session.getAttribute("vegMode"));
		}

		List<Menu> allMenus = menuDAO.getAllMenusByRestaurant(restaurantId);
		List<Menu> menuList;
		if (vegMode) {
			menuList = new ArrayList<>();
			for (Menu m : allMenus) {
				if (m.isVeg()) {
					menuList.add(m);
				}
			}
		} else {
			menuList = allMenus;
		}

		req.setAttribute("vegMode", vegMode);
		req.setAttribute("restaurant", restaurant);
		req.setAttribute("menuList", menuList);

		RequestDispatcher dispatcher = req.getRequestDispatcher("menu.jsp");
		dispatcher.forward(req, resp);
	}
}
