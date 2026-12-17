package com.tastygo.controllers;

import java.io.IOException;
import java.sql.SQLException;

import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.PasswordResetDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.User;
import com.tastygo.util.DBConnection;
import com.tastygo.util.EmailUtil;
import com.tastygo.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet({"/forgot-password", "/reset-password"})
public class ForgotPasswordServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private UserDAO userDAO;
	private PasswordResetDAOImpl resetDAO;

	@Override
	public void init() throws ServletException {
		this.userDAO = new UserDAOImpl();
		this.resetDAO = new PasswordResetDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String path = req.getServletPath();
		if ("/reset-password".equals(path)) {
			String token = trimOrEmpty(req.getParameter("token"));
			int userId = resetDAO.findValidUserIdByToken(token);
			req.setAttribute("token", token);
			req.setAttribute("tokenValid", userId > 0);
			req.getRequestDispatcher("reset-password.jsp").forward(req, resp);
			return;
		}
		req.setAttribute("smtpConfigured", EmailUtil.isConfigured());
		req.getRequestDispatcher("forgot-password.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String path = req.getServletPath();
		if ("/reset-password".equals(path)) {
			handlePasswordUpdate(req, resp);
			return;
		}
		handleResetRequest(req, resp);
	}

	private void handleResetRequest(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String email = trimOrEmpty(req.getParameter("email")).toLowerCase();
		req.setAttribute("submittedEmail", email);
		req.setAttribute("smtpConfigured", EmailUtil.isConfigured());

		if (email.isEmpty()) {
			req.setAttribute("error", "Please enter your registered email address.");
			req.getRequestDispatcher("forgot-password.jsp").forward(req, resp);
			return;
		}

		User user = userDAO.getUserByEmail(email);
		if (user == null) {
			req.setAttribute("error", "No TastyGo account was found for that email address.");
			req.getRequestDispatcher("forgot-password.jsp").forward(req, resp);
			return;
		}

		if (!EmailUtil.isConfigured()) {
			req.setAttribute("error", "SMTP mail credentials (TASTYGO_SMTP_USER and TASTYGO_SMTP_PASSWORD) are not configured yet on this server, so the reset email could not be sent.");
			req.getRequestDispatcher("forgot-password.jsp").forward(req, resp);
			return;
		}

		try {
			String token = resetDAO.createResetToken(user.getUserId());
			String baseUrl = buildBaseUrl(req);
			String resetLink = baseUrl + "/reset-password?token=" + token;
			EmailUtil.sendPasswordResetEmail(user.getEmail(), user.getFullName(), resetLink);
			req.setAttribute("success", "A password reset link has been sent to " + user.getEmail() + ". Check your inbox (and spam folder).");
		} catch (SQLException e) {
			req.setAttribute("error", "Could not create reset token: " + e.getMessage());
		} catch (IOException e) {
			req.setAttribute("error", "Failed to send reset email: " + e.getMessage());
		}

		req.getRequestDispatcher("forgot-password.jsp").forward(req, resp);
	}

	private void handlePasswordUpdate(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String token = trimOrEmpty(req.getParameter("token"));
		String password = req.getParameter("password");
		String confirm = req.getParameter("confirmPassword");

		if (password == null || password.length() < 4) {
			req.setAttribute("token", token);
			req.setAttribute("tokenValid", resetDAO.findValidUserIdByToken(token) > 0);
			req.setAttribute("error", "Password must be at least 4 characters.");
			req.getRequestDispatcher("reset-password.jsp").forward(req, resp);
			return;
		}
		if (!password.equals(confirm)) {
			req.setAttribute("token", token);
			req.setAttribute("tokenValid", resetDAO.findValidUserIdByToken(token) > 0);
			req.setAttribute("error", "Passwords do not match.");
			req.getRequestDispatcher("reset-password.jsp").forward(req, resp);
			return;
		}

		String hashed = PasswordUtil.hashPassword(password);
		boolean ok = resetDAO.resetPasswordWithToken(token, hashed);
		if (ok) {
			resp.sendRedirect("login.jsp?reset=success");
			return;
		}

		req.setAttribute("token", token);
		req.setAttribute("tokenValid", false);
		req.setAttribute("error", "This reset link is invalid or has expired. Please request a new one.");
		req.getRequestDispatcher("reset-password.jsp").forward(req, resp);
	}

	private String buildBaseUrl(HttpServletRequest req) {
		String configured = DBConnection.getConfig("TASTYGO_APP_BASE_URL", "APP_BASE_URL");
		if (configured != null) {
			return configured.endsWith("/") ? configured.substring(0, configured.length() - 1) : configured;
		}
		String scheme = req.getHeader("X-Forwarded-Proto");
		if (scheme == null || scheme.trim().isEmpty()) {
			scheme = req.getScheme();
		}
		String host = req.getHeader("X-Forwarded-Host");
		if (host == null || host.trim().isEmpty()) {
			host = req.getServerName();
			int port = req.getServerPort();
			boolean standardPort = ("http".equalsIgnoreCase(scheme) && port == 80)
					|| ("https".equalsIgnoreCase(scheme) && port == 443);
			if (!standardPort) {
				host = host + ":" + port;
			}
		}
		String ctx = req.getContextPath();
		return scheme + "://" + host + (ctx != null ? ctx : "");
	}

	private String trimOrEmpty(String s) {
		return s == null ? "" : s.trim();
	}
}
