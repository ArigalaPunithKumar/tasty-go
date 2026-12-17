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
import com.tastygo.util.DBConnection;
import com.tastygo.util.DatabaseBootstrapListener;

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

		Object notice = sessionStatusNotice(req.getSession(false));
		if (notice != null) {
			req.setAttribute("adminNotice", notice);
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
				String cleanCuisine = (cuisineType == null || cuisineType.trim().isEmpty()) ? "Multi Cuisine" : cuisineType.trim();
				String resolvedImg = (imagePath != null && !imagePath.trim().isEmpty())
						? imagePath.trim()
						: defaultImageForCuisine(name + " " + cleanCuisine);
				Restaurant newRest = new Restaurant(
						name.trim(),
						cleanCuisine,
						deliveryTime > 0 ? deliveryTime : 30,
						(address == null || address.trim().isEmpty()) ? "Bengaluru" : address.trim(),
						admin.getUserId(),
						rating,
						true,
						resolvedImg);
				int newId = restaurantDAO.addRestaurant(newRest);
				auditLogDAO.logAction(admin.getUserId(), "CREATE_RESTAURANT", "RESTAURANT", newId,
						"{\"name\":\"" + escapeJson(newRest.getName()) + "\"}");
				req.getSession().setAttribute("adminNotice", "Restaurant '" + newRest.getName() + "' onboarded.");
			}
			returnSection = "restaurants";
		} else if ("syncCatalogImages".equalsIgnoreCase(action)) {
			try (java.sql.Connection con = DBConnection.getConnection()) {
				DatabaseBootstrapListener.syncAllCatalogImages(con);
				auditLogDAO.logAction(admin.getUserId(), "SYNC_CATALOG_IMAGES", "RESTAURANT", 0, "{}");
				req.getSession().setAttribute("adminNotice", "Synced all restaurant and dish images by cuisine.");
			} catch (Exception e) {
				req.getSession().setAttribute("adminNotice", "Image sync note: " + e.getMessage());
			}
			returnSection = "restaurants";
		} else if ("assignOrderAgent".equalsIgnoreCase(action)) {
			int orderId = parseIntOrZero(req.getParameter("orderId"));
			int agentId = parseIntOrZero(req.getParameter("deliveryAgentId"));
			if (orderId > 0) {
				orderDAO.assignDeliveryAgent(orderId, agentId);
				auditLogDAO.logAction(admin.getUserId(), "ASSIGN_DELIVERY_AGENT", "FOOD_ORDER", orderId,
						"{\"deliveryAgentId\":" + agentId + "}");
				req.getSession().setAttribute("adminNotice",
						agentId > 0 ? ("Assigned Order #" + orderId + " to Rider #" + agentId + ".") : ("Cleared rider assignment on Order #" + orderId + "."));
			}
			returnSection = "orders";
		} else if ("toggleRiderDuty".equalsIgnoreCase(action)) {
			int riderId = parseIntOrZero(req.getParameter("riderId"));
			User rider = userDAO.getUser(riderId);
			if (rider != null && "DeliveryAgent".equalsIgnoreCase(rider.getRole())) {
				boolean next = !rider.isOnline();
				userDAO.updateOnlineStatus(riderId, next);
				auditLogDAO.logAction(admin.getUserId(), "TOGGLE_RIDER_DUTY", "USER_ACCOUNT", riderId,
						"{\"isOnline\":" + next + "}");
				req.getSession().setAttribute("adminNotice",
						rider.getFullName() + " marked " + (next ? "ONLINE" : "OFFLINE") + ".");
			}
			returnSection = "fleet";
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

	private String defaultImageForCuisine(String textRaw) {
		String t = textRaw != null ? textRaw.toLowerCase() : "";
		if (t.contains("pizza") || t.contains("italian")) {
			return "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/960px-Pizza-3007395.jpg";
		}
		if (t.contains("burger") || t.contains("smash")) {
			return "https://www.themealdb.com/images/media/meals/44bzep1761848278.jpg";
		}
		if (t.contains("south indian") || t.contains("dosa") || t.contains("idli")) {
			return "https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Masala_Dosa_2023.jpg/960px-Masala_Dosa_2023.jpg";
		}
		if (t.contains("biryani") || t.contains("biriyani") || t.contains("hyderabadi")) {
			return "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7c/Hyderabadi_Chicken_Biryani.jpg/960px-Hyderabadi_Chicken_Biryani.jpg";
		}
		return "https://thumb.wikimedia.org/wikipedia/commons/thumb/4/41/Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg/960px-Butter_Chicken_%26_Butter_Naan_-_Home_-_Chandigarh_-_India_-_0006.jpg";
	}

	private Object sessionStatusNotice(HttpSession session) {
		if (session == null) return null;
		Object n = session.getAttribute("adminNotice");
		if (n != null) session.removeAttribute("adminNotice");
		return n;
	}

	private double parseDoubleOrDefault(String value, double fallback) {
		try {
			return Double.parseDouble(value);
		} catch (Exception e) {
			return fallback;
		}
	}
}
