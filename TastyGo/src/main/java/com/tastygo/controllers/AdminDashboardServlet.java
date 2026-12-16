package com.tastygo.controllers;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.OrderItemDAO;
import com.tastygo.DAO.RestaurantDAO;
import com.tastygo.DAO.SupportTicketDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.AdminAuditLogDAOImpl;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.OrderItemDAOImpl;
import com.tastygo.DAOImpl.RestaurantDAOImpl;
import com.tastygo.DAOImpl.SupportTicketDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.AdminAuditLog;
import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.Restaurant;
import com.tastygo.model.SupportMessage;
import com.tastygo.model.SupportTicket;
import com.tastygo.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private UserDAO userDAO;
	private RestaurantDAO restaurantDAO;
	private OrderDAO orderDAO;
	private OrderItemDAO orderItemDAO;
	private SupportTicketDAO supportTicketDAO;
	private AdminAuditLogDAOImpl auditLogDAO;

	@Override
	public void init() throws ServletException {
		this.userDAO = new UserDAOImpl();
		this.restaurantDAO = new RestaurantDAOImpl();
		this.orderDAO = new OrderDAOImpl();
		this.orderItemDAO = new OrderItemDAOImpl();
		this.supportTicketDAO = new SupportTicketDAOImpl();
		this.auditLogDAO = new AdminAuditLogDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User admin = getAuthorizedAdmin(req);
		if (admin == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		List<User> users = userDAO.getAllUsers();
		List<Restaurant> restaurants = restaurantDAO.getAllRestaurants();
		List<Order> orders = orderDAO.getAllOrders();
		List<SupportTicket> tickets = supportTicketDAO.getAllTickets();
		List<AdminAuditLog> auditLogs = auditLogDAO.getRecentLogs();

		Map<Integer, List<SupportMessage>> ticketMessagesMap = new HashMap<>();
		for (SupportTicket t : tickets) {
			ticketMessagesMap.put(t.getTicketId(), supportTicketDAO.getMessagesByTicket(t.getTicketId()));
		}

		Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
		for (Order o : orders) {
			orderItemsMap.put(o.getOrderId(), orderItemDAO.getOrderItems(o.getOrderId()));
		}

		String section = req.getParameter("section");
		if (section == null || section.trim().isEmpty()) {
			section = "overview";
		}

		req.setAttribute("activeSection", section);
		req.setAttribute("users", users);
		req.setAttribute("restaurants", restaurants);
		req.setAttribute("orders", orders);
		req.setAttribute("orderItemsMap", orderItemsMap);
		req.setAttribute("tickets", tickets);
		req.setAttribute("ticketMessagesMap", ticketMessagesMap);
		req.setAttribute("auditLogs", auditLogs);
		req.getRequestDispatcher("admin-dashboard.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User admin = getAuthorizedAdmin(req);
		if (admin == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		String action = req.getParameter("action");
		String returnSection = req.getParameter("section");
		if (returnSection == null || returnSection.trim().isEmpty()) {
			returnSection = "overview";
		}

		if ("addRestaurant".equalsIgnoreCase(action)) {
			String name = req.getParameter("name");
			String cuisineType = req.getParameter("cuisineType");
			String address = req.getParameter("address");
			String imagePath = req.getParameter("imagePath");
			int deliveryTime = parseIntOrZero(req.getParameter("deliveryTime"));
			double rating = parseDoubleOrDefault(req.getParameter("rating"), 4.5);

			if (name != null && !name.trim().isEmpty()) {
				Restaurant newRest = new Restaurant(
						name.trim(),
						(cuisineType == null || cuisineType.trim().isEmpty()) ? "Multi Cuisine" : cuisineType.trim(),
						deliveryTime > 0 ? deliveryTime : 30,
						(address == null || address.trim().isEmpty()) ? "Bengaluru" : address.trim(),
						admin.getUserId(),
						rating,
						true,
						(imagePath == null || imagePath.trim().isEmpty()) ? "assets/images/dish-biryani.jpg" : imagePath.trim());
				int newId = restaurantDAO.addRestaurant(newRest);
				auditLogDAO.logAction(admin.getUserId(), "CREATE_RESTAURANT", "RESTAURANT", newId,
						"{\"name\":\"" + escapeJson(newRest.getName()) + "\"}");
			}
			returnSection = "restaurants";
		} else if ("updateRestaurantImage".equalsIgnoreCase(action)) {
			int restaurantId = parseIntOrZero(req.getParameter("restaurantId"));
			String imagePath = req.getParameter("imagePath");
			Restaurant restaurant = restaurantDAO.getRestaurant(restaurantId);
			if (restaurant != null && imagePath != null && !imagePath.trim().isEmpty()) {
				restaurant.setImagePath(imagePath.trim());
				restaurantDAO.updateRestaurant(restaurant);
				auditLogDAO.logAction(admin.getUserId(), "UPDATE_IMAGE", "RESTAURANT", restaurantId,
						"{\"imagePath\":\"" + escapeJson(imagePath.trim()) + "\"}");
			}
			returnSection = "restaurants";
		} else if ("toggleRestaurant".equalsIgnoreCase(action)) {
			int restaurantId = parseIntOrZero(req.getParameter("restaurantId"));
			Restaurant restaurant = restaurantDAO.getRestaurant(restaurantId);
			if (restaurant != null) {
				restaurant.setActive(!restaurant.isActive());
				restaurantDAO.updateRestaurant(restaurant);
				auditLogDAO.logAction(admin.getUserId(), restaurant.isActive() ? "ACTIVATE" : "SUSPEND",
						"RESTAURANT", restaurantId, "{\"isActive\":" + restaurant.isActive() + "}");
			}
			returnSection = "restaurants";
		} else if ("updateOrderStatus".equalsIgnoreCase(action)) {
			int orderId = parseIntOrZero(req.getParameter("orderId"));
			String status = req.getParameter("status");
			if (orderId > 0 && status != null && !status.trim().isEmpty()) {
				orderDAO.updateOrderStatus(orderId, status.trim());
				auditLogDAO.logAction(admin.getUserId(), "UPDATE_ORDER_STATUS", "FOOD_ORDER", orderId,
						"{\"status\":\"" + escapeJson(status.trim()) + "\"}");
			}
			returnSection = "orders";
		} else if ("updateTicket".equalsIgnoreCase(action)) {
			int ticketId = parseIntOrZero(req.getParameter("ticketId"));
			String status = req.getParameter("status");
			String reply = req.getParameter("reply");
			if (ticketId > 0) {
				if (status != null && !status.trim().isEmpty()) {
					supportTicketDAO.updateTicketStatus(ticketId, status.trim());
				}
				if (reply != null && !reply.trim().isEmpty()) {
					supportTicketDAO.addMessage(ticketId, admin.getUserId(), reply.trim());
				}
				auditLogDAO.logAction(admin.getUserId(), "UPDATE_TICKET", "SUPPORT_TICKET", ticketId,
						"{\"status\":\"" + escapeJson(status) + "\"}");
			}
			returnSection = "tickets";
		} else if ("updateUserRole".equalsIgnoreCase(action)) {
			int userId = parseIntOrZero(req.getParameter("userId"));
			String newRole = req.getParameter("role");
			User target = userDAO.getUser(userId);
			if (target != null && newRole != null && !newRole.trim().isEmpty() && target.getUserId() != admin.getUserId()) {
				target.setRole(newRole.trim());
				userDAO.updateUser(target);
				auditLogDAO.logAction(admin.getUserId(), "UPDATE_ROLE", "USER_ACCOUNT", userId,
						"{\"role\":\"" + escapeJson(newRole.trim()) + "\"}");
			}
			returnSection = "users";
		}

		resp.sendRedirect("admin-dashboard?section=" + returnSection);
	}

	private User getAuthorizedAdmin(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user != null && "Admin".equalsIgnoreCase(user.getRole())) {
			return user;
		}
		return null;
	}

	private String escapeJson(String val) {
		if (val == null) {
			return "";
		}
		return val.replace("\\", "\\\\").replace("\"", "\\\"");
	}

	private int parseIntOrZero(String value) {
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return 0;
		}
	}

	private double parseDoubleOrDefault(String value, double fallback) {
		try {
			return Double.parseDouble(value);
		} catch (Exception e) {
			return fallback;
		}
	}
}
