package com.tastygo.controllers;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.OrderItemDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.OrderItemDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/delivery-dashboard")
public class DeliveryDashboardServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private OrderDAO orderDAO;
	private OrderItemDAO orderItemDAO;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.orderDAO = new OrderDAOImpl();
		this.orderItemDAO = new OrderItemDAOImpl();
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getAuthorizedAgent(req);
		if (user == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		HttpSession session = req.getSession();
		String action = req.getParameter("action");
		if ("pollVisibleOrderIds".equalsIgnoreCase(action)) {
			List<Integer> claimedByOther = orderDAO.getOrderIdsClaimedByOtherAgent(user.getUserId());
			resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
			resp.setHeader("Pragma", "no-cache");
			resp.setContentType("application/json");
			resp.setCharacterEncoding("UTF-8");
			PrintWriter out = resp.getWriter();
			out.print("{\"claimedByOtherIds\":[");
			for (int i = 0; i < claimedByOther.size(); i++) {
				if (i > 0) out.print(",");
				out.print(claimedByOther.get(i));
			}
			out.print("]}");
			out.flush();
			return;
		}

		User freshRider = userDAO.getUser(user.getUserId());
		if (freshRider != null) {
			session.setAttribute("user", freshRider);
			user = freshRider;
		}
		boolean riderOnline = user.isOnline();
		session.setAttribute("riderOnline", riderOnline);

		List<Order> allOrders = orderDAO.getOrdersVisibleToDeliveryAgent(user.getUserId());
		Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
		for (Order o : allOrders) {
			orderItemsMap.put(o.getOrderId(), orderItemDAO.getOrderItems(o.getOrderId()));
		}

		String section = req.getParameter("section");
		if (section == null || section.trim().isEmpty()) {
			section = "active";
		}

		Object notice = session.getAttribute("deliveryNotice");
		Object err = session.getAttribute("deliveryError");
		if (notice != null) {
			req.setAttribute("deliveryNotice", notice);
			session.removeAttribute("deliveryNotice");
		}
		if (err != null) {
			req.setAttribute("deliveryError", err);
			session.removeAttribute("deliveryError");
		}

		req.setAttribute("activeSection", section);
		req.setAttribute("riderOnline", riderOnline);
		req.setAttribute("orders", allOrders);
		req.setAttribute("orderItemsMap", orderItemsMap);
		req.getRequestDispatcher("delivery-dashboard.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getAuthorizedAgent(req);
		if (user == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		HttpSession session = req.getSession();
		String action = req.getParameter("action");
		String section = req.getParameter("section");
		if (section == null || section.trim().isEmpty()) {
			section = "active";
		}

		if ("updateLocation".equalsIgnoreCase(action)) {
			try {
				double lat = Double.parseDouble(req.getParameter("lat"));
				double lng = Double.parseDouble(req.getParameter("lng"));
				userDAO.updateLiveLocation(user.getUserId(), lat, lng);
				User refreshed = userDAO.getUser(user.getUserId());
				if (refreshed != null) {
					session.setAttribute("user", refreshed);
				}
				if ("fetch".equalsIgnoreCase(req.getHeader("X-Requested-With")) || "1".equals(req.getParameter("ajax"))) {
					resp.setContentType("application/json");
					resp.setCharacterEncoding("UTF-8");
					PrintWriter out = resp.getWriter();
					out.print("{\"success\":true,\"lat\":" + lat + ",\"lng\":" + lng + "}");
					out.flush();
					return;
				}
			} catch (Exception ignored) {
			}
		} else if ("toggleDuty".equalsIgnoreCase(action)) {
			User fresh = userDAO.getUser(user.getUserId());
			boolean current = (fresh != null) ? fresh.isOnline() : Boolean.TRUE.equals(session.getAttribute("riderOnline"));
			boolean nextStatus = !current;
			userDAO.updateOnlineStatus(user.getUserId(), nextStatus);
			if (fresh != null) {
				fresh.setOnline(nextStatus);
				session.setAttribute("user", fresh);
			}
			session.setAttribute("riderOnline", nextStatus);
		} else if ("updateProfile".equalsIgnoreCase(action)) {
			User existing = userDAO.getUser(user.getUserId());
			if (existing != null) {
				String fullName = req.getParameter("fullName");
				String phone = req.getParameter("phone");
				String address = req.getParameter("address");
				if (fullName != null && !fullName.trim().isEmpty()) {
					existing.setFullName(fullName.trim());
				}
				if (phone != null) {
					existing.setPhone(phone.trim());
				}
				if (address != null) {
					existing.setAddress(address.trim());
				}
				userDAO.updateUser(existing);
				session.setAttribute("user", existing);
			}
			section = "profile";
		} else if ("acceptOrder".equalsIgnoreCase(action)) {
			int orderId;
			try {
				orderId = Integer.parseInt(req.getParameter("orderId"));
			} catch (NumberFormatException e) {
				orderId = 0;
			}
			if (orderId > 0) {
				boolean claimed = orderDAO.claimOrderForDelivery(orderId, user.getUserId());
				if (claimed) {
					session.setAttribute("deliveryNotice", "Order #" + orderId + " accepted and assigned to you.");
				} else {
					session.setAttribute("deliveryError", "Order #" + orderId + " was already accepted by another delivery partner.");
				}
			}
		} else {
			int orderId;
			try {
				orderId = Integer.parseInt(req.getParameter("orderId"));
			} catch (NumberFormatException e) {
				orderId = 0;
			}
			String status = req.getParameter("status");
			if (orderId > 0 && status != null && !status.trim().isEmpty()) {
				boolean updated = orderDAO.updateOrderStatusForDeliveryAgent(orderId, user.getUserId(), status.trim());
				if (!updated) {
					session.setAttribute("deliveryError", "Order #" + orderId + " was already accepted by another delivery partner.");
				}
			}
		}

		resp.sendRedirect("delivery-dashboard?section=" + section);
	}

	private User getAuthorizedAgent(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user != null && "DeliveryAgent".equalsIgnoreCase(user.getRole())) {
			return user;
		}
		return null;
	}
}
