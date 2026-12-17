<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map, com.tastygo.model.Menu, com.tastygo.model.Order, com.tastygo.model.OrderItem, com.tastygo.model.Restaurant, com.tastygo.model.SupportMessage, com.tastygo.model.SupportTicket, com.tastygo.util.HtmlUtil" %>
<%
	List<Restaurant> restaurants = (List<Restaurant>) request.getAttribute("restaurants");
	Restaurant currentRestaurant = (Restaurant) request.getAttribute("currentRestaurant");
	List<Menu> menuItems = (List<Menu>) request.getAttribute("menuItems");
	List<Order> orders = (List<Order>) request.getAttribute("orders");
	Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
	List<SupportTicket> partnerTickets = (List<SupportTicket>) request.getAttribute("partnerTickets");
	Map<Integer, List<SupportMessage>> ticketMessagesMap = (Map<Integer, List<SupportMessage>>) request.getAttribute("ticketMessagesMap");
	Integer selectedRestaurantId = (Integer) request.getAttribute("selectedRestaurantId");

	if (restaurants == null) {
		response.sendRedirect("login.jsp");
		return;
	}
	if (menuItems == null) menuItems = java.util.Collections.emptyList();
	if (orders == null) orders = java.util.Collections.emptyList();
	if (partnerTickets == null) partnerTickets = java.util.Collections.emptyList();

	String activeSection = (String) request.getAttribute("activeSection");
	if (activeSection == null || activeSection.isEmpty()) activeSection = "overview";

	double kitchenRevenue = 0.0;
	int pendingKitchenOrders = 0;
	for (Order o : orders) {
		if (!"CANCELLED".equalsIgnoreCase(o.getStatus()) && !"REFUNDED".equalsIgnoreCase(o.getStatus())) {
			kitchenRevenue += o.getTotalAmount();
		}
		if ("PLACED".equalsIgnoreCase(o.getStatus()) || "ACCEPTED".equalsIgnoreCase(o.getStatus()) || "PREPARING".equalsIgnoreCase(o.getStatus())) {
			pendingKitchenOrders++;
		}
	}
	int liveMenuCount = 0;
	for (Menu m : menuItems) {
		if (m.isAvailable()) liveMenuCount++;
	}
	int rid = selectedRestaurantId != null ? selectedRestaurantId : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Restaurant Partner Portal — TastyGo</title>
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
			<!-- Partner Dark Sidebar -->
			<aside class="portal-sidebar">
				<span class="badge badge-secondary" style="margin-bottom:8px;">RESTAURANT PARTNER</span>
				<h2 class="portal-sidebar-title"><%= currentRestaurant != null ? HtmlUtil.esc(currentRestaurant.getName()) : "Partner Kitchen" %></h2>
				<p style="font-size:0.78rem;color:var(--color-dark-text-muted);margin:0 0 12px;">
					<%= currentRestaurant != null ? HtmlUtil.esc(currentRestaurant.getCuisineType()) : "" %>
				</p>

				<form action="partner-dashboard" method="get" style="margin-bottom:8px;">
					<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
					<select name="restaurantId" class="mvc-select" style="background:var(--color-dark-card);color:#fff;border-color:var(--color-dark-border);font-size:0.84rem;" onchange="this.form.submit()">
						<% for (Restaurant r : restaurants) { %>
							<option value="<%= r.getRestaurantId() %>" <%= (rid == r.getRestaurantId()) ? "selected" : "" %>>
								<%= HtmlUtil.esc(r.getName()) %>
							</option>
						<% } %>
					</select>
				</form>

				<nav class="portal-nav-list" aria-label="Partner Navigation">
					<a href="partner-dashboard?section=overview&restaurantId=<%= rid %>" class="portal-nav-btn <%= "overview".equals(activeSection) ? "active" : "" %>">
						<span>Sales Overview</span>
					</a>
					<a href="partner-dashboard?section=orders&restaurantId=<%= rid %>" class="portal-nav-btn <%= "orders".equals(activeSection) ? "active" : "" %>">
						<span>Incoming Orders</span>
						<span class="portal-nav-count"><%= pendingKitchenOrders %></span>
					</a>
					<a href="partner-dashboard?section=menu&restaurantId=<%= rid %>" class="portal-nav-btn <%= "menu".equals(activeSection) ? "active" : "" %>">
						<span>Menu Manager</span>
						<span class="portal-nav-count"><%= menuItems.size() %></span>
					</a>
					<a href="partner-dashboard?section=tickets&restaurantId=<%= rid %>" class="portal-nav-btn <%= "tickets".equals(activeSection) ? "active" : "" %>">
						<span>Support Tickets</span>
						<span class="portal-nav-count"><%= partnerTickets.size() %></span>
					</a>
				</nav>
			</aside>

			<!-- Partner Workspace -->
			<main class="portal-main">
				<% if ("overview".equals(activeSection)) { %>
					<div class="kpi-grid">
						<div class="kpi-card">
							<div class="kpi-label">Kitchen Revenue</div>
							<div class="kpi-value">&#8377;<%= String.format("%.0f", kitchenRevenue) %></div>
							<div class="kpi-delta text-success">Synced live from orders</div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Total Kitchen Orders</div>
							<div class="kpi-value"><%= orders.size() %></div>
							<div class="kpi-delta text-primary"><%= pendingKitchenOrders %> active in kitchen</div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Kitchen Rating</div>
							<div class="kpi-value"><%= currentRestaurant != null ? currentRestaurant.getRating() : 4.5 %> &#9733;</div>
							<div class="kpi-delta text-secondary"><%= currentRestaurant != null ? currentRestaurant.getDeliveryTime() + " mins avg prep" : "" %></div>
						</div>
						<div class="kpi-card">
							<div class="kpi-label">Menu Items Live</div>
							<div class="kpi-value"><%= liveMenuCount %> / <%= menuItems.size() %></div>
							<div class="kpi-delta text-secondary">Instant availability sync</div>
						</div>
					</div>

					<div class="chart-grid">
						<div class="chart-card">
							<div class="portal-section-header">
								<div>
									<h2 class="mvc-card-title" style="margin:0;">Latest Incoming Orders</h2>
									<p class="mvc-meta">Recent kitchen tickets for <%= currentRestaurant != null ? HtmlUtil.esc(currentRestaurant.getName()) : "" %></p>
								</div>
								<a href="partner-dashboard?section=orders&restaurantId=<%= rid %>" class="mvc-btn mvc-btn-outline mvc-btn-sm">Manage Orders &rarr;</a>
							</div>
							<div style="display:flex;flex-direction:column;gap:10px;">
								<% int maxO = Math.min(4, orders.size());
								   if (maxO == 0) { %>
									<p class="mvc-meta">No orders yet for this kitchen.</p>
								<% } else { for (int i = 0; i < maxO; i++) {
									Order o = orders.get(i);
								%>
									<div style="padding:12px;border:1px solid var(--color-border);border-radius:12px;display:flex;justify-content:space-between;align-items:center;">
										<div>
											<strong>Order #<%= o.getOrderId() %></strong> &bull; &#8377;<%= String.format("%.2f", o.getTotalAmount()) %>
											<div class="mvc-meta"><%= HtmlUtil.esc(o.getCustomerName() != null ? o.getCustomerName() : "Customer #" + o.getCustomerId()) %></div>
										</div>
										<span class="mvc-pill"><%= HtmlUtil.esc(o.getStatus()) %></span>
									</div>
								<% } } %>
							</div>
						</div>

						<div class="chart-card">
							<h2 class="mvc-card-title" style="margin-bottom:12px;">Kitchen Profile</h2>
							<% if (currentRestaurant != null) { %>
								<img src="<%= HtmlUtil.esc(currentRestaurant.getImagePath()) %>" alt="" style="width:100%;height:130px;object-fit:cover;border-radius:12px;margin-bottom:12px;">
								<div style="display:grid;gap:8px;font-size:0.88rem;">
									<div><strong>Address:</strong> <%= HtmlUtil.esc(currentRestaurant.getAddress()) %></div>
									<div><strong>Cuisines:</strong> <%= HtmlUtil.esc(currentRestaurant.getCuisineType()) %></div>
									<div><strong>Status:</strong> <span class="mvc-pill mvc-badge-success"><%= currentRestaurant.isActive() ? "ONLINE" : "PAUSED" %></span></div>
								</div>
							<% } %>
						</div>
					</div>
				<% } %>

				<% if ("orders".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Incoming &amp; Active Kitchen Orders (<%= orders.size() %>)</h1>
								<p class="mvc-subtitle">Accept incoming orders, mark food preparing, and notify delivery riders when packed &amp; ready.</p>
							</div>
						</div>
						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Order ID</th>
										<th>Customer</th>
										<th>Ordered Dishes</th>
										<th>Amount</th>
										<th>Status</th>
										<th>Kitchen Actions</th>
									</tr>
								</thead>
								<tbody>
									<% for (Order o : orders) {
										String st = o.getStatus() == null ? "PLACED" : o.getStatus().toUpperCase();
										List<OrderItem> oItems = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
									%>
										<tr>
											<td><strong>#<%= o.getOrderId() %></strong></td>
											<td>
												<div style="font-weight:700;"><%= HtmlUtil.esc(o.getCustomerName() != null ? o.getCustomerName() : "Customer #" + o.getCustomerId()) %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(o.getCustomerPhone() != null ? o.getCustomerPhone() : "") %></div>
											</td>
											<td>
												<% if (oItems != null && !oItems.isEmpty()) {
													for (OrderItem oi : oItems) { %>
														<div style="margin-bottom:4px;">
															<strong><%= oi.getQuantity() %>&times; <%= HtmlUtil.esc(oi.getItemName() != null ? oi.getItemName() : "Dish #" + oi.getMenuItemId()) %></strong>
															<% if (oi.getCookingRequest() != null && !oi.getCookingRequest().isEmpty()) { %>
																<div style="font-size:0.78rem;color:#8C5205;background:rgba(244,152,36,0.16);padding:2px 7px;border-radius:6px;display:inline-block;margin-top:2px;">
																	Note: <%= HtmlUtil.esc(oi.getCookingRequest()) %>
																</div>
															<% } %>
														</div>
												<% } } else { %>
													<span class="mvc-meta">Order items</span>
												<% } %>
												<% if (o.getCookingRequests() != null && !o.getCookingRequests().isEmpty()) { %>
													<div style="margin-top:6px;padding:4px 8px;border-radius:8px;background:rgba(244,152,36,0.16);color:#8C5205;font-size:0.78rem;font-weight:600;">
														General Note: <%= HtmlUtil.esc(o.getCookingRequests()) %>
													</div>
												<% } %>
											</td>
											<td><strong>&#8377;<%= String.format("%.2f", o.getTotalAmount()) %></strong></td>
											<td><span class="mvc-pill"><%= HtmlUtil.esc(st) %></span></td>
											<td>
												<div style="display:flex;gap:6px;flex-wrap:wrap;">
													<% if ("PLACED".equals(st)) { %>
														<form action="partner-dashboard" method="post">
															<input type="hidden" name="action" value="updateOrderStatus">
															<input type="hidden" name="restaurantId" value="<%= rid %>">
															<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
															<input type="hidden" name="status" value="ACCEPTED">
															<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Accept</button>
														</form>
													<% } %>
													<% if ("PLACED".equals(st) || "ACCEPTED".equals(st)) { %>
														<form action="partner-dashboard" method="post">
															<input type="hidden" name="action" value="updateOrderStatus">
															<input type="hidden" name="restaurantId" value="<%= rid %>">
															<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
															<input type="hidden" name="status" value="PREPARING">
															<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Start Prep</button>
														</form>
													<% } %>
													<% if (!"READY".equals(st) && !"PICKED_UP".equals(st) && !"ON_THE_WAY".equals(st) && !"DELIVERED".equals(st) && !"CANCELLED".equals(st)) { %>
														<form action="partner-dashboard" method="post">
															<input type="hidden" name="action" value="updateOrderStatus">
															<input type="hidden" name="restaurantId" value="<%= rid %>">
															<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
															<input type="hidden" name="status" value="READY">
															<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm" style="background:#168A5B;">Mark Ready</button>
														</form>
													<% } %>
												</div>
											</td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("menu".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Add Dish to Menu</h1>
								<p class="mvc-subtitle">Publish a new dish with pricing, dietary mark, and custom dish image.</p>
							</div>
						</div>
						<form action="partner-dashboard" method="post" class="portal-form-grid">
							<input type="hidden" name="action" value="addMenu">
							<input type="hidden" name="restaurantId" value="<%= rid %>">
							<div class="mvc-form-group">
								<label>Dish Name *</label>
								<input type="text" name="itemName" class="mvc-input" required placeholder="e.g. Royal Mutton Biryani">
							</div>
							<div class="mvc-form-group">
								<label>Category *</label>
								<input type="text" name="category" class="mvc-input" value="Main Course" required>
							</div>
							<div class="mvc-form-group">
								<label>Price (&#8377;) *</label>
								<input type="number" step="0.01" min="1" name="price" class="mvc-input" required placeholder="249.00">
							</div>
							<div class="mvc-form-group">
								<label>Dish Image *</label>
								<select name="imagePath" class="mvc-select">
									<option value="assets/images/dish-biryani.jpg">Hyderabadi Biryani</option>
									<option value="assets/images/dish-north-indian.jpg">North Indian Curry / Naan</option>
									<option value="assets/images/dish-south-indian.jpg">Crispy Masala Dosa</option>
									<option value="assets/images/dish-pizza.jpg">Wood-Fired Pizza</option>
									<option value="assets/images/dish-burger.jpg">Gourmet Burger</option>
									<option value="assets/images/dish-asian.jpg">Asian Dim Sum &amp; Bowl</option>
									<option value="assets/images/dish-rolls.jpg">Paneer Tikka Roll</option>
									<option value="assets/images/dish-healthy.jpg">Healthy Quinoa Bowl</option>
									<option value="assets/images/dish-dessert.jpg">Chocolate Dessert</option>
									<option value="assets/images/dish-icecream.jpg">Artisanal Ice Cream / Kulfi</option>
									<option value="assets/images/dish-beverage.jpg">Craft Beverage / Coffee</option>
								</select>
							</div>
							<div class="mvc-form-group portal-form-span2">
								<label>Description</label>
								<input type="text" name="description" class="mvc-input" placeholder="Short appetizing description...">
							</div>
							<div class="mvc-form-group" style="display:flex;align-items:center;height:42px;">
								<label style="margin:0;cursor:pointer;"><input type="checkbox" name="isVeg" value="true" checked> Vegetarian Dish</label>
							</div>
							<div>
								<button type="submit" class="mvc-btn mvc-btn-primary" style="width:100%;height:42px;">+ Add Menu Item</button>
							</div>
						</form>
					</section>

					<section class="mvc-panel">
						<div class="portal-section-header">
							<h2 class="mvc-title" style="margin:0;font-size:1.35rem;">Menu Manager (<%= menuItems.size() %>)</h2>
						</div>
						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Dish</th>
										<th>Category</th>
										<th>Price</th>
										<th>Stock</th>
										<th>Delete</th>
									</tr>
								</thead>
								<tbody>
									<% for (Menu m : menuItems) { %>
										<tr>
											<td>
												<div style="display:flex;align-items:center;gap:12px;">
													<img src="<%= HtmlUtil.esc(m.getImagePath()) %>" alt="" style="width:50px;height:50px;border-radius:10px;object-fit:cover;">
													<div>
														<div style="font-weight:700;"><%= HtmlUtil.esc(m.getItemName()) %></div>
														<span class="mvc-pill <%= m.isVeg() ? "mvc-pill-veg" : "mvc-pill-nonveg" %>"><%= m.isVeg() ? "VEG" : "NON-VEG" %></span>
													</div>
												</div>
											</td>
											<td><%= HtmlUtil.esc(m.getCategory()) %></td>
											<td><strong>&#8377;<%= String.format("%.2f", m.getPrice()) %></strong></td>
											<td>
												<form action="partner-dashboard" method="post">
													<input type="hidden" name="action" value="toggleAvailability">
													<input type="hidden" name="restaurantId" value="<%= rid %>">
													<input type="hidden" name="menuItemId" value="<%= m.getMenuItemId() %>">
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="<%= m.isAvailable() ? "border-color:#168A5B;color:#116944;" : "border-color:#C93246;color:#A01E31;" %>">
														<%= m.isAvailable() ? "In Stock" : "Sold Out" %>
													</button>
												</form>
											</td>
											<td>
												<form action="partner-dashboard" method="post">
													<input type="hidden" name="action" value="deleteMenu">
													<input type="hidden" name="restaurantId" value="<%= rid %>">
													<input type="hidden" name="menuItemId" value="<%= m.getMenuItemId() %>">
													<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Delete</button>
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
								<h1 class="mvc-title" style="margin:0;">Raise Support Ticket to Admin</h1>
								<p class="mvc-subtitle">Report payout, menu, or rider pickup issues to TastyGo Support.</p>
							</div>
						</div>
						<form action="partner-dashboard" method="post" enctype="multipart/form-data" class="portal-form-grid">
							<input type="hidden" name="action" value="raiseTicket">
							<input type="hidden" name="restaurantId" value="<%= rid %>">
							<div class="mvc-form-group">
								<label>Issue Subject *</label>
								<input type="text" name="subject" class="mvc-input" required placeholder="e.g. Payout query or rider pickup issue">
							</div>
							<div class="mvc-form-group">
								<label>Priority</label>
								<select name="priority" class="mvc-select">
									<option value="MEDIUM">MEDIUM</option>
									<option value="HIGH">HIGH</option>
									<option value="LOW">LOW</option>
								</select>
							</div>
							<div class="mvc-form-group">
								<label>Complaint Proof Image (Optional)</label>
								<input type="file" name="proofImage" accept="image/*" class="mvc-input" style="padding:8px;">
							</div>
							<div class="mvc-form-group portal-form-span2">
								<label>Details *</label>
								<input type="text" name="message" class="mvc-input" required placeholder="Describe the issue for TastyGo Admin...">
							</div>
							<div>
								<button type="submit" class="mvc-btn mvc-btn-primary" style="width:100%;height:42px;">Submit Ticket to Admin</button>
							</div>
						</form>
					</section>

					<section class="mvc-panel">
						<div class="portal-section-header">
							<h2 class="mvc-title" style="margin:0;font-size:1.35rem;">Raised Support Tickets (<%= partnerTickets.size() %>)</h2>
						</div>
						<% if (partnerTickets.isEmpty()) { %>
							<p class="mvc-meta">No support tickets raised yet.</p>
						<% } else { %>
							<div style="display:flex;flex-direction:column;gap:14px;">
								<% for (SupportTicket t : partnerTickets) {
									List<SupportMessage> msgs = ticketMessagesMap != null ? ticketMessagesMap.get(t.getTicketId()) : null;
								%>
									<article class="ticket-card">
										<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;">
											<strong>#<%= t.getTicketId() %> &mdash; <%= HtmlUtil.esc(t.getSubject()) %></strong>
											<span class="mvc-pill <%= "OPEN".equalsIgnoreCase(t.getStatus()) ? "mvc-badge-danger" : "mvc-badge-success" %>"><%= HtmlUtil.esc(t.getStatus()) %></span>
										</div>
										<p class="mvc-meta" style="margin-top:4px;">Priority: <%= HtmlUtil.esc(t.getPriority()) %> &bull; <%= t.getCreatedAt() %></p>
										<% if (t.getProofImagePath() != null && !t.getProofImagePath().trim().isEmpty()) { %>
											<div style="margin-top:8px;">
												<a href="<%= HtmlUtil.esc(t.getProofImagePath()) %>" target="_blank" rel="noopener">
													<img src="<%= HtmlUtil.esc(t.getProofImagePath()) %>" alt="Complaint proof" style="max-width:200px;max-height:140px;border-radius:10px;border:1px solid var(--color-border);object-fit:cover;">
												</a>
											</div>
										<% } %>
										<% if (msgs != null && !msgs.isEmpty()) { %>
											<div class="ticket-thread">
												<% for (SupportMessage m : msgs) { %>
													<div style="font-size:0.85rem;">
														<strong><%= HtmlUtil.esc(m.getSenderName() != null ? m.getSenderName() : "User") %>:</strong>
														<span><%= HtmlUtil.esc(m.getMessage()) %></span>
													</div>
												<% } %>
											</div>
										<% } %>
									</article>
								<% } %>
							</div>
						<% } %>
					</section>
				<% } %>
			</main>
		</div>
	</div>
</body>
</html>
