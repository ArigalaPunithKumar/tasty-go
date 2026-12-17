<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.tastygo.model.Cart, com.tastygo.model.CartItem, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	Cart cart = (Cart) session.getAttribute("cart");
	Integer restaurantId = (Integer) session.getAttribute("restaurantId");
	String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Shopping Cart — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<div class="mvc-page-head">
			<div>
				<h1 class="mvc-title">Your Cart</h1>
				<p class="mvc-subtitle">Adjust item quantities below and proceed to checkout.</p>
			</div>
			<% if (restaurantId != null) { %>
				<a href="menu?restaurantId=<%= restaurantId %>" class="mvc-btn mvc-btn-outline mvc-btn-sm">+ Add More Items</a>
			<% } %>
		</div>

		<% if (error != null) { %>
			<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
		<% } %>

		<% if (cart == null || cart.isEmpty()) { %>
			<div class="mvc-panel" style="text-align:center; padding:48px 24px;">
				<h2>Your cart is empty</h2>
				<p class="mvc-meta" style="margin-bottom:20px;">Browse restaurants and add freshly prepared dishes to begin your order.</p>
				<a href="home" class="mvc-btn mvc-btn-primary">Explore Restaurants</a>
			</div>
		<% } else {
			double itemTotal = cart.getTotalPrice();
			double gst = Math.round(itemTotal * 0.05 * 100.0) / 100.0;
			double delivery = itemTotal >= 499.0 ? 0.0 : 29.0;
			double grandTotal = itemTotal + gst + delivery;
		%>
			<div class="mvc-cart-layout">
				<section class="mvc-panel">
					<table class="mvc-table mvc-cart-table">
						<thead>
							<tr>
								<th>Dish</th>
								<th>Price</th>
								<th>Quantity</th>
								<th>Total</th>
								<th>Action</th>
							</tr>
						</thead>
						<tbody>
							<% for (CartItem item : cart.getItems().values()) { %>
								<tr data-cart-row="<%= item.getItemId() %>">
									<td>
										<div style="display:flex; align-items:center; gap:10px; margin-bottom:8px;">
											<img src="<%= HtmlUtil.esc(item.getImagePath() != null ? item.getImagePath() : "assets/images/dish-biryani.jpg") %>"
												alt="<%= HtmlUtil.esc(item.getName()) %>" style="width:46px; height:46px; border-radius:10px; object-fit:cover; flex-shrink:0;"
												onerror="this.onerror=null;this.src='assets/images/dish-biryani.jpg';">
											<strong><%= HtmlUtil.esc(item.getName()) %></strong>
										</div>
										<div style="display:flex; gap:6px; flex-wrap:wrap; align-items:center;">
											<input type="text" class="mvc-input js-item-cook-input"
												data-item-id="<%= item.getItemId() %>"
												value="<%= HtmlUtil.esc(item.getCookingRequest()) %>"
												placeholder="Cooking request for <%= HtmlUtil.esc(item.getName()) %> (e.g. extra onions, more spicy)"
												style="padding:6px 10px; font-size:0.82rem; min-width:140px; flex:1;">
											<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm js-save-item-note"
												data-item-id="<%= item.getItemId() %>" style="font-size:0.76rem; padding:5px 10px;">Save Note</button>
										</div>
									</td>
									<td data-label="Price">&#8377;<%= String.format("%.2f", item.getPrice()) %></td>
									<td data-label="Quantity">
										<div style="display:inline-flex; align-items:center; gap:6px;">
											<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm mvc-step-dec" data-item-id="<%= item.getItemId() %>" data-next-qty="<%= item.getQuantity() - 1 %>">&minus;</button>
											<strong class="mvc-step-qty" style="min-width:20px; text-align:center;"><%= item.getQuantity() %></strong>
											<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm mvc-step-inc" data-item-id="<%= item.getItemId() %>" data-next-qty="<%= item.getQuantity() + 1 %>">+</button>
										</div>
									</td>
									<td data-label="Total" class="mvc-line-total">&#8377;<%= String.format("%.2f", item.getTotalPrice()) %></td>
									<td data-label="Action">
										<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm mvc-remove-btn" data-item-id="<%= item.getItemId() %>">Remove</button>
									</td>
								</tr>
							<% } %>
						</tbody>
					</table>

					<form action="cart" method="post" style="margin-top:18px; padding-top:14px; border-top:1px solid var(--color-border);">
						<input type="hidden" name="action" value="saveCookingRequests">
						<label for="cart-cooking-req" style="display:block;font-weight:700;font-size:0.88rem;margin-bottom:6px;">General Kitchen / Packaging Note (Optional)</label>
						<div style="display:flex;gap:8px;flex-wrap:wrap;">
							<input id="cart-cooking-req" name="cookingRequests" type="text" class="mvc-input" style="flex:1 1 240px;"
								value="<%= HtmlUtil.esc(cart.getCookingRequests()) %>"
								placeholder="e.g. Send wooden cutlery & napkins">
							<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Save Packaging Note</button>
						</div>
					</form>
				</section>

				<aside class="mvc-panel">
					<h2 class="mvc-card-title" style="margin-bottom:14px;">Bill Summary</h2>
					<div style="display:flex; justify-content:space-between; margin-bottom:8px;">
						<span class="mvc-meta">Item Subtotal</span>
						<span id="cart-bill-subtotal">&#8377;<%= String.format("%.2f", itemTotal) %></span>
					</div>
					<div style="display:flex; justify-content:space-between; margin-bottom:8px;">
						<span class="mvc-meta">GST (5%)</span>
						<span id="cart-bill-gst">&#8377;<%= String.format("%.2f", gst) %></span>
					</div>
					<div style="display:flex; justify-content:space-between; margin-bottom:14px;">
						<span class="mvc-meta">Delivery Fee (<%= itemTotal >= 499.0 ? "Free above 499" : "Standard" %>)</span>
						<span id="cart-bill-delivery">&#8377;<%= String.format("%.2f", delivery) %></span>
					</div>
					<hr style="border:none; border-top:1px solid var(--color-border); margin:12px 0;">
					<div style="display:flex; justify-content:space-between; font-weight:700; font-size:1.1rem; margin-bottom:18px;">
						<span>To Pay</span>
						<span id="cart-bill-grand">&#8377;<%= String.format("%.2f", grandTotal) %></span>
					</div>
					<a href="checkout" class="mvc-btn mvc-btn-primary" style="width:100%;">Proceed to Checkout</a>
					<form id="clear-cart-form" action="cart" method="post" style="margin-top:10px;">
						<input type="hidden" name="action" value="clear">
						<button type="button" id="clear-cart-trigger" class="mvc-btn mvc-btn-outline" style="width:100%;">Clear Cart</button>
					</form>
				</aside>
			</div>
			<script>
				function appendCookNote(text) {
					var inp = document.getElementById('cart-cooking-req');
					if (!inp) return;
					inp.value = inp.value.trim() ? (inp.value.trim() + ', ' + text) : text;
				}
				var clearBtn = document.getElementById('clear-cart-trigger');
				var clearForm = document.getElementById('clear-cart-form');
				if (clearBtn && clearForm) {
					clearBtn.addEventListener('click', function () {
						if (window.TastyGoConfirm) {
							window.TastyGoConfirm({
								title: 'Clear Cart?',
								message: 'Are you sure want to clear all items from your cart?',
								okText: 'Yes, Clear Cart',
								onConfirm: function () { clearForm.submit(); }
							});
						} else {
							clearForm.submit();
						}
					});
				}
			</script>
		<% } %>
	</main>

	<script defer src="assets/js/mvc-cart.js"></script>
</body>
</html>
