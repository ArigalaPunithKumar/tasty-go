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
	int customerUsers = 0, partnerUsers = 0, deliveryUsers = 0;
	for (User u : users) {
		if ("RestaurantOwner".equalsIgnoreCase(u.getRole())) partnerUsers++;
		else if ("DeliveryAgent".equalsIgnoreCase(u.getRole())) deliveryUsers++;
		else if (!"Admin".equalsIgnoreCase(u.getRole())) customerUsers++;
	}
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Admin Console — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/base.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/components.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/dashboards.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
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

						<div class="table-wrap">
							<table class="data-table">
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
								<label>Cover Image URL</label>
								<input type="text" name="imagePath" class="mvc-input" placeholder="https://... (direct image URL)" value="https://www.themealdb.com/images/media/meals/xrttsx1487339558.jpg">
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
						</div>
						<div class="table-wrap">
							<table class="data-table">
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
								<p class="mvc-subtitle">Live view across all kitchens and customers with status/refund overrides.</p>
							</div>
						</div>
						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Order ID</th>
										<th>Customer &amp; Kitchen</th>
										<th>Items &amp; Total</th>
										<th>Payment</th>
										<th>Status</th>
										<th>Admin Action</th>
									</tr>
								</thead>
								<tbody>
									<% for (Order o : orders) {
										List<OrderItem> oItems = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
									%>
										<tr>
											<td><strong>#<%= o.getOrderId() %></strong></td>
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
											<td><%= HtmlUtil.esc(o.getPaymentMode()) %></td>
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
</body>
</html>
