<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, com.tastygo.model.Cart, com.tastygo.model.CartItem, com.tastygo.model.Menu, com.tastygo.model.Restaurant, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
	List<Menu> menuList = (List<Menu>) request.getAttribute("menuList");
	if (restaurant == null || menuList == null) {
		response.sendRedirect("home");
		return;
	}
	boolean vegMode = Boolean.TRUE.equals(request.getAttribute("vegMode"));
	Cart sessionCart = (Cart) session.getAttribute("cart");
	int initialCartCount = (sessionCart != null) ? sessionCart.getTotalItems() : 0;
	double initialCartTotal = (sessionCart != null) ? sessionCart.getTotalPrice() : 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title><%= HtmlUtil.esc(restaurant.getName()) %> — Menu | TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" style="padding-bottom:92px;">
		<div class="mvc-panel" style="margin-bottom:24px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;">
			<div style="display:flex; align-items:center; gap:16px; flex-wrap:wrap;">
				<img src="<%= HtmlUtil.esc(restaurant.getImagePath() != null && !restaurant.getImagePath().isEmpty() ? restaurant.getImagePath() : "assets/images/dish-biryani.jpg") %>"
					alt="<%= HtmlUtil.esc(restaurant.getName()) %>"
					style="width:84px; height:84px; border-radius:16px; object-fit:cover;">
				<div>
					<a href="home" class="mvc-meta" style="text-decoration:none;">&larr; Back to Restaurants</a>
					<h1 class="mvc-title" style="margin-top:4px;"><%= HtmlUtil.esc(restaurant.getName()) %></h1>
					<p class="mvc-subtitle"><%= HtmlUtil.esc(restaurant.getCuisineType()) %> &bull; <%= HtmlUtil.esc(restaurant.getAddress()) %> &bull; <%= restaurant.getDeliveryTime() %> mins</p>
				</div>
			</div>
			<div style="display:flex; align-items:center; gap:12px;">
				<a href="menu?restaurantId=<%= restaurant.getRestaurantId() %>&vegOnly=<%= !vegMode %>"
					class="mvc-btn <%= vegMode ? "mvc-btn-primary" : "mvc-btn-outline" %> mvc-btn-sm"
					style="<%= vegMode ? "background:#168A5B;" : "border-color:#168A5B;color:#116944;" %>">
					Veg : <%= vegMode ? "ON" : "OFF" %>
				</a>
				<span class="mvc-rating" style="font-size:0.95rem;">&#9733; <%= restaurant.getRating() %></span>
			</div>
		</div>

		<% if (menuList.isEmpty()) { %>
			<div class="mvc-panel">
				<h3>No menu items yet</h3>
				<p class="mvc-meta">This restaurant has not published dishes yet.</p>
			</div>
		<% } else { %>
			<div class="mvc-grid">
				<% for (Menu m : menuList) {
					CartItem inCart = (sessionCart != null) ? sessionCart.getItems().get(m.getMenuItemId()) : null;
					int currentQty = (inCart != null) ? inCart.getQuantity() : 0;
				%>
					<article class="mvc-card">
						<img class="mvc-card-img"
							src="<%= HtmlUtil.esc(m.getImagePath() != null && !m.getImagePath().isEmpty() ? m.getImagePath() : "assets/images/dish-biryani.jpg") %>"
							alt="<%= HtmlUtil.esc(m.getItemName()) %>"
							onerror="this.onerror=null;this.src='assets/images/dish-biryani.jpg';">
						<div class="mvc-card-body">
							<div style="display:flex; justify-content:space-between; align-items:center; gap:8px;">
								<span class="mvc-pill <%= m.isVeg() ? "mvc-pill-veg" : "mvc-pill-nonveg" %>">
									<%= m.isVeg() ? "VEG" : "NON-VEG" %>
								</span>
								<span class="mvc-meta"><%= HtmlUtil.esc(m.getCategory()) %></span>
							</div>
							<h2 class="mvc-card-title"><%= HtmlUtil.esc(m.getItemName()) %></h2>
							<p class="mvc-meta"><%= HtmlUtil.esc(m.getDescription()) %></p>
							<div style="margin-top:auto; padding-top:10px; display:flex; justify-content:space-between; align-items:center;">
								<strong style="font-size:1.05rem;">&#8377;<%= String.format("%.2f", m.getPrice()) %></strong>
								<% if (m.isAvailable()) { %>
									<div class="mvc-cart-action" data-item-id="<%= m.getMenuItemId() %>">
										<% if (currentQty > 0) { %>
											<div class="mvc-qty-stepper" data-stepper-item="<%= m.getMenuItemId() %>" style="display:inline-flex;align-items:center;gap:6px;background:var(--color-primary-soft,rgba(217,56,30,0.11));border:1px solid rgba(217,56,30,0.28);border-radius:10px;padding:3px 6px;">
												<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm mvc-step-dec" data-item-id="<%= m.getMenuItemId() %>" data-next-qty="<%= currentQty - 1 %>" style="padding:4px 10px;font-weight:800;">&minus;</button>
												<strong class="mvc-step-qty" style="min-width:22px;text-align:center;color:var(--color-primary,#D9381E);"><%= currentQty %></strong>
												<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm mvc-step-inc" data-item-id="<%= m.getMenuItemId() %>" data-next-qty="<%= currentQty + 1 %>" style="padding:4px 10px;font-weight:800;">+</button>
											</div>
										<% } else { %>
											<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm mvc-add-btn" data-item-id="<%= m.getMenuItemId() %>">Add to Cart</button>
										<% } %>
									</div>
								<% } else { %>
									<span class="mvc-pill">Sold Out</span>
								<% } %>
							</div>
						</div>
					</article>
				<% } %>
			</div>
		<% } %>
	</main>

	<div id="mvc-floating-cart-bar" <%= initialCartCount > 0 ? "" : "hidden" %>
		style="position:fixed;bottom:18px;left:50%;transform:translateX(-50%);z-index:50;background:#1A1412;color:#fff;padding:12px 22px;border-radius:16px;box-shadow:0 14px 36px rgba(26,20,18,0.34);display:flex;align-items:center;gap:24px;max-width:92vw;">
		<div>
			<strong id="mvc-bar-count"><%= initialCartCount %> <%= initialCartCount == 1 ? "item" : "items" %></strong>
			<span style="opacity:0.75;"> &bull; Subtotal &#8377;<span id="mvc-bar-total"><%= String.format("%.2f", initialCartTotal) %></span></span>
		</div>
		<a href="cart.jsp" class="mvc-btn mvc-btn-primary mvc-btn-sm">View Cart &rarr;</a>
	</div>

	<script defer src="assets/js/mvc-cart.js?v=20261217m"></script>
</body>
</html>
