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

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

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
		RequestDispatcher dispatcher = req.getRequestDispatcher("login.jsp");
		dispatcher.forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession existingSession = req.getSession(false);
		User alreadyLoggedIn = (existingSession != null) ? (User) existingSession.getAttribute("user") : null;
		if (alreadyLoggedIn != null) {
			String portal = RoleGuardUtil.getOperationalPortal(alreadyLoggedIn);
			resp.sendRedirect(portal != null ? portal : "home");
			return;
		}

		String email = req.getParameter("email");
		String password = req.getParameter("password");

		if (email == null || email.trim().isEmpty() || password == null || password.isEmpty()) {
			req.setAttribute("error", "Email and password are required.");
			req.getRequestDispatcher("login.jsp").forward(req, resp);
			return;
		}

		User user = userDAO.getUserByEmail(email.trim().toLowerCase());
		if (user == null || !PasswordUtil.checkPassword(password, user.getPassword())) {
			req.setAttribute("error", "Invalid email or password.");
			req.getRequestDispatcher("login.jsp").forward(req, resp);
			return;
		}

		userDAO.updateLastLogin(user.getUserId());

		HttpSession session = req.getSession(true);
		session.setAttribute("user", user);
		session.setAttribute("userId", user.getUserId());
		session.setAttribute("userEmail", user.getEmail());
		session.setAttribute("userRole", user.getRole());
		session.setAttribute("vegMode", user.isVegOnly());
		session.setMaxInactiveInterval(7200);

		String portal = RoleGuardUtil.getOperationalPortal(user);
		String target = (portal != null) ? portal : "home";
		if ("home".equals(target)) {
			String savedRedirect = (String) session.getAttribute("redirectAfterLogin");
			if (savedRedirect != null && !savedRedirect.trim().isEmpty()) {
				session.removeAttribute("redirectAfterLogin");
				target = savedRedirect.trim();
			}
		}

		resp.sendRedirect(target);
	}
}
