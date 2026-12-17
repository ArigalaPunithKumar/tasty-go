<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.LinkedHashMap, java.util.List, java.util.Map, com.tastygo.model.Order, com.tastygo.model.OrderItem, com.tastygo.model.User, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	List<Order> orders = (List<Order>) request.getAttribute("orders");
	Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
	User activeRider = (User) request.getAttribute("activeRider");
	if (orders == null) {
		response.sendRedirect("orders");
		return;
	}

	List<Order> presentOrders = new ArrayList<>();
	List<Order> pastOrders = new ArrayList<>();
	for (Order ord : orders) {
		String st = ord.getStatus() == null ? "PLACED" : ord.getStatus().toUpperCase();
		if ("DELIVERED".equals(st) || "CANCELLED".equals(st) || "REFUNDED".equals(st)) {
			pastOrders.add(ord);
		} else {
			presentOrders.add(ord);
		}
	}

	Order activeOrderToTrack = !presentOrders.isEmpty() ? presentOrders.get(0) : null;

	// Build Recently Ordered Items from newest orders first
	Map<Integer, OrderItem> recentDishes = new LinkedHashMap<>();
	Map<Integer, String> recentDishRestaurant = new LinkedHashMap<>();
	for (Order ord : orders) {
		List<OrderItem> oItems = (orderItemsMap != null) ? orderItemsMap.get(ord.getOrderId()) : null;
		if (oItems != null) {
			for (OrderItem oi : oItems) {
				if (!recentDishes.containsKey(oi.getMenuItemId()) && recentDishes.size() < 6) {
					recentDishes.put(oi.getMenuItemId(), oi);
					recentDishRestaurant.put(oi.getMenuItemId(),
							ord.getRestaurantName() != null ? ord.getRestaurantName() : "Kitchen #" + ord.getRestaurantId());
				}
			}
		}
	}
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>My Orders &amp; Live Tracking — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
	<link rel="stylesheet" href="assets/vendor/leaflet/leaflet.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<div class="mvc-page-head">
			<div>
				<h1 class="mvc-title" style="margin:0;">My Orders</h1>
			</div>
			<a href="home" class="mvc-btn mvc-btn-outline mvc-btn-sm">Browse Restaurants</a>
		</div>

		<!-- 1. TOP LIVE TRACKING UI (with Minimize & Maximize controls) -->
		<% if (activeOrderToTrack != null) { %>
			<section class="mvc-panel tg-live-tracking-widget" style="margin-bottom:24px;border:2px solid #F2DED6;" data-order-id="<%= activeOrderToTrack.getOrderId() %>">
				<div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:12px;">
					<div>
						<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
							<span class="mvc-pill mvc-badge-warn tg-track-status-badge"><%= HtmlUtil.esc(activeOrderToTrack.getStatus()) %></span>
							<span class="mvc-pill mvc-badge-info tg-track-gps-pill">Syncing live GPS...</span>
							<span class="mvc-meta tg-track-sync-time" style="font-size:0.78rem;font-weight:600;color:#168A5B;">Connecting...</span>
						</div>
						<h2 class="mvc-card-title tg-track-headline" style="margin-top:6px;">
							Order #<%= activeOrderToTrack.getOrderId() %> &bull; Live Delivery Tracker
						</h2>
						<p class="mvc-meta tg-track-rider-origin" style="margin:2px 0 0;">
							<%= activeRider != null ? ("Coming from: " + HtmlUtil.esc(activeRider.getAddress() != null ? activeRider.getAddress() : "Delivery Hub")) : "Checking delivery partner availability..." %>
						</p>
					</div>
					<div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
						<span class="mvc-pill mvc-badge-danger tg-chat-unread-badge" hidden>0</span>
						<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-track-min-btn" aria-expanded="true">Minimize</button>
						<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-track-max-btn">Maximize</button>
					</div>
				</div>

				<% if (presentOrders.size() > 1) { %>
					<div style="display:flex;gap:8px;flex-wrap:wrap;margin-top:10px;padding-top:10px;border-top:1px solid var(--color-border);">
						<span class="mvc-meta" style="font-size:0.8rem;align-self:center;font-weight:600;">Active Orders:</span>
						<% for (int idx = 0; idx < presentOrders.size(); idx++) {
							Order po = presentOrders.get(idx);
						%>
							<button type="button"
								class="mvc-btn mvc-btn-sm tg-track-order-switch <%= idx == 0 ? "mvc-btn-primary" : "mvc-btn-outline" %>"
								data-order-id="<%= po.getOrderId() %>">
								Order #<%= po.getOrderId() %> (<%= HtmlUtil.esc(po.getStatus()) %>)
							</button>
						<% } %>
					</div>
				<% } %>

				<div class="tg-live-tracking-body" style="margin-top:14px;">
					<div class="tg-step-bar">
						<div class="tg-step-pill" data-step="PLACED">Placed</div>
						<div class="tg-step-pill" data-step="ACCEPTED">Accepted</div>
						<div class="tg-step-pill" data-step="PREPARING">Preparing</div>
						<div class="tg-step-pill" data-step="READY">Ready</div>
						<div class="tg-step-pill" data-step="PICKED_UP">Picked Up</div>
						<div class="tg-step-pill" data-step="ON_THE_WAY">On the Way</div>
					</div>

					<div class="mvc-cart-layout">
						<!-- Live Route Map + Delivery Bike -->
						<div>
							<div style="border:1px solid var(--color-border);border-radius:16px;overflow:hidden;background:linear-gradient(180deg,#FFFBF6 0%,#F7EFE7 100%);padding:12px;">
								<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:8px;">
									<span style="font-size:0.8rem;font-weight:700;color:#231A16;">Live Delivery Route</span>
									<div style="display:flex;gap:6px;flex-wrap:wrap;">
										<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-share-cust-gps" style="font-size:0.74rem;padding:5px 10px;">Share My Pin</button>
										<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-map-recenter-btn" style="font-size:0.74rem;padding:5px 10px;">Recenter Map</button>
										<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-osm-toggle" style="font-size:0.76rem;padding:5px 10px;">Hide Live Street Map</button>
									</div>
								</div>
								<div class="tg-osm-frame-wrap" style="margin-bottom:10px;border-radius:14px;overflow:hidden;border:1px solid var(--color-border);background:#fff;">
									<div class="tg-leaflet-map" style="width:100%;height:260px;display:block;"></div>
									<div class="tg-map-empty-msg mvc-meta" hidden style="padding:12px;text-align:center;"></div>
								</div>
								<svg viewBox="0 0 640 240" style="width:100%;height:auto;display:block;" aria-label="Live delivery route map">
									<path d="M0 60 H640 M0 120 H640 M0 180 H640 M120 0 V240 M280 0 V240 M440 0 V240 M560 0 V240"
										stroke="#E8DDD2" stroke-width="2" fill="none"/>
									<path d="M95 178 Q320 52 545 175" stroke="#D5C8BC" stroke-width="6" stroke-dasharray="10 8" fill="none" stroke-linecap="round"/>
									<path class="tg-route-active" d="M95 178 Q320 52 545 175" stroke="#D9381E" stroke-width="6" fill="none" stroke-linecap="round"
										style="transition:stroke-dashoffset 0.7s ease;"/>

									<circle cx="95" cy="178" r="14" fill="#F49824" stroke="#fff" stroke-width="3"/>
									<text x="95" y="183" text-anchor="middle" font-size="13" fill="#fff" font-weight="bold">K</text>
									<text x="95" y="210" text-anchor="middle" font-size="12" fill="#231A16" font-weight="700">Kitchen Pickup</text>

									<circle cx="545" cy="175" r="14" fill="#168A5B" stroke="#fff" stroke-width="3"/>
									<text x="545" y="180" text-anchor="middle" font-size="13" fill="#fff" font-weight="bold">H</text>
									<text x="545" y="210" text-anchor="middle" font-size="12" fill="#231A16" font-weight="700">Customer Dropoff</text>

									<g class="tg-bike-marker" transform="translate(75,156)" style="transition:transform 0.75s cubic-bezier(.22,1,.36,1);">
										<circle cx="20" cy="20" r="19" fill="#231A16" stroke="#F9D65C" stroke-width="3"/>
										<circle cx="13" cy="26" r="4" fill="none" stroke="#fff" stroke-width="2"/>
										<circle cx="27" cy="26" r="4" fill="none" stroke="#fff" stroke-width="2"/>
										<path d="M13 26 L19 18 L25 18 L27 26 M19 18 L17 13 L21 13" stroke="#F9D65C" stroke-width="2" fill="none" stroke-linecap="round"/>
										<rect x="10" y="14" width="6" height="5" rx="1" fill="#D9381E"/>
									</g>
								</svg>

								<div class="route-grid" style="margin:10px 0 0;">
									<div class="route-box">
										<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;color:#D9381E;">PICKUP POINT</div>
										<div class="tg-track-pickup-text" style="font-size:0.86rem;font-weight:600;margin-top:3px;"><%= HtmlUtil.esc(activeOrderToTrack.getRestaurantName()) %></div>
									</div>
									<div class="route-box">
										<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;color:#168A5B;">DELIVERY PARTNER</div>
										<div class="tg-track-rider-name" style="font-size:0.86rem;font-weight:600;margin-top:3px;">
											<%= activeRider != null ? HtmlUtil.esc(activeRider.getFullName()) : "Assigning partner..." %>
										</div>
									</div>
									<div class="route-box">
										<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;color:#231A16;">DROPOFF ADDRESS</div>
										<div class="tg-track-dropoff-text" style="font-size:0.84rem;margin-top:3px;"><%= HtmlUtil.esc(activeOrderToTrack.getDeliveryAddress()) %></div>
									</div>
								</div>
							</div>
						</div>

						<!-- Live Chat with Delivery Partner -->
						<div class="tg-chat-panel" style="border:1px solid var(--color-border);border-radius:16px;padding:14px;display:flex;flex-direction:column;height:100%;background:#fff;">
							<div style="padding-bottom:10px;border-bottom:1px solid var(--color-border);display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;">
								<div style="display:flex;align-items:center;gap:6px;">
									<strong style="font-size:0.95rem;">Chat with Delivery Partner</strong>
									<span class="mvc-pill mvc-badge-success" style="font-size:0.72rem;padding:2px 8px;">Live</span>
									<span class="mvc-pill mvc-badge-danger tg-chat-unread-badge" hidden style="font-size:0.72rem;padding:2px 8px;">0</span>
								</div>
								<div style="display:flex;gap:6px;">
									<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-min-btn" style="font-size:0.74rem;padding:4px 9px;" aria-expanded="true">Minimize</button>
									<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-chat-max-btn" style="font-size:0.74rem;padding:4px 9px;">Maximize</button>
								</div>
							</div>
							<div class="tg-chat-body" style="display:flex;flex-direction:column;flex:1;margin-top:8px;">
								<div class="tg-chat-messages" style="flex:1;overflow-y:auto;padding:10px 6px;display:flex;flex-direction:column;gap:8px;min-height:170px;max-height:220px;background:#FAF6F1;border-radius:12px;"></div>
								<div class="tg-chat-status mvc-meta" style="font-size:0.76rem;color:#D9381E;margin:6px 0;"></div>
								<div style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px;">
									<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-quick" data-msg="Where have you reached?" style="font-size:0.74rem;padding:4px 8px;">Where reached?</button>
									<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-quick" data-msg="Please call me on arrival." style="font-size:0.74rem;padding:4px 8px;">Call on arrival</button>
									<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-quick" data-msg="Leave parcel at main gate." style="font-size:0.74rem;padding:4px 8px;">Leave at gate</button>
								</div>
								<form class="tg-chat-form" style="display:flex;gap:8px;">
									<input type="text" class="mvc-input tg-chat-input" placeholder="Message delivery partner..." required style="padding:8px 12px;flex:1;">
									<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Send</button>
								</form>
							</div>
						</div>
					</div>
				</div>
			</section>
		<% } %>

		<% if (orders.isEmpty()) { %>
			<div class="mvc-panel">
				<h3>No orders yet</h3>
				<p class="mvc-meta">Place your first order from the restaurants page.</p>
				<a href="home" class="mvc-btn mvc-btn-primary mvc-btn-sm">Browse Restaurants</a>
			</div>
		<% } else { %>
			<!-- 2. PRESENT / ACTIVE ORDERS (Hidden completely when none active) -->
			<% if (!presentOrders.isEmpty()) { %>
				<section style="margin-bottom:28px;">
					<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;flex-wrap:wrap;gap:8px;">
						<h2 class="mvc-title" style="font-size:1.35rem;margin:0;">Active Orders</h2>
						<span class="mvc-pill mvc-badge-warn"><%= presentOrders.size() %> Active</span>
					</div>
					<div style="display:flex; flex-direction:column; gap:14px;">
						<% for (Order o : presentOrders) {
							List<OrderItem> items = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
						%>
							<article class="mvc-panel" style="border-left:4px solid #D9381E;">
								<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:10px;">
									<div>
										<h3 class="mvc-card-title">Order #<%= o.getOrderId() %> &mdash; <%= HtmlUtil.esc(o.getRestaurantName() != null ? o.getRestaurantName() : "Restaurant #" + o.getRestaurantId()) %></h3>
										<p class="mvc-meta">Placed: <%= o.getOrderDate() %> &bull; Payment: <%= HtmlUtil.esc(o.getPaymentMode()) %></p>
									</div>
									<div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
										<span class="mvc-pill mvc-badge-warn"><%= HtmlUtil.esc(o.getStatus()) %></span>
										<strong style="font-size:1.05rem;">&#8377;<%= String.format("%.2f", o.getTotalAmount()) %></strong>
										<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-focus-order-btn" data-order-id="<%= o.getOrderId() %>">Track &amp; Chat</button>
									</div>
								</div>
								<p class="mvc-meta" style="margin-bottom:6px;">Deliver to: <%= HtmlUtil.esc(o.getDeliveryAddress()) %></p>
								<% if (o.getCookingRequests() != null && !o.getCookingRequests().isEmpty()) { %>
									<p class="mvc-meta" style="margin-bottom:8px;"><strong>General Note:</strong> <%= HtmlUtil.esc(o.getCookingRequests()) %></p>
								<% } %>
								<% if (items != null && !items.isEmpty()) { %>
									<ul class="mvc-meta" style="margin:6px 0 0; padding-left:18px;">
										<% for (OrderItem oi : items) { %>
											<li>
												<strong><%= HtmlUtil.esc(oi.getItemName() != null ? oi.getItemName() : "Item #" + oi.getMenuItemId()) %> &times; <%= oi.getQuantity() %></strong>
												&mdash; &#8377;<%= String.format("%.2f", oi.getItemTotal()) %>
												<% if (oi.getCookingRequest() != null && !oi.getCookingRequest().isEmpty()) { %>
													<span style="color:#8C5205;">(Chef note: <%= HtmlUtil.esc(oi.getCookingRequest()) %>)</span>
												<% } %>
											</li>
										<% } %>
									</ul>
								<% } %>
							</article>
						<% } %>
					</div>
				</section>
			<% } %>

			<!-- 3. RECENTLY ORDERED ITEMS (Quick Reorder) -->
			<% if (!recentDishes.isEmpty()) { %>
				<section class="mvc-panel" style="margin-bottom:28px;">
					<h2 class="mvc-card-title" style="margin-bottom:14px;">Order Again Quickly</h2>
					<div class="mvc-grid">
						<% for (OrderItem ri : recentDishes.values()) {
							String itemImg = (ri.getItemImagePath() != null && !ri.getItemImagePath().isEmpty())
									? ri.getItemImagePath() : "assets/images/dish-biryani.jpg";
						%>
							<article class="mvc-card" style="box-shadow:none;">
								<img class="mvc-card-img" src="<%= HtmlUtil.esc(itemImg) %>" alt="<%= HtmlUtil.esc(ri.getItemName()) %>" style="height:140px;">
								<div class="mvc-card-body">
									<h3 class="mvc-card-title" style="font-size:1rem;"><%= HtmlUtil.esc(ri.getItemName() != null ? ri.getItemName() : "Dish #" + ri.getMenuItemId()) %></h3>
									<p class="mvc-meta"><%= HtmlUtil.esc(recentDishRestaurant.get(ri.getMenuItemId())) %></p>
									<div style="margin-top:auto;padding-top:8px;display:flex;justify-content:space-between;align-items:center;">
										<strong>&#8377;<%= String.format("%.2f", ri.getItemPrice()) %></strong>
										<form action="cart" method="post">
											<input type="hidden" name="action" value="add">
											<input type="hidden" name="itemId" value="<%= ri.getMenuItemId() %>">
											<input type="hidden" name="quantity" value="1">
											<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Reorder +</button>
										</form>
									</div>
								</div>
							</article>
						<% } %>
					</div>
				</section>
			<% } %>

			<!-- 4. PAST ORDERS (Completed History) -->
			<section>
				<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;flex-wrap:wrap;gap:8px;">
					<h2 class="mvc-title" style="font-size:1.35rem;margin:0;">Past Orders</h2>
					<span class="mvc-pill mvc-badge-success"><%= pastOrders.size() %> Completed</span>
				</div>
				<% if (pastOrders.isEmpty()) { %>
					<div class="mvc-panel">
						<p class="mvc-meta" style="margin:0;">No past delivered orders yet. Completed orders will appear here.</p>
					</div>
				<% } else { %>
					<div style="display:flex; flex-direction:column; gap:14px;">
						<% for (Order o : pastOrders) {
							List<OrderItem> items = orderItemsMap != null ? orderItemsMap.get(o.getOrderId()) : null;
						%>
							<article class="mvc-panel" style="opacity:0.96;">
								<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; margin-bottom:10px;">
									<div>
										<h3 class="mvc-card-title">Order #<%= o.getOrderId() %> &mdash; <%= HtmlUtil.esc(o.getRestaurantName() != null ? o.getRestaurantName() : "Restaurant #" + o.getRestaurantId()) %></h3>
										<p class="mvc-meta">Delivered on: <%= o.getOrderDate() %> &bull; Payment: <%= HtmlUtil.esc(o.getPaymentMode()) %></p>
									</div>
									<div style="text-align:right;">
										<span class="mvc-pill mvc-badge-success"><%= HtmlUtil.esc(o.getStatus()) %></span>
										<div style="font-weight:700; margin-top:4px;">&#8377;<%= String.format("%.2f", o.getTotalAmount()) %></div>
									</div>
								</div>
								<p class="mvc-meta" style="margin-bottom:6px;">Delivered to: <%= HtmlUtil.esc(o.getDeliveryAddress()) %></p>
								<% if (items != null && !items.isEmpty()) { %>
									<ul class="mvc-meta" style="margin:6px 0 10px; padding-left:18px;">
										<% for (OrderItem oi : items) { %>
											<li>
												<strong><%= HtmlUtil.esc(oi.getItemName() != null ? oi.getItemName() : "Item #" + oi.getMenuItemId()) %> &times; <%= oi.getQuantity() %></strong>
												&mdash; &#8377;<%= String.format("%.2f", oi.getItemTotal()) %>
												<% if (oi.getCookingRequest() != null && !oi.getCookingRequest().isEmpty()) { %>
													<span style="color:#8C5205;">(Chef note: <%= HtmlUtil.esc(oi.getCookingRequest()) %>)</span>
												<% } %>
											</li>
										<% } %>
									</ul>
								<% } %>
								<div style="display:flex;gap:8px;flex-wrap:wrap;">
									<a href="support?orderId=<%= o.getOrderId() %>" class="mvc-btn mvc-btn-outline mvc-btn-sm">Need Help?</a>
								</div>
							</article>
						<% } %>
					</div>
				<% } %>
			</section>
		<% } %>
	</main>

	<script defer src="assets/vendor/leaflet/leaflet.js?v=20261217m"></script>
	<script defer src="assets/js/mvc-live-tracking.js?v=20261217n"></script>
</body>
</html>
