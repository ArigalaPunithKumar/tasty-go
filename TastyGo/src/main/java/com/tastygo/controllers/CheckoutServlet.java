package com.tastygo.controllers;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import com.tastygo.DAO.MenuDAO;
import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.MenuDAOImpl;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.Cart;
import com.tastygo.model.CartItem;
import com.tastygo.model.Menu;
import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.Payment;
import com.tastygo.model.User;
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private static final double DELIVERY_FEE = 29.00;
	private static final double GST_RATE = 0.05;

	private OrderDAO orderDAO;
	private MenuDAO menuDAO;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.orderDAO = new OrderDAOImpl();
		this.menuDAO = new MenuDAOImpl();
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(true);
		User user = (User) session.getAttribute("user");
		Cart cart = (Cart) session.getAttribute("cart");

		if (user == null) {
			session.setAttribute("redirectAfterLogin", "checkout");
			resp.sendRedirect("login.jsp");
			return;
		}
		if (cart == null || cart.isEmpty()) {
			resp.sendRedirect("cart.jsp");
			return;
		}

		int onlineRiders = userDAO.countOnlineDeliveryAgents();
		User activeRider = userDAO.getActiveDeliveryAgent();
		req.setAttribute("onlineRiders", onlineRiders);
		req.setAttribute("activeRider", activeRider);

		// Idempotency token to guard against accidental duplicate order submissions
		String token = UUID.randomUUID().toString();
		session.setAttribute("checkoutToken", token);

		req.getRequestDispatcher("checkout.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(true);
		User user = (User) session.getAttribute("user");
		Cart cart = (Cart) session.getAttribute("cart");
		Integer restaurantId = (Integer) session.getAttribute("restaurantId");

		if (user == null) {
			session.setAttribute("redirectAfterLogin", "checkout");
			resp.sendRedirect("login.jsp");
			return;
		}
		if (cart == null || cart.isEmpty() || restaurantId == null) {
			resp.sendRedirect("cart.jsp");
			return;
		}

		int onlineRiders = userDAO.countOnlineDeliveryAgents();
		User activeRider = userDAO.getActiveDeliveryAgent();
		req.setAttribute("onlineRiders", onlineRiders);
		req.setAttribute("activeRider", activeRider);
		if (onlineRiders <= 0) {
			session.setAttribute("checkoutToken", UUID.randomUUID().toString());
			req.setAttribute("error", "No delivery partner is available right now. Please try again shortly.");
			req.getRequestDispatcher("checkout.jsp").forward(req, resp);
			return;
		}

		String submittedToken = req.getParameter("checkoutToken");
		String expectedToken = (String) session.getAttribute("checkoutToken");
		if (expectedToken != null && submittedToken != null && !expectedToken.equals(submittedToken)) {
			resp.sendRedirect("orderConfirmation.jsp");
			return;
		}
		session.removeAttribute("checkoutToken");

		String addressType = clean(req.getParameter("addressType"), "Home");
		String houseNo = clean(req.getParameter("houseNo"), "");
		String street = clean(req.getParameter("street"), "");
		String landmark = clean(req.getParameter("landmark"), "");
		String city = clean(req.getParameter("city"), "Bengaluru");
		String pinCode = clean(req.getParameter("pinCode"), "");
		String contactPhone = clean(req.getParameter("contactPhone"), user.getPhone() != null ? user.getPhone() : "");
		String liveCoords = clean(req.getParameter("liveCoords"), "");
		String deliveryMode = clean(req.getParameter("deliveryMode"), "STANDARD");
		String scheduledSlot = clean(req.getParameter("scheduledSlot"), "");
		boolean contactless = "true".equalsIgnoreCase(req.getParameter("contactless"))
				|| "on".equalsIgnoreCase(req.getParameter("contactless"));
		String deliveryInstructions = clean(req.getParameter("deliveryInstructions"), "");
		String cookingRequests = clean(req.getParameter("cookingRequests"), cart.getCookingRequests());
		if (cookingRequests.length() > 255) {
			cookingRequests = cookingRequests.substring(0, 252) + "...";
		}
		String couponCode = clean(req.getParameter("couponCode"), "").toUpperCase();
		String paymentMode = clean(req.getParameter("paymentMode"), "UPI");

		double tipAmount = parseNonNegativeTip(req.getParameter("tipAmount"));

		StringBuilder addrBuilder = new StringBuilder();
		addrBuilder.append("[").append(addressType).append("] ");
		if (!houseNo.isEmpty()) {
			addrBuilder.append(houseNo).append(", ");
		}
		if (!street.isEmpty()) {
			addrBuilder.append(street);
		} else if (user.getAddress() != null && !user.getAddress().isEmpty()) {
			addrBuilder.append(user.getAddress());
		} else {
			addrBuilder.append("Bengaluru");
		}
		if (!landmark.isEmpty()) {
			addrBuilder.append(" (Near ").append(landmark).append(")");
		}
		addrBuilder.append(", ").append(city);
		if (!pinCode.isEmpty()) {
			addrBuilder.append(" - ").append(pinCode);
		}
		if (!contactPhone.isEmpty()) {
			addrBuilder.append(" | Ph: ").append(contactPhone);
		}
		if (!liveCoords.isEmpty()) {
			addrBuilder.append(" | GPS: ").append(liveCoords);
		}
		if ("SCHEDULED".equalsIgnoreCase(deliveryMode) && !scheduledSlot.isEmpty()) {
			addrBuilder.append(" | Slot: ").append(scheduledSlot);
		}
		if (contactless) {
			addrBuilder.append(" | Contactless Drop-off");
		}
		if (!deliveryInstructions.isEmpty()) {
			addrBuilder.append(" | Note: ").append(deliveryInstructions);
		}

		String fullDeliveryAddress = addrBuilder.toString();
		if (fullDeliveryAddress.length() > 255) {
			fullDeliveryAddress = fullDeliveryAddress.substring(0, 252) + "...";
		}

		double itemSubtotal = 0.0;
		List<OrderItem> orderItems = new ArrayList<>();
		for (CartItem cartItem : cart.getItems().values()) {
			Menu dbMenu = menuDAO.getMenu(cartItem.getItemId());
			if (dbMenu == null || !dbMenu.isAvailable()) {
				req.setAttribute("error", cartItem.getName() + " is currently unavailable.");
				req.getRequestDispatcher("cart.jsp").forward(req, resp);
				return;
			}
			double unitPrice = dbMenu.getPrice();
			double lineTotal = unitPrice * cartItem.getQuantity();
			itemSubtotal += lineTotal;

			String perItemReq = req.getParameter("cookingRequest_" + dbMenu.getMenuItemId());
			if (perItemReq == null || perItemReq.trim().isEmpty()) {
				perItemReq = cartItem.getCookingRequest();
			} else {
				perItemReq = perItemReq.trim();
			}
			if (perItemReq != null && perItemReq.length() > 255) {
				perItemReq = perItemReq.substring(0, 252) + "...";
			}

			OrderItem orderItem = new OrderItem();
			orderItem.setMenuItemId(dbMenu.getMenuItemId());
			orderItem.setItemName(dbMenu.getItemName());
			orderItem.setQuantity(cartItem.getQuantity());
			orderItem.setItemPrice(unitPrice);
			orderItem.setItemTotal(lineTotal);
			orderItem.setCookingRequest(perItemReq);
			orderItems.add(orderItem);
		}

		double discount = 0.0;
		if ("TASTY50".equals(couponCode) && itemSubtotal >= 299.0) {
			discount = 50.0;
		} else if ("WELCOME20".equals(couponCode) && itemSubtotal >= 199.0) {
			discount = Math.min(100.0, Math.round(itemSubtotal * 0.20 * 100.0) / 100.0);
		}

		double taxable = Math.max(0.0, itemSubtotal - discount);
		double gst = Math.round(taxable * GST_RATE * 100.0) / 100.0;
		double delivery = itemSubtotal >= 499.0 ? 0.0 : DELIVERY_FEE;
		double grandTotal = Math.round((taxable + gst + delivery + tipAmount) * 100.0) / 100.0;

		Order order = new Order();
		order.setCustomerId(user.getUserId());
		order.setRestaurantId(restaurantId);
		order.setOrderDate(new Timestamp(System.currentTimeMillis()));
		order.setTotalAmount(grandTotal);
		order.setStatus("PLACED");
		order.setPaymentMode(paymentMode);
		order.setDeliveryAddress(fullDeliveryAddress);
		if (!liveCoords.isEmpty() && liveCoords.contains(",")) {
			String[] parts = liveCoords.split(",");
			if (parts.length == 2) {
				try {
					order.setCustomerLat(Double.parseDouble(parts[0].trim()));
					order.setCustomerLng(Double.parseDouble(parts[1].trim()));
				} catch (NumberFormatException ignored) {
				}
			}
		}
		order.setCookingRequests(cookingRequests);

		String txRef = "TG-" + System.currentTimeMillis() + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
		String payStatus = "COD".equalsIgnoreCase(paymentMode) ? "PENDING_COD" : "SUCCESS";

		Payment payment = new Payment();
		payment.setCustomerId(user.getUserId());
		payment.setPaymentMode(paymentMode);
		payment.setPaymentStatus(payStatus);
		payment.setTransactionRef(txRef);
		payment.setAmount(grandTotal);
		payment.setTipAmount(tipAmount);
		payment.setDiscountAmount(discount);
		payment.setPaidAt(new Timestamp(System.currentTimeMillis()));

		int orderId = orderDAO.placeOrderWithItemsAndPayment(order, orderItems, payment);
		if (orderId > 0) {
			Order savedOrder = orderDAO.getOrder(orderId);
			User updatedUser = userDAO.getUser(user.getUserId());
			if (updatedUser != null) {
				session.setAttribute("user", updatedUser);
			}
			session.setAttribute("lastOrder", savedOrder);
			session.setAttribute("lastPayment", payment);
			session.setAttribute("assignedRider", activeRider);
			session.removeAttribute("cart");
			session.removeAttribute("restaurantId");
			session.removeAttribute("cookingRequests");
			resp.sendRedirect("orderConfirmation.jsp");
		} else {
			session.setAttribute("checkoutToken", UUID.randomUUID().toString());
			req.setAttribute("error", "Order transaction rolled back cleanly. Please verify your items and try again.");
			req.getRequestDispatcher("checkout.jsp").forward(req, resp);
		}
	}

	private String clean(String value, String fallback) {
		if (value == null || value.trim().isEmpty()) {
			return fallback;
		}
		return value.trim();
	}

	private double parseNonNegativeTip(String raw) {
		try {
			double tip = Double.parseDouble(raw);
			return tip >= 0 && tip <= 500 ? tip : 0.0;
		} catch (Exception e) {
			return 0.0;
		}
	}
}
