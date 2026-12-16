package com.tastygo.controllers;

import java.io.IOException;

import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.User;
import com.tastygo.util.PasswordUtil;
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User loggedIn = (session != null) ? (User) session.getAttribute("user") : null;
		if (loggedIn != null) {
			String portal = RoleGuardUtil.getOperationalPortal(loggedIn);
			resp.sendRedirect(portal != null ? portal : "home");
			return;
		}
		RequestDispatcher dispatcher = req.getRequestDispatcher("signup.jsp");
		dispatcher.forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String fullName = trimOrEmpty(req.getParameter("fullName"));
		String email = trimOrEmpty(req.getParameter("email")).toLowerCase();
		String password = req.getParameter("password");
		String phone = trimOrEmpty(req.getParameter("phone"));
		String address = trimOrEmpty(req.getParameter("address"));
		String role = trimOrEmpty(req.getParameter("role"));

		if (role.isEmpty() || "Admin".equalsIgnoreCase(role)) {
			role = "Customer";
		}

		if (fullName.isEmpty() || email.isEmpty() || password == null || password.length() < 4) {
			req.setAttribute("error", "Please enter valid name, email, and a password of at least 4 characters.");
			req.getRequestDispatcher("signup.jsp").forward(req, resp);
			return;
		}

		if (userDAO.getUserByEmail(email) != null) {
			req.setAttribute("error", "An account with this email already exists.");
			req.getRequestDispatcher("signup.jsp").forward(req, resp);
			return;
		}

		String hashedPassword = PasswordUtil.hashPassword(password);
		User newUser = new User(fullName, email, hashedPassword, phone, address, role);
		int userId = userDAO.addUser(newUser);

		if (userId > 0) {
			User savedUser = userDAO.getUser(userId);
			HttpSession session = req.getSession(true);
			session.setAttribute("user", savedUser);
			session.setAttribute("userId", savedUser.getUserId());
			session.setAttribute("userEmail", savedUser.getEmail());
			session.setAttribute("userRole", savedUser.getRole());
			session.setAttribute("vegMode", savedUser.isVegOnly());
			session.setMaxInactiveInterval(7200);

			String target = "home";
			String savedRedirect = (String) session.getAttribute("redirectAfterLogin");
			if (savedRedirect != null && !savedRedirect.trim().isEmpty()) {
				session.removeAttribute("redirectAfterLogin");
				target = savedRedirect.trim();
			}
			resp.sendRedirect(target);
		} else {
			String dbErr = UserDAOImpl.getLastError();
			String detail = (dbErr != null && !dbErr.trim().isEmpty())
					? "Registration failed: " + dbErr
					: "Registration failed. Please check database connectivity and try again.";
			req.setAttribute("error", detail);
			req.getRequestDispatcher("signup.jsp").forward(req, resp);
		}
	}

	private String trimOrEmpty(String value) {
		return value == null ? "" : value.trim();
	}
}
