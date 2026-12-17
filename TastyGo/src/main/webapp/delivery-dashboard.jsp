<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.List, java.util.Map, java.util.regex.Matcher, java.util.regex.Pattern, com.tastygo.model.Order, com.tastygo.model.OrderItem, com.tastygo.model.User, com.tastygo.util.HtmlUtil" %>
<%
	User rider = (User) session.getAttribute("user");
	List<Order> orders = (List<Order>) request.getAttribute("orders");
	Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
	if (rider == null || orders == null) {
		response.sendRedirect("login.jsp");
		return;
	}
	boolean riderOnline = Boolean.TRUE.equals(request.getAttribute("riderOnline"));
	String activeSection = (String) request.getAttribute("activeSection");
	if (activeSection == null || activeSection.isEmpty()) activeSection = "active";

	List<Order> pickupAndActive = new ArrayList<>();
	List<Order> kitchenWaiting = new ArrayList<>();
	List<Order> allActiveOrders = new ArrayList<>();
	List<Order> completedDeliveries = new ArrayList<>();
	double codCollected = 0.0;
	for (Order o : orders) {
		String st = o.getStatus() == null ? "" : o.getStatus().toUpperCase();
		if ("DELIVERED".equals(st)) {
			completedDeliveries.add(o);
			if ("COD".equalsIgnoreCase(o.getPaymentMode())) {
				codCollected += o.getTotalAmount();
			}
		} else if ("READY".equals(st) || "PICKED_UP".equals(st) || "ON_THE_WAY".equals(st)) {
			pickupAndActive.add(o);
		} else if ("PLACED".equals(st) || "ACCEPTED".equals(st) || "PREPARING".equals(st)) {
			kitchenWaiting.add(o);
		}
	}
	allActiveOrders.addAll(pickupAndActive);
	allActiveOrders.addAll(kitchenWaiting);
	double totalPayoutEarned = completedDeliveries.size() * 45.0;
	Pattern gpsPattern = Pattern.compile("GPS:\\s*([0-9.-]+),\\s*([0-9.-]+)");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Delivery Partner Portal — TastyGo</title>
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
			<!-- Rider Sidebar -->
			<aside class="portal-sidebar">
				<span class="badge badge-success" style="margin-bottom:8px;">DELIVERY PARTNER</span>
				<h2 class="portal-sidebar-title"><%= HtmlUtil.esc(rider.getFullName()) %></h2>
				<p style="font-size:0.8rem;color:var(--color-dark-text-muted);margin:0 0 12px;">
					ID: TG-RDR-<%= rider.getUserId() %> &bull; <%= HtmlUtil.esc(rider.getPhone() != null ? rider.getPhone() : "") %><br>
					Hub: <%= HtmlUtil.esc(rider.getAddress() != null && !rider.getAddress().isEmpty() ? rider.getAddress() : "Not set") %>
				</p>

				<!-- Live Rider GPS Sharing Box -->
				<div style="padding:10px 12px;border-radius:12px;background:var(--color-dark-card);margin-bottom:10px;">
					<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;">
						<span style="font-size:0.8rem;font-weight:700;color:#fff;">Live Rider GPS</span>
						<button type="button" id="rider-share-gps-btn" class="mvc-btn mvc-btn-primary mvc-btn-sm" style="padding:5px 10px;font-size:0.75rem;">
							Share Location
						</button>
					</div>
					<div id="rider-gps-status" style="font-size:0.74rem;color:var(--color-dark-text-muted);margin-top:6px;">
						<% if (rider.getCurrentLat() != null && rider.getCurrentLng() != null) { %>
							GPS Active: <%= String.format(java.util.Locale.US, "%.4f, %.4f", rider.getCurrentLat(), rider.getCurrentLng()) %>
						<% } else { %>
							Click Share Location to allow GPS permissions for live tracking
						<% } %>
					</div>
				</div>

				<!-- Online / Offline Duty Toggle persisted to TastyGoDB -->
				<form action="delivery-dashboard" method="post" style="padding:12px;border-radius:12px;background:var(--color-dark-card);display:flex;align-items:center;justify-content:space-between;gap:10px;">
					<input type="hidden" name="action" value="toggleDuty">
					<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
					<div>
						<div style="font-size:0.86rem;font-weight:700;color:#fff;"><%= riderOnline ? "Online &amp; Active" : "Offline / Break" %></div>
						<div style="font-size:0.74rem;color:var(--color-dark-text-muted);"><%= riderOnline ? "Available for orders" : "Hidden from checkout" %></div>
					</div>
					<button type="submit" class="mvc-btn mvc-btn-sm <%= riderOnline ? "mvc-btn-primary" : "mvc-btn-outline" %>"
						style="<%= riderOnline ? "background:#168A5B;" : "color:#fff;border-color:#5A4B45;background:transparent;" %>">
						<%= riderOnline ? "ON" : "OFF" %>
					</button>
				</form>

				<nav class="portal-nav-list" aria-label="Delivery Navigation">
					<a href="delivery-dashboard?section=active" class="portal-nav-btn <%= "active".equals(activeSection) ? "active" : "" %>">
						<span>All Active Orders &amp; Chats</span>
						<span class="portal-nav-count"><%= allActiveOrders.size() %></span>
					</a>
					<a href="delivery-dashboard?section=available" class="portal-nav-btn <%= "available".equals(activeSection) ? "active" : "" %>">
						<span>Kitchen Preparing Queue</span>
						<span class="portal-nav-count"><%= kitchenWaiting.size() %></span>
					</a>
					<a href="delivery-dashboard?section=history" class="portal-nav-btn <%= "history".equals(activeSection) ? "active" : "" %>">
						<span>Completed Trips</span>
						<span class="portal-nav-count"><%= completedDeliveries.size() %></span>
					</a>
					<a href="delivery-dashboard?section=earnings" class="portal-nav-btn <%= "earnings".equals(activeSection) ? "active" : "" %>">
						<span>Earnings &amp; COD</span>
					</a>
					<a href="delivery-dashboard?section=profile" class="portal-nav-btn <%= "profile".equals(activeSection) ? "active" : "" %>">
						<span>My Profile</span>
					</a>
				</nav>
			</aside>

			<!-- Delivery Workspace -->
			<main class="portal-main">
				<!-- Swiggy/Zomato style KPI Bar -->
				<div class="kpi-grid">
					<div class="kpi-card">
						<div class="kpi-label">Delivery Earnings</div>
						<div class="kpi-value">&#8377;<%= String.format("%.0f", totalPayoutEarned) %></div>
						<div class="kpi-delta text-success">&#8377;45/trip base + incentives</div>
					</div>
					<div class="kpi-card">
						<div class="kpi-label">Trips Completed</div>
						<div class="kpi-value"><%= completedDeliveries.size() %></div>
						<div class="kpi-delta text-primary"><%= riderOnline ? "Online on duty" : "Currently offline" %></div>
					</div>
					<div class="kpi-card">
						<div class="kpi-label">Active Pickups / Trips</div>
						<div class="kpi-value"><%= pickupAndActive.size() %></div>
						<div class="kpi-delta text-secondary"><%= kitchenWaiting.size() %> in kitchen prep</div>
					</div>
					<div class="kpi-card">
						<div class="kpi-label">COD Cash Collected</div>
						<div class="kpi-value">&#8377;<%= String.format("%.0f", codCollected) %></div>
						<div class="kpi-delta text-secondary">Syncs with weekly payout</div>
					</div>
				</div>

				<% if (!riderOnline) { %>
					<div class="mvc-alert-error" style="margin:0;">
						You are currently <strong>Offline</strong>. Customers see "No delivery partner is available" until a rider toggles <strong>ON</strong>.
					</div>
				<% } %>
				<% if (rider.getCurrentLat() == null || rider.getCurrentLng() == null) { %>
					<div class="mvc-panel" style="margin:0;padding:12px 16px;border-left:4px solid #F47A20;background:#FFF7ED;display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
						<span style="font-size:0.88rem;font-weight:600;color:#7C3404;">Your live bike GPS pin is not shared yet. Share GPS so customers can track your bike in real time.</span>
						<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm" onclick="var b=document.getElementById('rider-share-gps-btn');if(b)b.click();">Share My Live GPS Now</button>
					</div>
				<% } %>
				<%
					String deliveryNotice = (String) request.getAttribute("deliveryNotice");
					String deliveryError = (String) request.getAttribute("deliveryError");
					if (deliveryNotice != null) {
				%>
					<div class="mvc-panel" style="margin:0 0 12px;padding:12px 16px;border-left:4px solid #168A5B;background:#E9F7F1;color:#116944;font-weight:600;">
						<%= HtmlUtil.esc(deliveryNotice) %>
					</div>
				<% } if (deliveryError != null) { %>
					<div class="mvc-alert-error" style="margin:0 0 12px;">
						<%= HtmlUtil.esc(deliveryError) %>
					</div>
				<% } %>
				<div id="delivery-claimed-toast" class="mvc-alert-error" hidden style="margin:0 0 12px;"></div>

				<% if ("active".equals(activeSection) || "available".equals(activeSection)) {
					List<Order> listToShow = "active".equals(activeSection) ? allActiveOrders : kitchenWaiting;
				%>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">
									<%= "active".equals(activeSection) ? "Active Orders, Pickups &amp; Customer Chats" : "Upcoming Orders Preparing in Kitchen" %>
								</h1>
								<p class="mvc-subtitle">Live pickup locations, customer delivery details, and real-time order chat.</p>
							</div>
							<a href="delivery-dashboard?section=<%= HtmlUtil.esc(activeSection) %>" class="mvc-btn mvc-btn-outline mvc-btn-sm">Refresh Queue</a>
						</div>

						<% if (listToShow.isEmpty()) { %>
							<p class="mvc-meta">No orders in this queue right now.</p>
						<% } else { %>
							<div style="display:flex;flex-direction:column;gap:16px;">
								<% for (Order o : listToShow) {
									String st = o.getStatus() == null ? "PLACED" : o.getStatus().toUpperCase();
									List<OrderItem> oItems = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
									boolean isCod = "COD".equalsIgnoreCase(o.getPaymentMode());
									Matcher gm = o.getDeliveryAddress() != null ? gpsPattern.matcher(o.getDeliveryAddress()) : null;
									String mapsUrl = null;
									if (o.getCustomerLat() != null && o.getCustomerLng() != null) {
										mapsUrl = "https://www.google.com/maps/dir/?api=1&destination="
											+ String.format(java.util.Locale.US, "%.6f,%.6f", o.getCustomerLat(), o.getCustomerLng());
									} else if (gm != null && gm.find()) {
										mapsUrl = "https://www.google.com/maps/dir/?api=1&destination=" + gm.group(1) + "," + gm.group(2);
									} else if (o.getDeliveryAddress() != null && !o.getDeliveryAddress().isEmpty()) {
										mapsUrl = "https://www.google.com/maps/search/?api=1&query="
											+ java.net.URLEncoder.encode(o.getDeliveryAddress().replaceAll("\\|.*", ""), "UTF-8");
									}
									String custDisplayName = (o.getCustomerName() != null && !o.getCustomerName().trim().isEmpty())
											? o.getCustomerName()
											: ("Customer #" + o.getCustomerId());
									boolean assignedToMe = o.getDeliveryAgentId() != null && o.getDeliveryAgentId().intValue() == rider.getUserId();
								%>
									<article class="delivery-job-card tg-live-tracking-widget" data-delivery-order-card="<%= o.getOrderId() %>" data-order-id="<%= o.getOrderId() %>" data-rider-map="true">
										<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
											<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
												<strong style="font-size:1.08rem;">Order #<%= o.getOrderId() %></strong>
												<span class="mvc-pill <%= "READY".equals(st) ? "mvc-badge-success" : "ON_THE_WAY".equals(st) ? "mvc-badge-warn" : "mvc-badge-info" %>"><%= HtmlUtil.esc(st) %></span>
												<span class="mvc-pill <%= assignedToMe ? "mvc-badge-success" : "mvc-badge-warn" %>">
													<%= assignedToMe ? "ASSIGNED TO YOU" : "OPEN FOR DELIVERY" %>
												</span>
												<span class="mvc-pill <%= isCod ? "mvc-badge-danger" : "mvc-badge-success" %>">
													<%= isCod ? "COD: Collect Rs." + String.format("%.2f", o.getTotalAmount()) : "PREPAID (" + HtmlUtil.esc(o.getPaymentMode()) + ")" %>
												</span>
											</div>
											<div style="font-weight:700;color:#168A5B;">Rider Payout: &#8377;45.00</div>
										</div>

										<div class="route-grid">
											<div class="route-box">
												<div class="mvc-meta" style="font-weight:700;text-transform:uppercase;font-size:0.74rem;color:var(--color-primary);">1. Pickup From Restaurant</div>
												<div style="font-weight:700;margin-top:4px;"><%= HtmlUtil.esc(o.getRestaurantName() != null ? o.getRestaurantName() : "Kitchen #" + o.getRestaurantId()) %></div>
												<div class="mvc-meta" style="margin-top:2px;"><%= HtmlUtil.esc(o.getRestaurantAddress() != null ? o.getRestaurantAddress() : "Bengaluru Kitchen Hub") %></div>
											</div>
											<div class="route-box">
												<div class="mvc-meta" style="font-weight:700;text-transform:uppercase;font-size:0.74rem;color:#168A5B;">2. Deliver To Customer</div>
												<div style="font-weight:700;margin-top:4px;">
													<%= HtmlUtil.esc(custDisplayName) %>
													<% if (o.getCustomerPhone() != null && !o.getCustomerPhone().isEmpty()) { %>
														&bull; Ph: <%= HtmlUtil.esc(o.getCustomerPhone()) %>
													<% } %>
												</div>
												<div class="mvc-meta" style="margin-top:2px;"><%= HtmlUtil.esc(o.getDeliveryAddress()) %></div>
												<div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:8px;">
													<% if (mapsUrl != null) { %>
														<a href="<%= mapsUrl %>" target="_blank" rel="noopener" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="font-size:0.76rem;padding:4px 10px;border-color:var(--color-primary);color:var(--color-primary);">Turn-by-Turn Maps &rarr;</a>
													<% } %>
													<% if (o.getCustomerPhone() != null && !o.getCustomerPhone().isEmpty()) { %>
														<a href="tel:<%= HtmlUtil.esc(o.getCustomerPhone()) %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="font-size:0.76rem;padding:4px 10px;">Call Customer</a>
													<% } %>
													<span class="mvc-pill <%= isCod ? "mvc-badge-warn" : "mvc-badge-success" %>" style="font-size:0.74rem;">
														<%= isCod ? ("COLLECT &#8377;" + String.format("%.0f", o.getTotalAmount()) + " CASH") : "PAID ONLINE" %>
													</span>
												</div>
											</div>
										</div>

										<div style="background:var(--color-surface-muted);padding:10px 14px;border-radius:10px;margin-bottom:12px;font-size:0.88rem;">
											<strong>Delivery Items:</strong>
											<% if (oItems != null && !oItems.isEmpty()) { %>
												<ul style="margin:6px 0 0;padding-left:18px;">
													<% for (OrderItem oi : oItems) { %>
														<li>
															<strong><%= oi.getQuantity() %>&times; <%= HtmlUtil.esc(oi.getItemName() != null ? oi.getItemName() : "Dish #" + oi.getMenuItemId()) %></strong>
															(&#8377;<%= String.format("%.2f", oi.getItemTotal()) %>)
														</li>
													<% } %>
												</ul>
											<% } else { %>
												<span class="mvc-meta">Order total &#8377;<%= String.format("%.2f", o.getTotalAmount()) %></span>
											<% } %>
										</div>

										<div style="margin-bottom:12px;border:1px solid var(--color-border);border-radius:14px;padding:12px;background:#FFFBF7;">
											<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:8px;">
												<div>
													<div style="font-size:0.84rem;font-weight:700;color:#231A16;">Live Route Map (You &amp; Customer)</div>
													<div class="tg-track-gps-pill mvc-meta" style="font-size:0.75rem;color:#168A5B;font-weight:700;margin-top:2px;">Checking GPS...</div>
												</div>
												<div style="display:flex;gap:6px;flex-wrap:wrap;">
													<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-share-rider-gps" style="font-size:0.74rem;padding:4px 9px;">Share GPS</button>
													<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-map-recenter-btn" style="font-size:0.74rem;padding:4px 9px;">Recenter Map</button>
													<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-osm-toggle" style="font-size:0.74rem;padding:4px 9px;">Hide Map</button>
												</div>
											</div>
											<div class="tg-osm-frame-wrap" style="border-radius:12px;overflow:hidden;border:1px solid var(--color-border);background:#fff;">
												<div class="tg-leaflet-map" style="width:100%;height:230px;display:block;"></div>
												<div class="tg-map-empty-msg mvc-meta" hidden style="padding:10px;text-align:center;"></div>
											</div>
										</div>

										<div style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
											<% if (o.getDeliveryAgentId() == null) { %>
												<form action="delivery-dashboard" method="post">
													<input type="hidden" name="action" value="acceptOrder">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm" style="background:#D9381E;">Accept Delivery</button>
												</form>
											<% } %>
											<% if ("READY".equals(st) || "PLACED".equals(st) || "ACCEPTED".equals(st) || "PREPARING".equals(st)) { %>
												<form action="delivery-dashboard" method="post">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
													<input type="hidden" name="status" value="PICKED_UP">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Confirm Order Pickup</button>
												</form>
											<% } %>
											<% if ("PICKED_UP".equals(st)) { %>
												<form action="delivery-dashboard" method="post">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
													<input type="hidden" name="status" value="ON_THE_WAY">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Start Delivery Trip</button>
												</form>
											<% } %>
											<% if ("ON_THE_WAY".equals(st)) { %>
												<form action="delivery-dashboard" method="post">
													<input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
													<input type="hidden" name="section" value="<%= HtmlUtil.esc(activeSection) %>">
													<input type="hidden" name="status" value="DELIVERED">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm" style="background:#168A5B;">Complete Delivery &amp; Verify Handover</button>
												</form>
											<% } %>
										</div>

										<div class="tg-chat-panel" style="margin-top:14px;border:1px solid var(--color-border);border-radius:14px;padding:14px;background:#fff;">
											<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;padding-bottom:8px;border-bottom:1px solid var(--color-border);">
												<div style="display:flex;align-items:center;gap:6px;">
													<strong style="font-size:0.92rem;">Chat with <%= HtmlUtil.esc(custDisplayName) %> (Order #<%= o.getOrderId() %>)</strong>
													<span class="mvc-pill mvc-badge-success" style="font-size:0.72rem;padding:2px 8px;">Live</span>
													<span class="mvc-pill mvc-badge-danger tg-chat-unread-badge" hidden style="font-size:0.72rem;padding:2px 8px;">0</span>
												</div>
												<div style="display:flex;gap:6px;">
													<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-min-btn" style="font-size:0.74rem;padding:4px 9px;" aria-expanded="true">Minimize</button>
													<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-chat-max-btn" style="font-size:0.74rem;padding:4px 9px;">Maximize</button>
												</div>
											</div>
											<div class="tg-chat-body" style="display:flex;flex-direction:column;margin-top:8px;">
												<div class="tg-chat-messages" style="display:flex;flex-direction:column;gap:8px;min-height:130px;max-height:185px;overflow-y:auto;padding:10px;background:#FAF6F1;border-radius:12px;margin-bottom:6px;"></div>
												<div class="tg-chat-status mvc-meta" style="font-size:0.76rem;color:#D9381E;margin-bottom:6px;"></div>
												<div style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px;">
													<button type="button" class="mvc-pill tg-chat-quick" style="cursor:pointer;border:1px solid var(--color-border);background:#fff;" data-msg="Picked up your order">Picked up your order</button>
													<button type="button" class="mvc-pill tg-chat-quick" style="cursor:pointer;border:1px solid var(--color-border);background:#fff;" data-msg="On the way — 5 mins">On the way — 5 mins</button>
													<button type="button" class="mvc-pill tg-chat-quick" style="cursor:pointer;border:1px solid var(--color-border);background:#fff;" data-msg="Reached your gate">Reached your gate</button>
												</div>
												<form class="tg-chat-form" style="display:flex;gap:8px;">
													<input type="text" class="mvc-input tg-chat-input" placeholder="Message customer..." maxlength="400" style="flex:1;padding:8px 12px;">
													<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Send</button>
												</form>
											</div>
										</div>
									</article>
								<% } %>
							</div>
						<% } %>
					</section>
				<% } %>

				<% if ("history".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Completed Deliveries (<%= completedDeliveries.size() %>)</h1>
								<p class="mvc-subtitle">All successfully handed-over customer orders with delivery items.</p>
							</div>
						</div>
						<div class="table-wrap">
							<table class="data-table">
								<thead>
									<tr>
										<th>Order ID</th>
										<th>Pickup Restaurant</th>
										<th>Customer &amp; Dropoff</th>
										<th>Items Delivered</th>
										<th>Payment</th>
										<th>Rider Fee</th>
									</tr>
								</thead>
								<tbody>
									<% for (Order o : completedDeliveries) {
										List<OrderItem> oItems = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
									%>
										<tr>
											<td><strong>#<%= o.getOrderId() %></strong></td>
											<td><%= HtmlUtil.esc(o.getRestaurantName() != null ? o.getRestaurantName() : "Kitchen #" + o.getRestaurantId()) %></td>
											<td>
												<div style="font-weight:700;"><%= HtmlUtil.esc(o.getCustomerName() != null ? o.getCustomerName() : "Customer #" + o.getCustomerId()) %></div>
												<div class="mvc-meta"><%= HtmlUtil.esc(o.getDeliveryAddress()) %></div>
											</td>
											<td>
												<% if (oItems != null && !oItems.isEmpty()) {
													for (OrderItem oi : oItems) { %>
														<div><%= oi.getQuantity() %>&times; <%= HtmlUtil.esc(oi.getItemName() != null ? oi.getItemName() : "Dish #" + oi.getMenuItemId()) %></div>
												<% } } %>
											</td>
											<td><%= HtmlUtil.esc(o.getPaymentMode()) %> (&#8377;<%= String.format("%.2f", o.getTotalAmount()) %>)</td>
											<td><span class="mvc-pill mvc-badge-success">+&#8377;45.00</span></td>
										</tr>
									<% } %>
								</tbody>
							</table>
						</div>
					</section>
				<% } %>

				<% if ("earnings".equals(activeSection)) {
					double fuelBonus = completedDeliveries.size() * 15.0;
					double netRiderEarnings = totalPayoutEarned + fuelBonus;
				%>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Rider Payouts &amp; COD Settlement</h1>
								<p class="mvc-subtitle">Live trip payout ledger, fuel allowance, and COD settlement from <code>FOOD_ORDER</code>.</p>
							</div>
							<a href="delivery-dashboard?section=history" class="mvc-btn mvc-btn-outline mvc-btn-sm">View Trip History</a>
						</div>
						<div class="route-grid">
							<div class="route-box">
								<div class="mvc-meta">Base Fee (<%= completedDeliveries.size() %> trips &times; &#8377;45)</div>
								<div class="kpi-value" style="color:#168A5B;">&#8377;<%= String.format("%.2f", totalPayoutEarned) %></div>
							</div>
							<div class="route-box">
								<div class="mvc-meta">Fuel Allowance (&#8377;15/trip)</div>
								<div class="kpi-value" style="color:#D9381E;">&#8377;<%= String.format("%.2f", fuelBonus) %></div>
							</div>
							<div class="route-box">
								<div class="mvc-meta">Total Net Earnings</div>
								<div class="kpi-value" style="color:#168A5B;">&#8377;<%= String.format("%.2f", netRiderEarnings) %></div>
							</div>
							<div class="route-box">
								<div class="mvc-meta">Cash-On-Delivery Collected</div>
								<div class="kpi-value">&#8377;<%= String.format("%.2f", codCollected) %></div>
								<div class="mvc-meta" style="margin-top:4px;">Deposit balance to settle weekly</div>
							</div>
							<div class="route-box">
								<div class="mvc-meta">Rider KYC &amp; Fleet Status</div>
								<div style="font-weight:700;margin-top:8px;">Verified Active &bull; <%= HtmlUtil.esc(rider.getEmail()) %></div>
								<div class="mvc-meta" style="margin-top:4px;">GPS: <%= (rider.getCurrentLat() != null && rider.getCurrentLng() != null) ? "Live Coordinates Active" : "Not Shared Yet" %></div>
							</div>
						</div>
					</section>
				<% } %>

				<% if ("profile".equals(activeSection)) { %>
					<section class="mvc-panel">
						<div class="portal-section-header">
							<div>
								<h1 class="mvc-title" style="margin:0;">Delivery Partner Profile</h1>
								<p class="mvc-subtitle">Manage your rider contact details, active zone hub, and vehicle verification status.</p>
							</div>
							<span class="mvc-pill <%= riderOnline ? "mvc-badge-success" : "mvc-badge-danger" %>"><%= riderOnline ? "ONLINE & VERIFIED" : "OFFLINE" %></span>
						</div>

						<form action="delivery-dashboard" method="post" class="portal-form-grid">
							<input type="hidden" name="action" value="updateProfile">
							<input type="hidden" name="section" value="profile">
							<div class="mvc-form-group">
								<label>Full Name *</label>
								<input type="text" name="fullName" class="mvc-input" required value="<%= HtmlUtil.esc(rider.getFullName()) %>">
							</div>
							<div class="mvc-form-group">
								<label>Email Address</label>
								<input type="email" class="mvc-input" value="<%= HtmlUtil.esc(rider.getEmail()) %>" readonly>
							</div>
							<div class="mvc-form-group">
								<label>Phone Number *</label>
								<input type="tel" name="phone" class="mvc-input" required value="<%= HtmlUtil.esc(rider.getPhone()) %>">
							</div>
							<div class="mvc-form-group">
								<label>Assigned Hub / Address</label>
								<input type="text" name="address" class="mvc-input" value="<%= HtmlUtil.esc(rider.getAddress()) %>">
							</div>
							<div class="mvc-form-group">
								<label>Rider Account Status</label>
								<input type="text" class="mvc-input" value="ID #<%= rider.getUserId() %> &bull; <%= riderOnline ? "Online" : "Offline" %>" readonly>
							</div>
							<div>
								<button type="submit" class="mvc-btn mvc-btn-primary" style="width:100%;height:42px;">Save Rider Profile</button>
							</div>
						</form>
					</section>
				<% } %>
			</main>
		</div>
	</div>

	<script>
	(function () {
		var shareBtn = document.getElementById('rider-share-gps-btn');
		var statusEl = document.getElementById('rider-gps-status');
		var isOnline = <%= riderOnline %>;

		function pushCoords(lat, lng) {
			var bodyStr = 'action=updateLocation&lat=' + encodeURIComponent(String(lat)) + '&lng=' + encodeURIComponent(String(lng)) + '&ajax=1';
			fetch('delivery-dashboard', {
				method: 'POST',
				headers: {
					'X-Requested-With': 'fetch',
					'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
				},
				body: bodyStr
			}).then(function (res) {
				if (res.ok && statusEl) {
					statusEl.textContent = 'Live GPS Shared: ' + Number(lat).toFixed(4) + ', ' + Number(lng).toFixed(4);
					statusEl.style.color = '#7EE7B8';
				}
			}).catch(function () {});
		}

		function requestRiderLocation(manual) {
			if (!navigator.geolocation) {
				if (statusEl) statusEl.textContent = 'Geolocation not supported by this browser.';
				return;
			}
			if (statusEl && manual) statusEl.textContent = 'Requesting GPS permission...';
			navigator.geolocation.getCurrentPosition(
				function (pos) {
					pushCoords(pos.coords.latitude, pos.coords.longitude);
				},
				function (err) {
					if (statusEl) {
						statusEl.textContent = 'Location permission needed (' + err.message + ')';
						statusEl.style.color = '#F9D65C';
					}
				},
				{ enableHighAccuracy: true, timeout: 10000 }
			);
		}

		if (shareBtn) {
			shareBtn.addEventListener('click', function () { requestRiderLocation(true); });
		}
		if (isOnline && navigator.geolocation) {
			requestRiderLocation(false);
			navigator.geolocation.watchPosition(
				function (pos) { pushCoords(pos.coords.latitude, pos.coords.longitude); },
				function () {},
				{ enableHighAccuracy: true, maximumAge: 15000, timeout: 10000 }
			);
		}

		// Auto-remove order cards if and only if accepted by another delivery partner
		var claimedToast = document.getElementById('delivery-claimed-toast');
		function pollClaimedByOthers() {
			var cards = document.querySelectorAll('[data-delivery-order-card]');
			if (!cards || !cards.length) return;
			fetch('delivery-dashboard?action=pollVisibleOrderIds&_t=' + Date.now(), {
				cache: 'no-store',
				credentials: 'same-origin'
			}).then(function (res) {
				return res.ok ? res.json() : null;
			}).then(function (data) {
				if (!data || !data.claimedByOtherIds || !data.claimedByOtherIds.length) return;
				var removedIds = [];
				Array.prototype.forEach.call(cards, function (card) {
					var oid = Number(card.getAttribute('data-delivery-order-card'));
					if (data.claimedByOtherIds.indexOf(oid) !== -1 && card.parentNode) {
						card.parentNode.removeChild(card);
						removedIds.push('#' + oid);
					}
				});
				if (removedIds.length && claimedToast) {
					claimedToast.textContent = 'Order ' + removedIds.join(', ') + ' accepted by another delivery partner and automatically removed.';
					claimedToast.hidden = false;
				}
			}).catch(function () {});
		}
		setInterval(pollClaimedByOthers, 2500);
	})();
	</script>
	<script defer src="assets/vendor/leaflet/leaflet.js?v=20261217p"></script>
	<script defer src="assets/js/mvc-live-tracking.js?v=20261217p"></script>
</body>
</html>
