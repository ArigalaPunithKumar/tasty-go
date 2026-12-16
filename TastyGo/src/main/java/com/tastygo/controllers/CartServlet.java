package com.tastygo.controllers;

import java.io.IOException;
import java.io.PrintWriter;

import com.tastygo.DAO.MenuDAO;
import com.tastygo.DAOImpl.MenuDAOImpl;
import com.tastygo.model.Cart;
import com.tastygo.model.CartItem;
import com.tastygo.model.Menu;
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private MenuDAO menuDAO;

	@Override
	public void init() throws ServletException {
		this.menuDAO = new MenuDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		req.getRequestDispatcher("cart.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession();
		Cart cart = (Cart) session.getAttribute("cart");
		Integer oldRestaurantId = (Integer) session.getAttribute("restaurantId");
		boolean isAjax = "fetch".equalsIgnoreCase(req.getHeader("X-Requested-With"))
				|| "1".equals(req.getParameter("ajax"));

		String action = req.getParameter("action");
		boolean restaurantReset = false;
		String itemName = "";

		if ("clear".equalsIgnoreCase(action)) {
			if (cart != null) {
				cart.clear();
			}
			session.removeAttribute("restaurantId");
			session.removeAttribute("cookingRequests");
			if (isAjax) {
				writeJsonResponse(resp, true, 0, 0, 0.0, cart, false, "Cart cleared");
				return;
			}
			resp.sendRedirect("cart.jsp");
			return;
		}

		if ("saveCookingRequests".equalsIgnoreCase(action)) {
			String notes = req.getParameter("cookingRequests");
			String cleanNotes = notes == null ? "" : notes.trim();
			session.setAttribute("cookingRequests", cleanNotes);
			if (cart != null) {
				cart.setCookingRequests(cleanNotes);
			}
			if (isAjax) {
				writeJsonResponse(resp, true, 0, 0, 0.0, cart, false, "Cooking request saved");
				return;
			}
			resp.sendRedirect("cart.jsp");
			return;
		}

		int itemId = parseIntOrZero(req.getParameter("itemId"));
		int resultingQty = 0;
		double resultingLineTotal = 0.0;

		if ("updateItemNote".equalsIgnoreCase(action) && cart != null && itemId > 0) {
			CartItem target = cart.getItems().get(itemId);
			if (target != null) {
				String note = req.getParameter("cookingRequest");
				target.setCookingRequest(note != null ? note.trim() : "");
				resultingQty = target.getQuantity();
				resultingLineTotal = target.getTotalPrice();
			}
			if (isAjax) {
				writeJsonResponse(resp, true, itemId, resultingQty, resultingLineTotal, cart, false, "Item note saved");
				return;
			}
			resp.sendRedirect("cart.jsp");
			return;
		}

		if ("add".equalsIgnoreCase(action)) {
			Menu menuItem = menuDAO.getMenu(itemId);
			if (menuItem == null || !menuItem.isAvailable()) {
				if (isAjax) {
					writeJsonResponse(resp, false, itemId, 0, 0.0, cart, false, "Item unavailable");
					return;
				}
				resp.sendRedirect("home");
				return;
			}

			int newRestaurantId = menuItem.getRestaurantId();
			int quantity = Math.max(1, parseIntOrZero(req.getParameter("quantity")));
			itemName = menuItem.getItemName();

			// Single-restaurant cart enforcement
			if (cart == null || oldRestaurantId == null || !oldRestaurantId.equals(newRestaurantId)) {
				restaurantReset = (cart != null && !cart.isEmpty() && oldRestaurantId != null && !oldRestaurantId.equals(newRestaurantId));
				cart = new Cart();
				session.setAttribute("cart", cart);
				session.setAttribute("restaurantId", newRestaurantId);
			}

			CartItem cartItem = new CartItem(
					menuItem.getMenuItemId(),
					menuItem.getRestaurantId(),
					menuItem.getItemName(),
					menuItem.getPrice(),
					quantity,
					menuItem.getImagePath());
			cart.addItem(cartItem);

			CartItem stored = cart.getItems().get(itemId);
			if (stored != null) {
				resultingQty = stored.getQuantity();
				resultingLineTotal = stored.getTotalPrice();
			}

			if (isAjax) {
				String msg = restaurantReset
						? "Started new cart with " + itemName
						: "Added " + itemName + " to cart";
				writeJsonResponse(resp, true, itemId, resultingQty, resultingLineTotal, cart, restaurantReset, msg);
				return;
			}

			String returnTo = req.getParameter("returnTo");
			if ("menu".equalsIgnoreCase(returnTo)) {
				resp.sendRedirect("menu?restaurantId=" + newRestaurantId);
				return;
			}
		} else if (cart != null && itemId > 0) {
			if ("update".equalsIgnoreCase(action)) {
				int quantity = parseIntOrZero(req.getParameter("quantity"));
				cart.updateItem(itemId, quantity);
				if (cart.isEmpty()) {
					session.removeAttribute("restaurantId");
				} else {
					CartItem stored = cart.getItems().get(itemId);
					if (stored != null) {
						resultingQty = stored.getQuantity();
						resultingLineTotal = stored.getTotalPrice();
						itemName = stored.getName();
					}
				}
			} else if ("remove".equalsIgnoreCase(action) || "delete".equalsIgnoreCase(action)) {
				cart.removeItem(itemId);
				if (cart.isEmpty()) {
					session.removeAttribute("restaurantId");
				}
			}

			if (isAjax) {
				writeJsonResponse(resp, true, itemId, resultingQty, resultingLineTotal, cart, false,
						resultingQty > 0 ? "Updated quantity" : "Item removed from cart");
				return;
			}
		} else if (isAjax) {
			writeJsonResponse(resp, false, itemId, 0, 0.0, cart, false, "Invalid cart operation");
			return;
		}

		resp.sendRedirect("cart.jsp");
	}

	private void writeJsonResponse(HttpServletResponse resp, boolean success, int itemId, int itemQty,
			double lineTotal, Cart cart, boolean restaurantReset, String message) throws IOException {
		double subtotal = (cart != null) ? cart.getTotalPrice() : 0.0;
		int count = (cart != null) ? cart.getTotalItems() : 0;
		double gst = Math.round(subtotal * 0.05 * 100.0) / 100.0;
		double deliveryFee = (subtotal <= 0 || subtotal >= 499.0) ? 0.0 : 29.0;
		double grandTotal = subtotal + gst + deliveryFee;

		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		PrintWriter out = resp.getWriter();
		out.print("{");
		out.print("\"success\":" + success + ",");
		out.print("\"itemId\":" + itemId + ",");
		out.print("\"itemQty\":" + itemQty + ",");
		out.print("\"lineTotal\":" + String.format(java.util.Locale.US, "%.2f", lineTotal) + ",");
		out.print("\"cartCount\":" + count + ",");
		out.print("\"itemSubtotal\":" + String.format(java.util.Locale.US, "%.2f", subtotal) + ",");
		out.print("\"gst\":" + String.format(java.util.Locale.US, "%.2f", gst) + ",");
		out.print("\"deliveryFee\":" + String.format(java.util.Locale.US, "%.2f", deliveryFee) + ",");
		out.print("\"grandTotal\":" + String.format(java.util.Locale.US, "%.2f", grandTotal) + ",");
		out.print("\"restaurantReset\":" + restaurantReset + ",");
		out.print("\"message\":\"" + escapeJson(message) + "\"");
		out.print("}");
		out.flush();
	}

	private String escapeJson(String text) {
		if (text == null) {
			return "";
		}
		return text.replace("\\", "\\\\").replace("\"", "\\\"");
	}

	private int parseIntOrZero(String value) {
		try {
			return Integer.parseInt(value);
		} catch (NumberFormatException e) {
			return 0;
		}
	}
}
