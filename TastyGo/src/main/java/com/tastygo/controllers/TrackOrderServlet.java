package com.tastygo.controllers;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.UserDAO;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.UserDAOImpl;
import com.tastygo.model.Order;
import com.tastygo.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/track-order")
public class TrackOrderServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private static final Pattern GPS_PATTERN = Pattern.compile("GPS:\\s*([0-9.-]+),\\s*([0-9.-]+)");

	private OrderDAO orderDAO;
	private UserDAO userDAO;

	@Override
	public void init() throws ServletException {
		this.orderDAO = new OrderDAOImpl();
		this.userDAO = new UserDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
			return;
		}

		int orderId;
		try {
			orderId = Integer.parseInt(req.getParameter("orderId"));
		} catch (NumberFormatException e) {
			resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}

		Order order = orderDAO.getOrder(orderId);
		String role = user.getRole() != null ? user.getRole() : "";
		boolean allowed = order != null && (
				order.getCustomerId() == user.getUserId()
				|| "Admin".equalsIgnoreCase(role)
				|| "DeliveryAgent".equalsIgnoreCase(role));
		if (!allowed) {
			resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		User rider = (order.getDeliveryAgentId() != null && order.getDeliveryAgentId() > 0)
				? userDAO.getUser(order.getDeliveryAgentId())
				: userDAO.getActiveDeliveryAgent();
		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		resp.setHeader("Pragma", "no-cache");
		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		PrintWriter out = resp.getWriter();

		out.print("{");
		out.print("\"orderId\":" + order.getOrderId() + ",");
		out.print("\"status\":\"" + esc(order.getStatus()) + "\",");
		out.print("\"serverTimeMs\":" + System.currentTimeMillis() + ",");
		out.print("\"restaurantName\":\"" + esc(order.getRestaurantName() != null ? order.getRestaurantName() : "Kitchen") + "\",");
		out.print("\"restaurantAddress\":\"" + esc(order.getRestaurantAddress() != null ? order.getRestaurantAddress() : "Kitchen Hub") + "\",");
		if (order.getRestaurantLat() != null && order.getRestaurantLng() != null) {
			out.print("\"hasRestaurantGps\":true,");
			out.print("\"restaurantLat\":" + String.format(Locale.US, "%.6f", order.getRestaurantLat()) + ",");
			out.print("\"restaurantLng\":" + String.format(Locale.US, "%.6f", order.getRestaurantLng()) + ",");
		} else {
			out.print("\"hasRestaurantGps\":false,");
		}
		out.print("\"deliveryAddress\":\"" + esc(order.getDeliveryAddress()) + "\",");

		Double custLat = order.getCustomerLat();
		Double custLng = order.getCustomerLng();
		if (custLat == null || custLng == null) {
			Matcher gm = order.getDeliveryAddress() != null ? GPS_PATTERN.matcher(order.getDeliveryAddress()) : null;
			if (gm != null && gm.find()) {
				try {
					custLat = Double.parseDouble(gm.group(1));
					custLng = Double.parseDouble(gm.group(2));
				} catch (NumberFormatException ignored) {
				}
			}
		}
		if (custLat != null && custLng != null) {
			out.print("\"hasCustomerGps\":true,");
			out.print("\"customerLat\":" + String.format(Locale.US, "%.6f", custLat) + ",");
			out.print("\"customerLng\":" + String.format(Locale.US, "%.6f", custLng) + ",");
		} else {
			out.print("\"hasCustomerGps\":false,");
		}

		if (rider != null) {
			out.print("\"riderAvailable\":true,");
			out.print("\"riderOnline\":" + rider.isOnline() + ",");
			out.print("\"riderName\":\"" + esc(rider.getFullName()) + "\",");
			out.print("\"riderPhone\":\"" + esc(rider.getPhone()) + "\",");
			out.print("\"riderHub\":\"" + esc(rider.getAddress() != null ? rider.getAddress() : "Delivery Hub") + "\",");
			if (rider.getCurrentLat() != null && rider.getCurrentLng() != null) {
				out.print("\"hasGps\":true,");
				out.print("\"lat\":" + String.format(Locale.US, "%.6f", rider.getCurrentLat()) + ",");
				out.print("\"lng\":" + String.format(Locale.US, "%.6f", rider.getCurrentLng()) + ",");
				if (custLat != null && custLng != null) {
					double distKm = haversineKm(rider.getCurrentLat(), rider.getCurrentLng(), custLat, custLng);
					int etaMin = Math.max(2, (int) Math.ceil(distKm * 3.5));
					out.print("\"distanceKm\":" + String.format(Locale.US, "%.2f", distKm) + ",");
					out.print("\"etaMinutes\":" + etaMin + ",");
				}
				out.print("\"locationUpdatedAt\":\"" + (rider.getLocationUpdatedAt() != null ? rider.getLocationUpdatedAt().toString() : "") + "\"");
			} else {
				out.print("\"hasGps\":false");
			}
		} else {
			out.print("\"riderAvailable\":false,");
			out.print("\"riderOnline\":false,");
			out.print("\"hasGps\":false");
		}
		out.print("}");
		out.flush();
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
			return;
		}
		String action = req.getParameter("action");
		if (!"updateCustomerLocation".equalsIgnoreCase(action)) {
			resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}
		int orderId;
		double lat;
		double lng;
		try {
			orderId = Integer.parseInt(req.getParameter("orderId"));
			lat = Double.parseDouble(req.getParameter("lat"));
			lng = Double.parseDouble(req.getParameter("lng"));
		} catch (Exception e) {
			resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			return;
		}

		Order order = orderDAO.getOrder(orderId);
		if (order == null || order.getCustomerId() != user.getUserId()) {
			resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
			return;
		}

		String existingAddr = order.getDeliveryAddress() != null ? order.getDeliveryAddress() : "Bengaluru";
		String baseAddr = existingAddr.replaceAll("\\s*\\|\\s*GPS:\\s*[0-9.-]+,\\s*[0-9.-]+", "").trim();
		String updatedAddr = baseAddr + String.format(Locale.US, " | GPS: %.5f,%.5f", lat, lng);
		if (updatedAddr.length() > 255) {
			updatedAddr = String.format(Locale.US, "%s | GPS: %.5f,%.5f",
					baseAddr.substring(0, Math.min(baseAddr.length(), 220)), lat, lng);
		}
		orderDAO.updateOrderCustomerLocation(orderId, user.getUserId(), updatedAddr, lat, lng);
		doGet(req, resp);
	}

	private double haversineKm(double lat1, double lng1, double lat2, double lng2) {
		double r = 6371.0;
		double dLat = Math.toRadians(lat2 - lat1);
		double dLng = Math.toRadians(lng2 - lng1);
		double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
				+ Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
				* Math.sin(dLng / 2) * Math.sin(dLng / 2);
		return 2 * r * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
	}

	private String esc(String val) {
		if (val == null) {
			return "";
		}
		return val.replace("\\", "\\\\").replace("\"", "\\\"");
	}
}
