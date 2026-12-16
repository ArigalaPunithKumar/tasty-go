package com.tastygo.controllers;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAOImpl.DeliveryChatDAOImpl;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.model.DeliveryChatMessage;
import com.tastygo.model.Order;
import com.tastygo.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/delivery-chat")
public class DeliveryChatServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private DeliveryChatDAOImpl chatDAO;
	private OrderDAO orderDAO;

	@Override
	public void init() throws ServletException {
		this.chatDAO = new DeliveryChatDAOImpl();
		this.orderDAO = new OrderDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			writeErrorJson(resp, HttpServletResponse.SC_UNAUTHORIZED, "Session expired. Sign in again.");
			return;
		}

		int orderId = parseIntOrZero(req.getParameter("orderId"));
		Order order = orderId > 0 ? orderDAO.getOrder(orderId) : null;
		if (!canAccessOrderChat(user, order)) {
			writeErrorJson(resp, HttpServletResponse.SC_FORBIDDEN, "Chat unavailable for this account.");
			return;
		}

		writeChatJson(resp, orderId, user.getUserId());
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			writeErrorJson(resp, HttpServletResponse.SC_UNAUTHORIZED, "Session expired. Sign in again.");
			return;
		}

		int orderId = parseIntOrZero(req.getParameter("orderId"));
		Order order = orderId > 0 ? orderDAO.getOrder(orderId) : null;
		if (!canAccessOrderChat(user, order)) {
			writeErrorJson(resp, HttpServletResponse.SC_FORBIDDEN, "Chat unavailable for this account.");
			return;
		}

		String message = req.getParameter("message");
		if (message != null && !message.trim().isEmpty()) {
			String role = (user.getRole() != null) ? user.getRole() : "Customer";
			chatDAO.addMessage(orderId, user.getUserId(), role, message.trim());
		}

		if ("fetch".equalsIgnoreCase(req.getHeader("X-Requested-With")) || "1".equals(req.getParameter("ajax"))) {
			writeChatJson(resp, orderId, user.getUserId());
			return;
		}

		if ("DeliveryAgent".equalsIgnoreCase(user.getRole())) {
			resp.sendRedirect("delivery-dashboard");
		} else {
			resp.sendRedirect("orders");
		}
	}

	private boolean canAccessOrderChat(User user, Order order) {
		if (user == null || order == null) {
			return false;
		}
		String role = user.getRole() == null ? "" : user.getRole();
		if ("Admin".equalsIgnoreCase(role)) {
			return true;
		}
		if ("DeliveryAgent".equalsIgnoreCase(role)) {
			return order.getDeliveryAgentId() == null || order.getDeliveryAgentId().intValue() == user.getUserId();
		}
		return order.getCustomerId() == user.getUserId();
	}

	private void writeErrorJson(HttpServletResponse resp, int status, String message) throws IOException {
		resp.setStatus(status);
		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		resp.setHeader("Pragma", "no-cache");
		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		PrintWriter out = resp.getWriter();
		out.print("{\"error\":\"" + esc(message) + "\"}");
		out.flush();
	}

	private void writeChatJson(HttpServletResponse resp, int orderId, int viewerUserId) throws IOException {
		List<DeliveryChatMessage> list = chatDAO.getMessagesByOrderId(orderId);
		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		resp.setHeader("Pragma", "no-cache");
		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		PrintWriter out = resp.getWriter();
		out.print("{\"orderId\":" + orderId + ",\"viewerUserId\":" + viewerUserId + ",\"messages\":[");
		for (int i = 0; i < list.size(); i++) {
			DeliveryChatMessage m = list.get(i);
			if (i > 0) {
				out.print(",");
			}
			out.print("{");
			out.print("\"messageId\":" + m.getMessageId() + ",");
			out.print("\"senderName\":\"" + esc(m.getSenderName() != null ? m.getSenderName() : "User") + "\",");
			out.print("\"senderRole\":\"" + esc(m.getSenderRole()) + "\",");
			out.print("\"message\":\"" + esc(m.getMessage()) + "\",");
			out.print("\"isMine\":" + (m.getSenderUserId() == viewerUserId) + ",");
			out.print("\"createdAt\":\"" + (m.getCreatedAt() != null ? m.getCreatedAt().toString() : "") + "\"");
			out.print("}");
		}
		out.print("]}");
		out.flush();
	}

	private String esc(String val) {
		if (val == null) {
			return "";
		}
		return val.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ").replace("\t", " ");
	}

	private int parseIntOrZero(String val) {
		try {
			return Integer.parseInt(val);
		} catch (NumberFormatException e) {
			return 0;
		}
	}
}
