<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, com.tastygo.model.Order, com.tastygo.model.User, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	User user = (User) session.getAttribute("user");
	if (user == null) {
		response.sendRedirect("login.jsp");
		return;
	}
	List<Order> recentOrders = (List<Order>) request.getAttribute("recentOrders");
	int orderCount = (recentOrders != null) ? recentOrders.size() : 0;
	String activeTab = request.getParameter("tab");
	if (activeTab == null || activeTab.trim().isEmpty()) {
		activeTab = "account";
	}
	String success = (String) request.getAttribute("success");
	String fullName = user.getFullName() != null && !user.getFullName().isEmpty() ? user.getFullName() : "User";
	String initial = String.valueOf(Character.toUpperCase(fullName.charAt(0)));
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>My Profile — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/base.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/components.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/pages.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<% if (success != null) { %>
			<div class="mvc-alert-success"><%= HtmlUtil.esc(success) %></div>
		<% } %>

		<div class="profile-layout">
			<aside class="card" style="padding:var(--space-5, 20px);">
				<div style="display:flex;align-items:center;gap:12px;padding-bottom:16px;border-bottom:1px solid var(--color-border);">
					<div style="width:52px;height:52px;border-radius:16px;background:var(--color-primary);color:#fff;display:flex;align-items:center;justify-content:center;font-family:var(--font-heading);font-weight:700;font-size:1.25rem;flex-shrink:0;">
						<%= HtmlUtil.esc(initial) %>
					</div>
					<div style="min-width:0;">
						<div class="fw-700"><%= HtmlUtil.esc(fullName) %></div>
						<div class="text-secondary" style="font-size:0.8rem;overflow:hidden;text-overflow:ellipsis;"><%= HtmlUtil.esc(user.getEmail()) %></div>
						<span class="mvc-pill" style="margin-top:4px;"><%= HtmlUtil.esc(user.getRole()) %></span>
					</div>
				</div>

				<div style="margin:14px 0;padding:12px;border-radius:12px;background:var(--color-accent-soft);">
					<div style="font-size:0.74rem;font-weight:700;color:#7D5C00;">LOYALTY REWARDS</div>
					<div class="fw-700" style="font-size:1.1rem;"><%= user.getLoyaltyPoints() %> TastyPoints</div>
				</div>

				<div style="display:flex;flex-direction:column;gap:6px;">
					<a href="profile?tab=account" class="menu-cat-link <%= "account".equals(activeTab) ? "active" : "" %>">Account &amp; Preferences</a>
					<a href="profile?tab=addresses" class="menu-cat-link <%= "addresses".equals(activeTab) ? "active" : "" %>">Saved Addresses (1)</a>
					<a href="orders" class="menu-cat-link">Order History (<%= orderCount %>)</a>
					<a href="support" class="menu-cat-link">Help &amp; Support Tickets</a>
					<a href="home" class="menu-cat-link">Browse Kitchens</a>
					<a href="cart.jsp" class="menu-cat-link">Shopping Cart</a>
					<a href="logout" class="menu-cat-link text-error js-confirm-logout">Logout</a>
				</div>
			</aside>

			<div style="display:flex;flex-direction:column;gap:var(--space-5, 20px);">
				<% if ("addresses".equals(activeTab)) { %>
					<section class="card" style="padding:var(--space-6, 24px);">
						<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:16px;flex-wrap:wrap;gap:10px;">
							<div>
								<h1 class="page-title" style="font-size:1.4rem;">Saved Delivery Address</h1>
								<p class="text-secondary" style="font-size:0.86rem;">Manage your default delivery location stored in TastyGoDB</p>
							</div>
							<a href="profile?tab=account" class="mvc-btn mvc-btn-outline mvc-btn-sm">Edit Address</a>
						</div>
						<div class="address-grid">
							<div class="card" style="padding:var(--space-4, 16px);">
								<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
									<span class="badge badge-primary">Default</span>
									<span class="text-muted" style="font-size:0.8rem;"><%= HtmlUtil.esc(user.getPhone()) %></span>
								</div>
								<div class="fw-700"><%= HtmlUtil.esc(fullName) %></div>
								<div class="text-secondary" style="font-size:0.88rem;margin-top:4px;"><%= HtmlUtil.esc(user.getAddress() != null && !user.getAddress().isEmpty() ? user.getAddress() : "No saved address yet") %></div>
							</div>
						</div>
					</section>
				<% } else { %>
					<section class="card" style="padding:var(--space-6, 24px);">
						<h1 class="page-title" style="font-size:1.4rem;margin-bottom:16px;">Profile &amp; Dietary Settings</h1>
						<form action="profile" method="post" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:14px;">
							<div class="form-group">
								<label class="form-label" for="prof-name">Full Name</label>
								<input id="prof-name" name="fullName" class="form-input" required value="<%= HtmlUtil.esc(fullName) %>">
							</div>
							<div class="form-group">
								<label class="form-label" for="prof-email">Email</label>
								<input id="prof-email" class="form-input" type="email" value="<%= HtmlUtil.esc(user.getEmail()) %>" readonly>
							</div>
							<div class="form-group">
								<label class="form-label" for="prof-phone">Mobile Number</label>
								<input id="prof-phone" name="phone" class="form-input" value="<%= HtmlUtil.esc(user.getPhone()) %>">
							</div>
							<div class="form-group" style="grid-column:1/-1;">
								<label class="form-label" for="prof-address">Default Delivery Address</label>
								<input id="prof-address" name="address" class="form-input" value="<%= HtmlUtil.esc(user.getAddress()) %>" placeholder="House / Flat, Street, Landmark, City, PIN">
							</div>

							<div style="grid-column:1/-1;display:flex;align-items:center;justify-content:space-between;padding:12px 14px;border:1px solid var(--color-border);border-radius:12px;">
								<div>
									<div class="fw-600">Pure Vegetarian Mode</div>
									<div class="text-secondary" style="font-size:0.82rem;">Prioritise vegetarian kitchens across your food discovery</div>
								</div>
								<label style="display:inline-flex;align-items:center;gap:8px;cursor:pointer;">
									<input type="checkbox" id="prof-veg-toggle" name="vegOnly" value="true" <%= user.isVegOnly() ? "checked" : "" %>>
									<span class="fw-600" style="font-size:0.86rem;">Enabled</span>
								</label>
							</div>

							<div style="grid-column:1/-1;">
								<button type="submit" class="mvc-btn mvc-btn-primary">Save Profile Changes</button>
							</div>
						</form>
					</section>

					<section class="card" style="padding:var(--space-6, 24px);">
						<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:14px;">
							<h2 style="font-size:1.12rem;">Account Activity &amp; Recent Orders (<%= orderCount %>)</h2>
							<a href="orders" class="mvc-btn mvc-btn-outline mvc-btn-sm">View All Orders</a>
						</div>
						<div style="display:flex;flex-direction:column;gap:10px;">
							<div style="padding:12px 14px;border-radius:12px;border:1px solid var(--color-border);background:var(--color-primary-softer);">
								<div style="display:flex;justify-content:space-between;align-items:center;">
									<span class="fw-700" style="font-size:0.9rem;">TastyGo Account Synced</span>
									<span class="badge badge-primary">Active</span>
								</div>
								<p class="text-secondary" style="font-size:0.84rem;margin-top:3px;">
									Member since: <%= user.getCreatedDate() != null ? user.getCreatedDate() : "Active" %> &bull;
									Last login: <%= user.getLastLoginDate() != null ? user.getLastLoginDate() : "Current session" %>
								</p>
							</div>
							<% if (recentOrders != null && !recentOrders.isEmpty()) {
								int limit = Math.min(3, recentOrders.size());
								for (int i = 0; i < limit; i++) {
									Order ord = recentOrders.get(i);
							%>
								<div style="padding:12px 14px;border-radius:12px;border:1px solid var(--color-border);">
									<div style="display:flex;justify-content:space-between;align-items:center;">
										<span class="fw-700" style="font-size:0.9rem;">Order #<%= ord.getOrderId() %> &mdash; <%= HtmlUtil.esc(ord.getRestaurantName() != null ? ord.getRestaurantName() : "Kitchen #" + ord.getRestaurantId()) %></span>
										<span class="mvc-pill"><%= HtmlUtil.esc(ord.getStatus()) %></span>
									</div>
									<p class="text-secondary" style="font-size:0.84rem;margin-top:3px;">
										Total: &#8377;<%= String.format("%.2f", ord.getTotalAmount()) %> &bull; Payment: <%= HtmlUtil.esc(ord.getPaymentMode()) %>
									</p>
								</div>
							<% } } else { %>
								<p class="text-secondary" style="font-size:0.86rem;">No recent orders yet. Browse kitchens to place your first meal!</p>
							<% } %>
						</div>
					</section>
				<% } %>
			</div>
		</div>
	</main>
</body>
</html>
