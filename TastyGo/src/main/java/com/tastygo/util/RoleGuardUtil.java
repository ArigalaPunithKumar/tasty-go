package com.tastygo.util;

import java.io.IOException;

import com.tastygo.model.User;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Enforces strict separation between Customer ordering flows and operational portals
 * (Admin, RestaurantOwner, DeliveryAgent).
 */
public class RoleGuardUtil {

	private RoleGuardUtil() {
	}

	public static String getOperationalPortal(User user) {
		if (user == null || user.getRole() == null) {
			return null;
		}
		String role = user.getRole().trim();
		if ("Admin".equalsIgnoreCase(role)) {
			return "admin-dashboard";
		}
		if ("RestaurantOwner".equalsIgnoreCase(role)) {
			return "partner-dashboard";
		}
		if ("DeliveryAgent".equalsIgnoreCase(role)) {
			return "delivery-dashboard";
		}
		return null;
	}

	public static boolean redirectIfOperationalRole(HttpServletRequest req, HttpServletResponse resp)
			throws IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		String portal = getOperationalPortal(user);
		if (portal != null) {
			resp.sendRedirect(portal);
			return true;
		}
		return false;
	}
}
