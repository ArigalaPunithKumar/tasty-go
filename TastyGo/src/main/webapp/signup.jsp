<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.tastygo.model.User, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	User alreadyLoggedUser = (User) session.getAttribute("user");
	if (alreadyLoggedUser != null) {
		String portal = RoleGuardUtil.getOperationalPortal(alreadyLoggedUser);
		response.sendRedirect(portal != null ? portal : "home");
		return;
	}
	String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Create Account — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body mvc-auth-page">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" style="padding-top:16px;padding-bottom:28px;">
		<div class="mvc-auth-shell" style="max-width:860px;">
			<aside class="mvc-auth-visual is-signup">
				<div>
					<span class="mvc-auth-perk">TASTYGO REWARDS &amp; OFFERS</span>
					<h2 style="font-size:1.75rem; line-height:1.22; margin:14px 0 8px; color:#fff;">Join TastyGo &amp; Taste Every Neighbourhood Kitchen.</h2>
					<div class="mvc-auth-dishes">
						<img class="mvc-auth-dish-ring" width="84" height="84" src="assets/images/dish-north-indian.jpg" alt="North Indian Curry">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-dessert.jpg" alt="Desserts">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-burger.jpg" alt="Gourmet Burgers">
					</div>
				</div>
				<div class="mvc-auth-perks">
					<span class="mvc-auth-perk">Curated Restaurants</span>
					<span class="mvc-auth-perk">Per-Dish Notes</span>
					<span class="mvc-auth-perk">Live Order Chat</span>
				</div>
			</aside>

			<section class="mvc-auth-form-panel">
				<span class="mvc-pill mvc-badge-success" style="margin-bottom:10px;">CREATE ACCOUNT</span>
				<h1 class="mvc-title" style="margin-bottom:20px; background:linear-gradient(135deg,#168A5B,#F47A20); -webkit-background-clip:text; color:transparent;">Join TastyGo</h1>

				<% if (error != null) { %>
					<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
				<% } %>

				<form action="register" method="post">
					<div class="mvc-form-group">
						<label for="fullName" style="color:#116944;">Full Name</label>
						<input type="text" id="fullName" name="fullName" class="mvc-input" required placeholder="Your full name">
					</div>
					<div class="mvc-form-group">
						<label for="email" style="color:#116944;">Email Address</label>
						<input type="email" id="email" name="email" class="mvc-input" required placeholder="you@example.com">
					</div>
					<div class="mvc-form-group">
						<label for="phone" style="color:#116944;">Phone Number</label>
						<input type="tel" id="phone" name="phone" class="mvc-input" required placeholder="10-digit mobile number">
					</div>
					<div class="mvc-form-group">
						<label for="address" style="color:#116944;">Delivery Address</label>
						<input type="text" id="address" name="address" class="mvc-input" required placeholder="House, street, area">
					</div>
					<div class="mvc-form-group">
						<label for="password" style="color:#116944;">Password</label>
						<input type="password" id="password" name="password" class="mvc-input" required minlength="4" placeholder="Create a password">
					</div>
					<button type="submit" class="mvc-btn mvc-auth-submit is-signup">Create Account &rarr;</button>
				</form>

				<p class="mvc-meta" style="margin-top:18px; text-align:center;">
					Already have an account? <a href="login.jsp" style="color:#168A5B; font-weight:700;">Sign In</a>
				</p>
			</section>
		</div>
	</main>
</body>
</html>
