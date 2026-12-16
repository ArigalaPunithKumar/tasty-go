package com.tastygo.controllers;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		if (session != null) {
			session.removeAttribute("user");
			session.removeAttribute("userId");
			session.removeAttribute("userEmail");
			session.removeAttribute("userRole");
			session.removeAttribute("vegMode");
			session.removeAttribute("cart");
			session.removeAttribute("restaurantId");
			session.removeAttribute("cookingRequests");
			session.removeAttribute("checkoutToken");
			session.removeAttribute("redirectAfterLogin");
			session.removeAttribute("lastOrder");
			session.removeAttribute("lastPayment");
			session.invalidate();
		}
		resp.sendRedirect("login.jsp");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		doGet(req, resp);
	}
}
