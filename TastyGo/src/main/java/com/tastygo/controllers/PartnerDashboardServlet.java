package com.tastygo.controllers;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tastygo.DAO.MenuDAO;
import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.OrderItemDAO;
import com.tastygo.DAO.RestaurantDAO;
import com.tastygo.DAO.SupportTicketDAO;
import com.tastygo.DAOImpl.MenuDAOImpl;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.OrderItemDAOImpl;
import com.tastygo.DAOImpl.RestaurantDAOImpl;
import com.tastygo.DAOImpl.SupportTicketDAOImpl;
import com.tastygo.model.Menu;
import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.Restaurant;
import com.tastygo.model.SupportMessage;
import com.tastygo.model.SupportTicket;
import com.tastygo.model.User;
import com.tastygo.util.UploadUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/partner-dashboard")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class PartnerDashboardServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private RestaurantDAO restaurantDAO;
	private MenuDAO menuDAO;
	private OrderDAO orderDAO;
	private OrderItemDAO orderItemDAO;
	private SupportTicketDAO supportTicketDAO;

	@Override
	public void init() throws ServletException {
		this.restaurantDAO = new RestaurantDAOImpl();
		this.menuDAO = new MenuDAOImpl();
		this.orderDAO = new OrderDAOImpl();
		this.orderItemDAO = new OrderItemDAOImpl();
		this.supportTicketDAO = new SupportTicketDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getAuthorizedPartner(req);
		if (user == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		List<Restaurant> restaurants = restaurantDAO.getRestaurantsByAdmin(user.getUserId());
		if (restaurants.isEmpty()) {
			restaurants = restaurantDAO.getAllRestaurants();
		}

		int selectedRestaurantId = parseIntOrZero(req.getParameter("restaurantId"));
		if (selectedRestaurantId == 0 && !restaurants.isEmpty()) {
			selectedRestaurantId = restaurants.get(0).getRestaurantId();
		}

		Restaurant currentRestaurant = selectedRestaurantId > 0 ? restaurantDAO.getRestaurant(selectedRestaurantId) : null;
		List<Menu> menuItems = selectedRestaurantId > 0 ? menuDAO.getAllMenusByRestaurant(selectedRestaurantId) : List.of();
		List<Order> orders = selectedRestaurantId > 0 ? orderDAO.getAllOrdersByRestaurant(selectedRestaurantId) : List.of();

		Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
		for (Order o : orders) {
			orderItemsMap.put(o.getOrderId(), orderItemDAO.getOrderItems(o.getOrderId()));
		}

		List<SupportTicket> partnerTickets = supportTicketDAO.getTicketsByUser(user.getUserId());
		Map<Integer, List<SupportMessage>> ticketMessagesMap = new HashMap<>();
		for (SupportTicket t : partnerTickets) {
			ticketMessagesMap.put(t.getTicketId(), supportTicketDAO.getMessagesByTicket(t.getTicketId()));
		}

		String section = req.getParameter("section");
		if (section == null || section.trim().isEmpty()) {
			section = "overview";
		}

		req.setAttribute("activeSection", section);
		req.setAttribute("restaurants", restaurants);
		req.setAttribute("currentRestaurant", currentRestaurant);
		req.setAttribute("selectedRestaurantId", selectedRestaurantId);
		req.setAttribute("menuItems", menuItems);
		req.setAttribute("orders", orders);
		req.setAttribute("orderItemsMap", orderItemsMap);
		req.setAttribute("partnerTickets", partnerTickets);
		req.setAttribute("ticketMessagesMap", ticketMessagesMap);
		req.getRequestDispatcher("partner-dashboard.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		User user = getAuthorizedPartner(req);
		if (user == null) {
			resp.sendRedirect("login.jsp");
			return;
		}

		String action = req.getParameter("action");
		String section = req.getParameter("section");
		if (section == null || section.trim().isEmpty()) {
			section = "overview";
		}
		int restaurantId = parseIntOrZero(req.getParameter("restaurantId"));

		if ("addMenu".equalsIgnoreCase(action) && restaurantId > 0) {
			String itemName = req.getParameter("itemName");
			String description = req.getParameter("description");
			String category = req.getParameter("category");
			String imagePath = req.getParameter("imagePath");
			double price = parseDoubleOrZero(req.getParameter("price"));
			boolean isVeg = "true".equalsIgnoreCase(req.getParameter("isVeg")) || "on".equalsIgnoreCase(req.getParameter("isVeg"));

			if (imagePath == null || imagePath.trim().isEmpty()) {
				imagePath = "assets/images/dish-biryani.jpg";
			}

			Menu menu = new Menu(
					restaurantId,
					itemName == null ? "Special Dish" : itemName.trim(),
					description == null ? "" : description.trim(),
					price,
					(category == null || category.trim().isEmpty()) ? "Recommended" : category.trim(),
					isVeg,
					true,
					imagePath.trim());
			menuDAO.addMenu(menu);
			section = "menu";
		} else if ("toggleAvailability".equalsIgnoreCase(action)) {
			int menuItemId = parseIntOrZero(req.getParameter("menuItemId"));
			Menu item = menuDAO.getMenu(menuItemId);
			if (item != null) {
				item.setAvailable(!item.isAvailable());
				menuDAO.updateMenu(item);
			}
			section = "menu";
		} else if ("updateOrderStatus".equalsIgnoreCase(action)) {
			int orderId = parseIntOrZero(req.getParameter("orderId"));
			String status = req.getParameter("status");
			if (orderId > 0 && status != null && !status.trim().isEmpty()) {
				orderDAO.updateOrderStatus(orderId, status.trim());
			}
			section = "orders";
		} else if ("deleteMenu".equalsIgnoreCase(action)) {
			int menuItemId = parseIntOrZero(req.getParameter("menuItemId"));
			if (menuItemId > 0) {
				menuDAO.deleteMenu(menuItemId);
			}
			section = "menu";
		} else if ("raiseTicket".equalsIgnoreCase(action)) {
			String subject = req.getParameter("subject");
			String priority = req.getParameter("priority");
			String message = req.getParameter("message");
			if (subject != null && !subject.trim().isEmpty()) {
				String proofPath = null;
				if (req.getContentType() != null && req.getContentType().toLowerCase().contains("multipart/form-data")) {
					Part filePart = req.getPart("proofImage");
					proofPath = UploadUtil.saveTicketProof(filePart, getServletContext());
				}
				SupportTicket ticket = new SupportTicket();
				ticket.setCustomerId(user.getUserId());
				ticket.setRaisedByRole("RestaurantOwner");
				ticket.setRestaurantId(restaurantId);
				ticket.setSubject(subject.trim());
				ticket.setProofImagePath(proofPath);
				ticket.setPriority((priority != null && !priority.trim().isEmpty()) ? priority.trim() : "MEDIUM");
				ticket.setStatus("OPEN");
				supportTicketDAO.createTicket(ticket, message);
			}
			section = "tickets";
		}

		resp.sendRedirect("partner-dashboard?section=" + section + (restaurantId > 0 ? "&restaurantId=" + restaurantId : ""));
	}

	private User getAuthorizedPartner(HttpServletRequest req) {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user != null && "RestaurantOwner".equalsIgnoreCase(user.getRole())) {
			return user;
		}
		return null;
	}

	private int parseIntOrZero(String val) {
		try {
			return Integer.parseInt(val);
		} catch (NumberFormatException e) {
			return 0;
		}
	}

	private double parseDoubleOrZero(String val) {
		try {
			return Double.parseDouble(val);
		} catch (Exception e) {
			return 0.0;
		}
	}
}
