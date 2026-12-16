package com.tastygo.controllers;

import java.io.IOException;
import java.util.List;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.Order;
import com.tastygo.model.User;
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private UserDAO userDAO;
	private OrderDAO orderDAO;

	@Override
	public void init() throws ServletException {
		this.userDAO = new UserDAOImpl();
		this.orderDAO = new OrderDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(false);
		User sessionUser = (session != null) ? (User) session.getAttribute("user") : null;
		if (sessionUser == null) {
			req.getSession(true).setAttribute("redirectAfterLogin", "profile");
			resp.sendRedirect("login.jsp");
			return;
		}

		List<Order> recentOrders = orderDAO.getAllOrdersByUser(sessionUser.getUserId());
		req.setAttribute("recentOrders", recentOrders);
		req.getRequestDispatcher("profile.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(false);
		User sessionUser = (session != null) ? (User) session.getAttribute("user") : null;
		if (sessionUser == null) {
			req.getSession(true).setAttribute("redirectAfterLogin", "profile");
			resp.sendRedirect("login.jsp");
			return;
		}

		// Read-Modify-Write update pattern
		User existingUser = userDAO.getUser(sessionUser.getUserId());
		if (existingUser != null) {
			String fullName = req.getParameter("fullName");
			String phone = req.getParameter("phone");
			String address = req.getParameter("address");
			boolean vegOnly = "true".equalsIgnoreCase(req.getParameter("vegOnly"))
					|| "on".equalsIgnoreCase(req.getParameter("vegOnly"));

			if (fullName != null && !fullName.trim().isEmpty()) {
				existingUser.setFullName(fullName.trim());
			}
			if (phone != null) {
				existingUser.setPhone(phone.trim());
			}
			if (address != null) {
				existingUser.setAddress(address.trim());
			}
			existingUser.setVegOnly(vegOnly);
			userDAO.updateUser(existingUser);
			session.setAttribute("user", existingUser);
			session.setAttribute("vegMode", vegOnly);
			req.setAttribute("success", "Profile & dietary settings updated in TastyGoDB.");
		}

		List<Order> recentOrders = orderDAO.getAllOrdersByUser(sessionUser.getUserId());
		req.setAttribute("recentOrders", recentOrders);
		req.getRequestDispatcher("profile.jsp").forward(req, resp);
	}
}
