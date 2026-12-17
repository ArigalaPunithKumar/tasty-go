<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map, com.tastygo.model.AdminAuditLog, com.tastygo.model.Order, com.tastygo.model.OrderItem, com.tastygo.model.Restaurant, com.tastygo.model.SupportMessage, com.tastygo.model.SupportTicket, com.tastygo.model.User, com.tastygo.util.HtmlUtil" %>
<%
	User currentAdmin = (User) session.getAttribute("user");
	List<User> users = (List<User>) request.getAttribute("users");
	List<Restaurant> restaurants = (List<Restaurant>) request.getAttribute("restaurants");
	List<Order> orders = (List<Order>) request.getAttribute("orders");
	Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
	List<SupportTicket> tickets = (List<SupportTicket>) request.getAttribute("tickets");
	Map<Integer, List<SupportMessage>> ticketMessagesMap = (Map<Integer, List<SupportMessage>>) request.getAttribute("ticketMessagesMap");
	List<AdminAuditLog> auditLogs = (List<AdminAuditLog>) request.getAttribute("auditLogs");

	if (currentAdmin == null || users == null || restaurants == null || orders == null) {
		response.sendRedirect("login.jsp");
		return;
	}
	if (tickets == null) tickets = java.util.Collections.emptyList();
	if (auditLogs == null) auditLogs = java.util.Collections.emptyList();

	String activeSection = (String) request.getAttribute("activeSection");
	if (activeSection == null || activeSection.isEmpty()) activeSection = "overview";

	String ticketFilter = request.getParameter("ticketSource");
	if (ticketFilter == null || ticketFilter.isEmpty()) ticketFilter = "ALL";

	String roleFilter = request.getParameter("roleFilter");
	if (roleFilter == null || roleFilter.isEmpty()) roleFilter = "ALL";

	int activeRestaurants = 0;
	for (Restaurant r : restaurants) {
		if (r.isActive()) activeRestaurants++;
	}
	double totalRevenue = 0.0;
	int deliveredCount = 0;
	int activeOrderCount = 0;
	for (Order o : orders) {
		if (!"CANCELLED".equalsIgnoreCase(o.getStatus()) && !"REFUNDED".equalsIgnoreCase(o.getStatus())) {
			totalRevenue += o.getTotalAmount();
		}
		if ("DELIVERED".equalsIgnoreCase(o.getStatus())) deliveredCount++;
		else if (!"CANCELLED".equalsIgnoreCase(o.getStatus()) && !"REFUNDED".equalsIgnoreCase(o.getStatus())) activeOrderCount++;
	}
	int openTickets = 0;
	int customerTickets = 0;
	int restaurantTickets = 0;
	for (SupportTicket t : tickets) {
		if (!"CLOSED".equalsIgnoreCase(t.getStatus()) && !"RESOLVED".equalsIgnoreCase(t.getStatus())) openTickets++;
		if ("RestaurantOwner".equalsIgnoreCase(t.getRaisedByRole())) restaurantTickets++;
		else customerTickets++;
	}
	int customerUsers = 0, partnerUsers = 0, deliveryUsers = 0, onlineDeliveryUsers = 0;
	int placedCount = 0, prepCount = 0, transitCount = 0, refundCancelCount = 0;
	double onlinePaidRevenue = 0.0, codRevenue = 0.0;
	java.util.List<User> riderUsers = new java.util.ArrayList<>();
	for (User u : users) {
		if ("RestaurantOwner".equalsIgnoreCase(u.getRole())) partnerUsers++;
		else if ("DeliveryAgent".equalsIgnoreCase(u.getRole())) {
			deliveryUsers++;
			if (u.isOnline()) onlineDeliveryUsers++;
			riderUsers.add(u);
		} else if (!"Admin".equalsIgnoreCase(u.getRole())) customerUsers++;
	}
	for (Order o : orders) {
		String st = o.getStatus() != null ? o.getStatus().toUpperCase() : "PLACED";
		if ("CANCELLED".equals(st) || "REFUNDED".equals(st)) {
			refundCancelCount++;
		} else {
			if ("COD".equalsIgnoreCase(o.getPaymentMode())) codRevenue += o.getTotalAmount();
			else onlinePaidRevenue += o.getTotalAmount();
			if ("PLACED".equals(st) || "ACCEPTED".equals(st)) placedCount++;
			else if ("PREPARING".equals(st) || "READY".equals(st)) prepCount++;
			else if ("PICKED_UP".equals(st) || "ON_THE_WAY".equals(st)) transitCount++;
		}
	}
	String adminNotice = (String) request.getAttribute("adminNotice");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Admin Console — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217p">
	<link rel="stylesheet" href="assets/css/base.css?v=20261217p">
	<link rel="stylesheet" href="assets/css/components.css?v=20261217p">
	<link rel="stylesheet" href="assets/css/dashboards.css?v=20261217p">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217p">
	<link rel="stylesheet" href="assets/vendor/leaflet/leaflet.css?v=20261217p">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<div class="portal-container">
		<div class="portal-shell">
			<!-- Dark Left Sidebar -->
			<aside class="portal-sidebar">
				<span class="badge badge-primary" style="margin-bottom:8px;">ADMIN CONSOLE</span>
				<h2 class="portal-sidebar-title">Platform Operations</h2>
				<p style="font-size:0.8rem;color:var(--color-dark-text-muted);margin:0;">
					Signed in as <strong style="color:#fff;"><%= HtmlUtil.esc(currentAdmin.getFullName()) %></strong>
				</p>

				<nav class="portal-nav-list" aria-label="Admin Navigation">
					<a href="admin-dashboard?section=overview" class="portal-nav-btn <%= "overview".equals(activeSection) ? "active" : "" %>">
						<span>Analytics Overview</span>
					</a>
					<a href="admin-dashboard?section=fleet" class="portal-nav-btn <%= "fleet".equals(activeSection) ? "active" : "" %>">
						<span>Live Fleet &amp; Riders</span>
						<span class="portal-nav-count"><%= onlineDeliveryUsers %>/<%= deliveryUsers %></span>
					</a>
					<a href="admin-dashboard?section=tickets" class="portal-nav-btn <%= "tickets".equals(activeSection) ? "active" : "" %>">
						<span>Support Tickets</span>
						<span class="portal-nav-count"><%= openTickets %></span>
					</a>
					<a href="admin-dashboard?section=users" class="portal-nav-btn <%= "users".equals(activeSection) ? "active" : "" %>">
						<span>Registered Users</span>
						<span class="portal-nav-count"><%= users.size() %></span>
					</a>
					<a href="admin-dashboard?section=restaurants" class="portal-nav-btn <%= "restaurants".equals(activeSection) ? "active" : "" %>">
						<span>Restaurants</span>
						<span class="portal-nav-count"><%= restaurants.size() %></span>
					</a>
					<a href="admin-dashboard?section=orders" class="portal-nav-btn <%= "orders".equals(activeSection) ? "active" : "" %>">
						<span>Orders &amp; Refunds</span>
						<span class="portal-nav-count"><%= orders.size() %></span>
					</a>
					<a href="admin-dashboard?section=audit" class="portal-nav-btn <%= "audit".equals(activeSection) ? "active" : "" %>">
						<span>Audit Log</span>
						<span class="portal-nav-count"><%= auditLogs.size() %></span>
					</a>
				</nav>

				<div style="margin-top:20px;padding-top:14px;border-top:1px solid var(--color-dark-border);font-size:0.78rem;color:var(--color-dark-text-muted);display:grid;gap:6px;">
					<div style="display:flex;justify-content:space-between;"><span>Customers</span><strong style="color:#fff;"><%= customerUsers %></strong></div>
					<div style="display:flex;justify-content:space-between;"><span>Partners</span><strong style="color:#fff;"><%= partnerUsers %></strong></div>
					<div style="display:flex;justify-content:space-between;"><span>Delivery Riders</span><strong style="color:#fff;"><%= deliveryUsers %></strong></div>
				</div>
			</aside>

			<!-- Main Admin Workspace -->
			<main class="portal-main">
				<% if (adminNotice != null) { %>
					<div class="mvc-panel" style="padding:12px 16px;border-left:4px solid #168A5B;background:#E9F7F1;color:#116944;font-weight:600;">
						<%= HtmlUtil.esc(adminNotice) %>
					</div>
				<% } %>

				<% if ("overview".equals(activeSection)) { %>
					<!-- KPI Summary Row -->
					<div class="kpi-grid">
						<div class="kpi-card">
							<div class="kpi-label">Registered Users</div>
							<div class="kpi-value"><%= users.size() %></div>
							<div class="kpi-delta text-success"><%= customerUsers %> Customers &bull; <%= partnerUsers + deliveryUsers %> Ops</div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Partner Kitchens</div>
							<div class="kpi-value"><%= restaurants.size() %></div>
							<div class="kpi-delta text-primary"><%= activeRestaurants %> live on TastyGo</div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Gross Order Volume</div>
							<div class="kpi-value">&#8377;<%= String.format("%.0f", totalRevenue) %></div>
							<div class="kpi-delta text-success"><%= orders.size() %> orders (<%= activeOrderCount %> active)</div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Support Tickets</div>
							<div class="kpi-value"><%= tickets.size() %></div>
							<div class="kpi-delta" style="color:<%= openTickets > 0 ? "#D9381E" : "#168A5B" %>;"><%= openTickets %> open (<%= restaurantTickets %> kitchen, <%= customerTickets %> user)</div>
						</div>
					</div>

					<!-- Overview Split: Dynamic Tickets Snapshot + Order Status Breakdown -->
					<div class="chart-grid">
						<div class="chart-card">
							<div class="portal-section-header">
								<div>
									<h2 class="mvc-card-title" style="margin:0;">Latest Support Tickets (Live DB)</h2>
									<p class="mvc-meta">Raised by Customers &amp; Restaurants in <code>SUPPORT_TICKET</code></p>
								</div>
								<a href="admin-dashboard?section=tickets" class="mvc-btn mvc-btn-outline mvc-btn-sm">Manage All &rarr;</a>
							</div>
							<div style="display:flex;flex-direction:column;gap:10px;">
								<% if (tickets.isEmpty()) { %>
									<p class="mvc-meta">No support tickets found in database.</p>
								<% } else {
									int snapMax = Math.min(4, tickets.size());
									for (int i = 0; i < snapMax; i++) {
										SupportTicket t = tickets.get(i);
										boolean isRest = "RestaurantOwner".equalsIgnoreCase(t.getRaisedByRole());
								%>
									<div style="padding:12px;border:1px solid var(--color-border);border-radius:12px;display:flex;justify-content:space-between;align-items:center;gap:10px;">
										<div style="min-width:0;">
											<div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap;">
												<span class="mvc-pill <%= isRest ? "mvc-badge-warn" : "mvc-badge-info" %>"><%= isRest ? "RESTAURANT" : "CUSTOMER" %></span>
												<strong style="font-size:0.9rem;">#<%= t.getTicketId() %> <%= HtmlUtil.esc(t.getSubject()) %></strong>
											</div>
											<div class="mvc-meta" style="margin-top:4px;">
												By <%= HtmlUtil.esc(t.getRaisedByName() != null ? t.getRaisedByName() : "User #" + t.getCustomerId()) %>
												<% if (t.getRestaurantName() != null) { %> (<%= HtmlUtil.esc(t.getRestaurantName()) %>)<% } %>
											</div>
										</div>
										<span class="mvc-pill <%= "OPEN".equalsIgnoreCase(t.getStatus()) ? "mvc-badge-danger" : "mvc-badge-success" %>"><%= HtmlUtil.esc(t.getStatus()) %></span>
									</div>
								<% } } %>
							</div>
						</div>

						<div class="chart-card">
							<div class="portal-section-header">
								<div>
									<h2 class="mvc-card-title" style="margin:0;">Recent Registered Users</h2>
									<p class="mvc-meta">Live directory from <code>USER_ACCOUNT</code></p>
								</div>
								<a href="admin-dashboard?section=users" class="mvc-btn mvc-btn-outline mvc-btn-sm">All Users &rarr;</a>
							</div>
							<div style="display:flex;flex-direction:column;gap:10px;">
								<% int uMax = Math.min(5, users.size());
								   for (int i = 0; i < uMax; i++) {
									   User u = users.get(i);
								%>
									<div style="padding:10px 12px;background:var(--color-bg);border-radius:12px;display:flex;justify-content:space-between;align-items:center;gap:10px;">
										<div>
											<div style="font-weight:700;font-size:0.9rem;"><%= HtmlUtil.esc(u.getFullName()) %></div>
											<div class="mvc-meta"><%= HtmlUtil.esc(u.getEmail()) %></div>
										</div>
										<span class="mvc-pill"><%= HtmlUtil.esc(u.getRole()) %></span>
									</div>
								<% } %>
							</div>
						</div>
					</div>

					<!-- Platform Analytics: Order Status Pipeline & Payment Mix -->
					<div class="chart-card">
						<div class="portal-section-header">
							<div>
								<h2 class="mvc-card-title" style="margin:0;">Order Pipeline &amp; Payment Mix</h2>
								<p class="mvc-meta">Live breakdown across <%= orders.size() %> platform orders &bull; Online: &#8377;<%= String.format("%.0f", onlinePaidRevenue) %> &bull; COD: &#8377;<%= String.format("%.0f", codRevenue) %></p>
							</div>
							<a href="admin-dashboard?section=fleet" class="mvc-btn mvc-btn-primary mvc-btn-sm">Open Live Fleet Map &rarr;</a>
						</div>
						<%
							int totalOrdSafe = Math.max(1, orders.size());
							int pctPlaced = (int) Math.round(placedCount * 100.0 / totalOrdSafe);
							int pctPrep = (int) Math.round(prepCount * 100.0 / totalOrdSafe);
							int pctTransit = (int) Math.round(transitCount * 100.0 / totalOrdSafe);
							int pctDone = (int) Math.round(deliveredCount * 100.0 / totalOrdSafe);
							int pctRefund = (int) Math.round(refundCancelCount * 100.0 / totalOrdSafe);
						%>
						<div class="tg-bar-list">
							<div class="tg-bar-row"><strong>Placed</strong><div class="tg-bar-track"><div class="tg-bar-fill" style="width:<%= pctPlaced %>%;background:#F47A20;"></div></div><span><%= placedCount %></span></div>
							<div class="tg-bar-row"><strong>Kitchen Prep</strong><div class="tg-bar-track"><div class="tg-bar-fill" style="width:<%= pctPrep %>%;background:#D9381E;"></div></div><span><%= prepCount %></span></div>
							<div class="tg-bar-row"><strong>On The Way</strong><div class="tg-bar-track"><div class="tg-bar-fill" style="width:<%= pctTransit %>%;background:#2563EB;"></div></div><span><%= transitCount %></span></div>
							<div class="tg-bar-row"><strong>Delivered</strong><div class="tg-bar-track"><div class="tg-bar-fill" style="width:<%= pctDone %>%;background:#168A5B;"></div></div><span><%= deliveredCount %></span></div>
							<div class="tg-bar-row"><strong>Cancelled</strong><div class="tg-bar-track"><div class="tg-bar-fill" style="width:<%= pctRefund %>%;background:#7C6E66;"></div></div><span><%= refundCancelCount %></span></div>
						</div>
					</div>
				<% } %>

				<% if ("fleet".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Live Fleet &amp; Delivery Partners (<%= onlineDeliveryUsers %> Online)</h1>
								<p class="mvc-subtitle">Real-time rider GPS coordinates, active dropoff destinations, and fleet duty controls.</p>
							</div>
							<a href="admin-dashboard?section=fleet" class="mvc-btn mvc-btn-outline mvc-btn-sm">Refresh Fleet Map</a>
						</div>
						<div id="admin-fleet-map" class="tg-fleet-map" style="margin-bottom:16px;"></div>
						<div id="admin-fleet-empty" class="mvc-meta" hidden style="margin-bottom:12px;">No rider or active delivery GPS coordinates recorded yet.</div>

						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Rider</th>
										<th>Hub &amp; Contact</th>
										<th>Live GPS</th>
										<th>Deliveries &amp; COD</th>
										<th>Duty</th>
										<th>Control</th>
									</tr>
								</thead>
								<tbody>
									<% for (User r : riderUsers) {
										int rActive = 0, rDone = 0;
										double rCod = 0.0;
										for (Order o : orders) {
											if (o.getDeliveryAgentId() != null && o.getDeliveryAgentId().intValue() == r.getUserId()) {
												if ("DELIVERED".equalsIgnoreCase(o.getStatus())) {
													rDone++;
													if ("COD".equalsIgnoreCase(o.getPaymentMode())) rCod += o.getTotalAmount();
												} else if (!"CANCELLED".equalsIgnoreCase(o.getStatus()) && !"REFUNDED".equalsIgnoreCase(o.getStatus())) {
													rActive++;
												}
											}
										}
									%>
										<tr>
											<td>
												<strong><%= HtmlUtil.esc(r.getFullName()) %></strong>
												<div class="mvc-meta">#<%= r.getUserId() %> &bull; <%= HtmlUtil.esc(r.getEmail()) %></div>
											</td>
											<td>
												<div><%= HtmlUtil.esc(r.getPhone() != null ? r.getPhone() : "N/A") %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(r.getAddress() != null ? r.getAddress() : "Bengaluru") %></div>
											</td>
											<td>
												<% if (r.getCurrentLat() != null && r.getCurrentLng() != null) { %>
													<span class="mvc-pill mvc-badge-success"><%= String.format(java.util.Locale.US, "%.4f, %.4f", r.getCurrentLat(), r.getCurrentLng()) %></span>
												<% } else { %>
													<span class="mvc-meta">No GPS ping yet</span>
												<% } %>
											</td>
											<td>
												<div><%= rActive %> active &bull; <%= rDone %> delivered</div>
												<div class="mvc-meta">COD Held: &#8377;<%= String.format("%.0f", rCod) %></div>
											</td>
											<td><span class="mvc-pill <%= r.isOnline() ? "mvc-badge-success" : "mvc-badge-danger" %>"><%= r.isOnline() ? "ONLINE" : "OFFLINE" %></span></td>
											<td>
												<form action="admin-dashboard" method="post">
													<input type="hidden" name="action" value="toggleRiderDuty">
													<input type="hidden" name="section" value="fleet">
													<input type="hidden" name="riderId" value="<%= r.getUserId() %>">
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm"><%= r.isOnline() ? "Set Offline" : "Set Online" %></button>
												</form>
											</td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("tickets".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Support Tickets (Restaurants &amp; Customers)</h1>
								<p class="mvc-subtitle">Review and respond to support tickets from customers and restaurant partners.</p>
							</div>
							<div style="display:flex;gap:8px;flex-wrap:wrap;">
								<a href="admin-dashboard?section=tickets&ticketSource=ALL" class="mvc-btn <%= "ALL".equalsIgnoreCase(ticketFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">All (<%= tickets.size() %>)</a>
								<a href="admin-dashboard?section=tickets&ticketSource=Customer" class="mvc-btn <%= "Customer".equalsIgnoreCase(ticketFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">Customer (<%= customerTickets %>)</a>
								<a href="admin-dashboard?section=tickets&ticketSource=RestaurantOwner" class="mvc-btn <%= "RestaurantOwner".equalsIgnoreCase(ticketFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">Restaurant (<%= restaurantTickets %>)</a>
							</div>
						</div>

						<% if (tickets.isEmpty()) { %>
							<p class="mvc-meta">No support tickets at the moment.</p>
						<% } else { %>
							<div style="display:flex;flex-direction:column;gap:14px;">
								<% for (SupportTicket t : tickets) {
									boolean isRest = "RestaurantOwner".equalsIgnoreCase(t.getRaisedByRole());
									if ("Customer".equalsIgnoreCase(ticketFilter) && isRest) continue;
									if ("RestaurantOwner".equalsIgnoreCase(ticketFilter) && !isRest) continue;
									List<SupportMessage> msgs = ticketMessagesMap != null ? ticketMessagesMap.get(t.getTicketId()) : null;
								%>
									<article class="ticket-card">
										<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:6px;">
											<div>
												<span class="mvc-pill <%= isRest ? "mvc-badge-warn" : "mvc-badge-info" %>"><%= isRest ? "RESTAURANT" : "CUSTOMER" %></span>
												<strong style="margin-left:8px;font-size:1.02rem;">#<%= t.getTicketId() %> &mdash; <%= HtmlUtil.esc(t.getSubject()) %></strong>
											</div>
											<div style="display:flex;gap:6px;align-items:center;">
												<span class="mvc-pill <%= "HIGH".equalsIgnoreCase(t.getPriority()) ? "mvc-badge-danger" : "" %>"><%= HtmlUtil.esc(t.getPriority()) %></span>
												<span class="mvc-pill <%= "OPEN".equalsIgnoreCase(t.getStatus()) ? "mvc-badge-danger" : "IN_PROGRESS".equalsIgnoreCase(t.getStatus()) ? "mvc-badge-warn" : "mvc-badge-success" %>"><%= HtmlUtil.esc(t.getStatus()) %></span>
											</div>
										</div>
										<p class="mvc-meta">
											Raised by: <strong><%= HtmlUtil.esc(t.getRaisedByName() != null ? t.getRaisedByName() : "User #" + t.getCustomerId()) %></strong>
											<% if (t.getRestaurantName() != null) { %> &bull; Kitchen: <strong><%= HtmlUtil.esc(t.getRestaurantName()) %></strong><% } %>
											<% if (t.getOrderId() > 0) { %> &bull; Order #<%= t.getOrderId() %><% } %>
											&bull; Created: <%= t.getCreatedAt() %>
										</p>
										<% if (t.getProofImagePath() != null && !t.getProofImagePath().trim().isEmpty()) { %>
											<div style="margin:8px 0;">
												<div class="mvc-meta" style="font-weight:600;margin-bottom:4px;">Complaint Proof Image:</div>
												<a href="<%= HtmlUtil.esc(t.getProofImagePath()) %>" target="_blank" rel="noopener">
													<img src="<%= HtmlUtil.esc(t.getProofImagePath()) %>" alt="Complaint proof" style="max-width:260px;max-height:170px;border-radius:12px;border:1px solid var(--color-border);object-fit:cover;">
												</a>
											</div>
										<% } %>

										<% if (msgs != null && !msgs.isEmpty()) { %>
											<div class="ticket-thread">
												<% for (SupportMessage m : msgs) { %>
													<div style="font-size:0.86rem;">
														<strong><%= HtmlUtil.esc(m.getSenderName() != null ? m.getSenderName() : "User") %> (<%= HtmlUtil.esc(m.getSenderRole()) %>):</strong>
														<span><%= HtmlUtil.esc(m.getMessage()) %></span>
													</div>
												<% } %>
											</div>
										<% } %>

										<form action="admin-dashboard" method="post" style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin-top:10px;">
											<input type="hidden" name="action" value="updateTicket">
											<input type="hidden" name="section" value="tickets">
											<input type="hidden" name="ticketId" value="<%= t.getTicketId() %>">
											<input type="text" name="reply" class="mvc-input" style="flex:1 1 260px;" placeholder="Write official reply...">
											<select name="status" class="mvc-select" style="max-width:160px;">
												<option value="OPEN" <%= "OPEN".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>OPEN</option>
												<option value="IN_PROGRESS" <%= "IN_PROGRESS".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>IN_PROGRESS</option>
												<option value="RESOLVED" <%= "RESOLVED".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>RESOLVED</option>
												<option value="CLOSED" <%= "CLOSED".equalsIgnoreCase(t.getStatus()) ? "selected" : "" %>>CLOSED</option>
											</select>
											<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Save &amp; Reply</button>
										</form>
									</article>
								<% } %>
							</div>
						<% } %>
					</section>
				<% } %>

				<% if ("users".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Registered Users Directory</h1>
								<p class="mvc-subtitle">All customer, restaurant owner, delivery rider, and admin accounts from <code>USER_ACCOUNT</code>.</p>
							</div>
							<div style="display:flex;gap:8px;flex-wrap:wrap;">
								<a href="admin-dashboard?section=users&roleFilter=ALL" class="mvc-btn <%= "ALL".equalsIgnoreCase(roleFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">All (<%= users.size() %>)</a>
								<a href="admin-dashboard?section=users&roleFilter=Customer" class="mvc-btn <%= "Customer".equalsIgnoreCase(roleFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">Customers (<%= customerUsers %>)</a>
								<a href="admin-dashboard?section=users&roleFilter=RestaurantOwner" class="mvc-btn <%= "RestaurantOwner".equalsIgnoreCase(roleFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">Partners (<%= partnerUsers %>)</a>
								<a href="admin-dashboard?section=users&roleFilter=DeliveryAgent" class="mvc-btn <%= "DeliveryAgent".equalsIgnoreCase(roleFilter) ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm">Riders (<%= deliveryUsers %>)</a>
							</div>
						</div>

						<div class="tg-portal-toolbar">
							<input type="search" class="mvc-input tg-table-search" data-target-table="#admin-users-table" placeholder="Search users by name, email, phone..." style="max-width:340px;">
						</div>

						<div class="table-wrap">
							<table id="admin-users-table" class="data-table">
								<thead>
									<tr>
										<th>ID</th>
										<th>User Details</th>
										<th>Phone &amp; Address</th>
										<th>Points / Pref</th>
										<th>Role</th>
										<th>Manage Role</th>
									</tr>
								</thead>
								<tbody>
									<% for (User u : users) {
										if (!"ALL".equalsIgnoreCase(roleFilter) && !roleFilter.equalsIgnoreCase(u.getRole())) continue;
									%>
										<tr>
											<td><strong>#<%= u.getUserId() %></strong></td>
											<td>
												<div style="font-weight:700;"><%= HtmlUtil.esc(u.getFullName()) %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(u.getEmail()) %></div>
											</td>
											<td>
												<div><%= HtmlUtil.esc(u.getPhone() != null ? u.getPhone() : "N/A") %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(u.getAddress() != null ? u.getAddress() : "N/A") %></div>
											</td>
											<td>
												<div><%= u.getLoyaltyPoints() %> pts</div>
												<div class="mvc-meta"><%= u.isVegOnly() ? "Pure Veg" : "All Food" %></div>
											</td>
											<td><span class="mvc-pill"><%= HtmlUtil.esc(u.getRole()) %></span></td>
											<td>
												<% if (u.getUserId() != currentAdmin.getUserId()) { %>
													<form action="admin-dashboard" method="post" style="display:flex;gap:6px;align-items:center;">
														<input type="hidden" name="action" value="updateUserRole">
														<input type="hidden" name="section" value="users">
														<input type="hidden" name="userId" value="<%= u.getUserId() %>">
														<select name="role" class="mvc-select" style="max-width:150px;padding:6px 8px;">
															<option value="Customer" <%= "Customer".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>Customer</option>
															<option value="RestaurantOwner" <%= "RestaurantOwner".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>RestaurantOwner</option>
															<option value="DeliveryAgent" <%= "DeliveryAgent".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>DeliveryAgent</option>
															<option value="Admin" <%= "Admin".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>Admin</option>
														</select>
														<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Save</button>
													</form>
												<% } else { %>
													<span class="mvc-meta">Current Admin</span>
												<% } %>
											</td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("restaurants".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Onboard New Restaurant</h1>
								<p class="mvc-subtitle">Add a kitchen partner with cover image path directly into <code>RESTAURANT</code>.</p>
							</div>
						</div>
						<form action="admin-dashboard" method="post" class="portal-form-grid">
							<input type="hidden" name="action" value="addRestaurant">
							<input type="hidden" name="section" value="restaurants">
							<div class="mvc-form-group">
								<label>Restaurant Name *</label>
								<input type="text" name="name" class="mvc-input" required placeholder="e.g. Coastal Curry House">
							</div>
							<div class="mvc-form-group">
								<label>Cuisine Type *</label>
								<input type="text" name="cuisineType" class="mvc-input" required value="Indian, Seafood">
							</div>
							<div class="mvc-form-group">
								<label>Address *</label>
								<input type="text" name="address" class="mvc-input" required value="Indiranagar, Bengaluru">
							</div>
							<div class="mvc-form-group">
								<label>Delivery Time (mins)</label>
								<input type="number" name="deliveryTime" class="mvc-input" value="28" min="10">
							</div>
							<div class="mvc-form-group">
								<label>Cover Image URL (leave blank to auto-match cuisine)</label>
								<input type="text" name="imagePath" class="mvc-input" placeholder="Leave blank for automatic cuisine image or paste https://...">
							</div>
							<div>
								<button type="submit" class="mvc-btn mvc-btn-primary" style="width:100%;height:42px;">+ Add Restaurant</button>
							</div>
						</form>
					</section>

					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h2 class="mvc-title" style="margin:0;font-size:1.35rem;">Partner Kitchens (<%= restaurants.size() %>)</h2>
								<p class="mvc-subtitle">Full-width directory with live cover image preview, path editor, and approval status.</p>
							</div>
							<form action="admin-dashboard" method="post">
								<input type="hidden" name="action" value="syncCatalogImages">
								<input type="hidden" name="section" value="restaurants">
								<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Auto-Match Cuisine Images</button>
							</form>
						</div>
						<div class="tg-portal-toolbar">
							<input type="search" class="mvc-input tg-table-search" data-target-table="#admin-restaurants-table" placeholder="Filter kitchens by name or cuisine..." style="max-width:340px;">
						</div>
						<div class="table-wrap">
							<table id="admin-restaurants-table" class="data-table">
								<thead>
									<tr>
										<th style="width:72px;">Preview</th>
										<th>Kitchen Details</th>
										<th>Image Path (DB)</th>
										<th style="width:100px;">Status</th>
										<th style="width:120px;">Action</th>
									</tr>
								</thead>
								<tbody>
									<% for (Restaurant r : restaurants) {
										String img = (r.getImagePath() != null && !r.getImagePath().isEmpty()) ? r.getImagePath() : "assets/images/dish-biryani.jpg";
									%>
										<tr>
											<td><img src="<%= HtmlUtil.esc(img) %>" alt="" style="width:54px;height:54px;border-radius:12px;object-fit:cover;"></td>
											<td>
												<strong style="font-size:0.96rem;">#<%= r.getRestaurantId() %> <%= HtmlUtil.esc(r.getName()) %></strong>
												<div class="mvc-meta" style="margin-top:2px;"><%= HtmlUtil.esc(r.getCuisineType()) %> &bull; &#9733; <%= r.getRating() %> &bull; <%= r.getDeliveryTime() %> mins</div>
												<div class="mvc-meta"><%= HtmlUtil.esc(r.getAddress()) %></div>
											</td>
											<td>
												<form action="admin-dashboard" method="post" style="display:flex;gap:8px;align-items:center;">
													<input type="hidden" name="action" value="updateRestaurantImage">
													<input type="hidden" name="section" value="restaurants">
													<input type="hidden" name="restaurantId" value="<%= r.getRestaurantId() %>">
													<input type="text" name="imagePath" class="mvc-input tg-admin-img-input" value="<%= HtmlUtil.esc(img) %>">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Save</button>
												</form>
											</td>
											<td><span class="mvc-pill <%= r.isActive() ? "mvc-badge-success" : "mvc-badge-danger" %>"><%= r.isActive() ? "LIVE" : "PAUSED" %></span></td>
											<td>
												<form action="admin-dashboard" method="post">
													<input type="hidden" name="action" value="toggleRestaurant">
													<input type="hidden" name="section" value="restaurants">
													<input type="hidden" name="restaurantId" value="<%= r.getRestaurantId() %>">
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm"><%= r.isActive() ? "Suspend" : "Approve" %></button>
												</form>
											</td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("orders".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Platform Orders &amp; Refund Control (<%= orders.size() %>)</h1>
								<p class="mvc-subtitle">Live view across all kitchens and customers with rider dispatch &amp; status/refund overrides.</p>
							</div>
							<input type="search" class="mvc-input tg-table-search" data-target-table="#admin-orders-table" placeholder="Search order ID, customer, kitchen..." style="max-width:300px;">
						</div>
						<div class="table-wrap">
							<table id="admin-orders-table" class="data-table">
								<thead>
									<tr>
										<th>Order ID</th>
										<th>Customer &amp; Kitchen</th>
										<th>Items &amp; Total</th>
										<th>Dispatch Rider</th>
										<th>Status</th>
										<th>Admin Action</th>
									</tr>
								</thead>
								<tbody>
									<% for (Order o : orders) {
										List<OrderItem> oItems = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
									%>
										<tr>
											<td>
												<strong>#<%= o.getOrderId() %></strong>
												<div class="mvc-meta"><%= HtmlUtil.esc(o.getPaymentMode()) %></div>
											</td>
											<td>
												<div style="font-weight:700;"><%= HtmlUtil.esc(o.getCustomerName() != null ? o.getCustomerName() : "Customer #" + o.getCustomerId()) %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(o.getRestaurantName() != null ? o.getRestaurantName() : "Kitchen #" + o.getRestaurantId()) %></div>
											</td>
											<td>
												<strong>&#8377;<%= String.format("%.2f", o.getTotalAmount()) %></strong>
												<% if (oItems != null && !oItems.isEmpty()) { %>
													<div class="mvc-meta"><%= oItems.size() %> dish(es)</div>
												<% } %>
											</td>
											<td>
												<form action="admin-dashboard" method="post" style="display:flex;gap:6px;align-items:center;">
													<input type="hidden" name="action" value="assignOrderAgent">
													<input type="hidden" name="section" value="orders">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<select name="deliveryAgentId" class="mvc-select" style="max-width:155px;padding:6px 8px;">
														<option value="0">Unassigned</option>
														<% for (User r : riderUsers) { %>
															<option value="<%= r.getUserId() %>" <%= (o.getDeliveryAgentId() != null && o.getDeliveryAgentId().intValue() == r.getUserId()) ? "selected" : "" %>>
																<%= HtmlUtil.esc(r.getFullName()) %> <%= r.isOnline() ? "" : "(Off)" %>
															</option>
														<% } %>
													</select>
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Assign</button>
												</form>
											</td>
											<td><span class="mvc-pill"><%= HtmlUtil.esc(o.getStatus()) %></span></td>
											<td>
												<form action="admin-dashboard" method="post" style="display:flex;gap:6px;align-items:center;">
													<input type="hidden" name="action" value="updateOrderStatus">
													<input type="hidden" name="section" value="orders">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<select name="status" class="mvc-select" style="max-width:140px;padding:6px 8px;">
														<option value="PLACED" <%= "PLACED".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>PLACED</option>
														<option value="PREPARING" <%= "PREPARING".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>PREPARING</option>
														<option value="READY" <%= "READY".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>READY</option>
														<option value="ON_THE_WAY" <%= "ON_THE_WAY".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>ON_THE_WAY</option>
														<option value="DELIVERED" <%= "DELIVERED".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>DELIVERED</option>
														<option value="REFUNDED" <%= "REFUNDED".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>REFUNDED</option>
														<option value="CANCELLED" <%= "CANCELLED".equalsIgnoreCase(o.getStatus()) ? "selected" : "" %>>CANCELLED</option>
													</select>
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Update</button>
												</form>
											</td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("audit".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Admin Audit Log</h1>
								<p class="mvc-subtitle">Every administrative operation recorded in <code>ADMIN_AUDIT_LOG</code>.</p>
							</div>
						</div>
						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Log ID</th>
										<th>Actor</th>
										<th>Action</th>
										<th>Entity</th>
										<th>Details</th>
										<th>Timestamp</th>
									</tr>
								</thead>
								<tbody>
									<% for (AdminAuditLog log : auditLogs) { %>
										<tr>
											<td>#<%= log.getLogId() %></td>
											<td><%= HtmlUtil.esc(log.getActorName() != null ? log.getActorName() : "User #" + log.getActorUserId()) %></td>
											<td><span class="mvc-pill mvc-badge-info"><%= HtmlUtil.esc(log.getAction()) %></span></td>
											<td><%= HtmlUtil.esc(log.getEntityType()) %><%= log.getEntityId() > 0 ? " #" + log.getEntityId() : "" %></td>
											<td><code><%= HtmlUtil.esc(log.getDetails()) %></code></td>
											<td class="mvc-meta"><%= log.getCreatedAt() %></td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>
			</main>
		</div>
	</div>

	<script defer src="assets/vendor/leaflet/leaflet.js?v=20261217p"></script>
	<script>
	document.addEventListener('DOMContentLoaded', function () {
		// Table instant search filters
		Array.prototype.forEach.call(document.querySelectorAll('.tg-table-search'), function (inp) {
			inp.addEventListener('input', function () {
				var q = (inp.value || '').trim().toLowerCase();
				var tbl = document.querySelector(inp.getAttribute('data-target-table'));
				if (!tbl) return;
				Array.prototype.forEach.call(tbl.querySelectorAll('tbody tr'), function (tr) {
					var text = (tr.textContent || '').toLowerCase();
					tr.style.display = (!q || text.indexOf(q) !== -1) ? '' : 'none';
				});
			});
		});

		// Admin Live Fleet Map
		var mapEl = document.getElementById('admin-fleet-map');
		if (mapEl && typeof window.L !== 'undefined') {
			var riders = [
				<% boolean firstR = true;
				for (User r : riderUsers) {
					if (r.getCurrentLat() != null && r.getCurrentLng() != null) {
						if (!firstR) out.print(",");
						firstR = false; %>
				{ name: "<%= HtmlUtil.esc(r.getFullName()).replace("\"", "\\\"") %>", lat: <%= r.getCurrentLat() %>, lng: <%= r.getCurrentLng() %>, online: <%= r.isOnline() %> }
				<% } } %>
			];
			var activeDrops = [
				<% boolean firstD = true;
				for (Order o : orders) {
					String st = o.getStatus() != null ? o.getStatus().toUpperCase() : "";
					if (!"DELIVERED".equals(st) && !"CANCELLED".equals(st) && !"REFUNDED".equals(st)
						&& o.getCustomerLat() != null && o.getCustomerLng() != null) {
						if (!firstD) out.print(",");
						firstD = false; %>
				{ id: <%= o.getOrderId() %>, lat: <%= o.getCustomerLat() %>, lng: <%= o.getCustomerLng() %>, status: "<%= HtmlUtil.esc(st) %>" }
				<% } } %>
			];
			var fleetMap = window.L.map(mapEl).setView([12.9716, 77.5946], 12);
			window.L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
				maxZoom: 19,
				attribution: '&copy; OpenStreetMap'
			}).addTo(fleetMap);
			var pts = [];
			riders.forEach(function (r) {
				pts.push([r.lat, r.lng]);
				var rBadge = window.L.divIcon({
					className: 'tg-fleet-bike-icon',
					iconSize: [110, 32],
					iconAnchor: [55, 16],
					html: '<div style="display:inline-flex;align-items:center;gap:5px;background:#231A16;color:#fff;border:2px solid #F9D65C;border-radius:999px;padding:3px 9px;font-size:11px;font-weight:700;white-space:nowrap;box-shadow:0 4px 12px rgba(0,0,0,0.28);">'
						+ '<span style="width:8px;height:8px;border-radius:50%;background:' + (r.online ? '#168A5B' : '#D9381E') + ';"></span>'
						+ r.name.split(' ')[0] + ' (Bike)</div>'
				});
				window.L.marker([r.lat, r.lng], { icon: rBadge }).addTo(fleetMap)
					.bindPopup('<strong>Rider: ' + r.name + '</strong><br>' + (r.online ? 'ONLINE' : 'OFFLINE'));
			});
			activeDrops.forEach(function (d) {
				pts.push([d.lat, d.lng]);
				var cBadge = window.L.divIcon({
					className: 'tg-fleet-drop-icon',
					iconSize: [110, 26],
					iconAnchor: [55, 13],
					html: '<div style="background:#168A5B;color:#fff;border:2px solid #fff;border-radius:999px;padding:3px 9px;font-size:11px;font-weight:700;white-space:nowrap;box-shadow:0 4px 12px rgba(22,138,91,0.3);">Order #' + d.id + '</div>'
				});
				window.L.marker([d.lat, d.lng], { icon: cBadge })
					.addTo(fleetMap).bindPopup('<strong>Order #' + d.id + '</strong> (' + d.status + ')');
			});
			if (pts.length === 1) {
				fleetMap.setView(pts[0], 14);
			} else if (pts.length > 1) {
				fleetMap.fitBounds(window.L.latLngBounds(pts), { paddingTopLeft: [52, 40], paddingBottomRight: [52, 52], maxZoom: 15 });
			} else {
				var emptyEl = document.getElementById('admin-fleet-empty');
				if (emptyEl) emptyEl.hidden = false;
			}
		}
	});
	</script>
</body>
</html>
