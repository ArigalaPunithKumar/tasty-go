package com.tastygo.controllers;

import java.io.IOException;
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
import com.tastygo.util.RoleGuardUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/orders")
public class OrderHistoryServlet extends HttpServlet {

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
		if (RoleGuardUtil.redirectIfOperationalRole(req, resp)) {
			return;
		}
		HttpSession session = req.getSession(false);
		User user = (session != null) ? (User) session.getAttribute("user") : null;
		if (user == null) {
			req.getSession(true).setAttribute("redirectAfterLogin", "orders");
			resp.sendRedirect("login.jsp");
			return;
		}

		List<Order> orders = orderDAO.getAllOrdersByUser(user.getUserId());
		Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
		for (Order order : orders) {
			orderItemsMap.put(order.getOrderId(), orderItemDAO.getOrderItems(order.getOrderId()));
		}
		Order primaryActive = null;
		for (Order o : orders) {
			String st = o.getStatus() == null ? "" : o.getStatus().toUpperCase();
			if (!"DELIVERED".equals(st) && !"CANCELLED".equals(st) && !"REFUNDED".equals(st)) {
				primaryActive = o;
				break;
			}
		}
		User activeRider = (primaryActive != null && primaryActive.getDeliveryAgentId() != null && primaryActive.getDeliveryAgentId() > 0)
				? userDAO.getUser(primaryActive.getDeliveryAgentId())
				: userDAO.getActiveDeliveryAgent();

		req.setAttribute("orders", orders);
		req.setAttribute("orderItemsMap", orderItemsMap);
		req.setAttribute("activeRider", activeRider);
		req.getRequestDispatcher("orders.jsp").forward(req, resp);
	}
}
