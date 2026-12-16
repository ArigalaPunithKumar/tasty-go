package com.tastygo.controllers;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tastygo.DAO.OrderDAO;
import com.tastygo.DAO.SupportTicketDAO;
import com.tastygo.DAOImpl.OrderDAOImpl;
import com.tastygo.DAOImpl.SupportTicketDAOImpl;
import com.tastygo.model.Order;
import com.tastygo.model.SupportMessage;
import com.tastygo.model.SupportTicket;
import com.tastygo.model.User;
import com.tastygo.util.RoleGuardUtil;
import com.tastygo.util.UploadUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/support")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class SupportServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private SupportTicketDAO supportTicketDAO;
	private OrderDAO orderDAO;

	@Override
	public void init() throws ServletException {
		this.supportTicketDAO = new SupportTicketDAOImpl();
		this.orderDAO = new OrderDAOImpl();
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			req.getSession(true).setAttribute("redirectAfterLogin", "support");
			resp.sendRedirect("login.jsp");
			return;
		}

		List<SupportTicket> tickets = supportTicketDAO.getTicketsByUser(user.getUserId());
		Map<Integer, List<SupportMessage>> messagesMap = new HashMap<>();
		for (SupportTicket t : tickets) {
			messagesMap.put(t.getTicketId(), supportTicketDAO.getMessagesByTicket(t.getTicketId()));
		}
		List<Order> orders = orderDAO.getAllOrdersByUser(user.getUserId());

		req.setAttribute("tickets", tickets);
		req.setAttribute("messagesMap", messagesMap);
		req.setAttribute("orders", orders);
		req.getRequestDispatcher("support.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			req.getSession(true).setAttribute("redirectAfterLogin", "support");
			resp.sendRedirect("login.jsp");
			return;
		}

		String action = req.getParameter("action");
		if ("reply".equalsIgnoreCase(action)) {
			int ticketId = parseIntOrZero(req.getParameter("ticketId"));
			String message = req.getParameter("message");
			if (ticketId > 0 && message != null && !message.trim().isEmpty()) {
				supportTicketDAO.addMessage(ticketId, user.getUserId(), message.trim());
			}
		} else {
			String subject = req.getParameter("subject");
			String priority = req.getParameter("priority");
			String message = req.getParameter("message");
			int orderId = parseIntOrZero(req.getParameter("orderId"));

			if (subject != null && !subject.trim().isEmpty()) {
				String proofPath = null;
				if (req.getContentType() != null && req.getContentType().toLowerCase().contains("multipart/form-data")) {
					Part filePart = req.getPart("proofImage");
					proofPath = UploadUtil.saveTicketProof(filePart, getServletContext());
				}
				SupportTicket ticket = new SupportTicket();
				ticket.setCustomerId(user.getUserId());
				ticket.setRaisedByRole("Customer");
				ticket.setOrderId(orderId);
				ticket.setSubject(subject.trim());
				ticket.setProofImagePath(proofPath);
				ticket.setPriority((priority != null && !priority.trim().isEmpty()) ? priority.trim() : "MEDIUM");
				ticket.setStatus("OPEN");
				supportTicketDAO.createTicket(ticket, message);
			}
		}

		resp.sendRedirect("support");
	}

	private int parseIntOrZero(String val) {
		try {
			return Integer.parseInt(val);
		} catch (NumberFormatException e) {
			return 0;
		}
	}
}
