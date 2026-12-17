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
	String resetOk = request.getParameter("reset");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Login — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body mvc-auth-page">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" style="padding-top:18px;padding-bottom:28px;">
		<div class="mvc-auth-shell" style="max-width:860px;">
			<aside class="mvc-auth-visual">
				<div>
					<span class="mvc-auth-perk">HOT &amp; FRESH EVERY ORDER</span>
					<h2 style="font-size:1.75rem; line-height:1.22; margin:14px 0 8px; color:#fff;">Cravings Made Colourful &amp; Fast.</h2>
					<div class="mvc-auth-dishes">
						<img class="mvc-auth-dish-ring" width="84" height="84" src="assets/images/dish-biryani.jpg" alt="Hyderabadi Dum Biryani">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-pizza.jpg" alt="Wood-Fired Pizza">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-south-indian.jpg" alt="Crispy Masala Dosa">
					</div>
				</div>
				<div class="mvc-auth-perks">
					<span class="mvc-auth-perk">Live Rider Map</span>
					<span class="mvc-auth-perk">Custom Spice Notes</span>
					<span class="mvc-auth-perk">Express Delivery</span>
				</div>
			</aside>

			<section class="mvc-auth-form-panel">
				<span class="mvc-pill mvc-badge-warn" style="margin-bottom:10px;">WELCOME BACK</span>
				<h1 class="mvc-title" style="margin-bottom:22px; background:linear-gradient(135deg,#D9381E,#F47A20); -webkit-background-clip:text; color:transparent;">Sign In to TastyGo</h1>

				<% if (error != null) { %>
					<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
				<% } else if ("success".equals(resetOk)) { %>
					<div class="mvc-alert-success">Password updated! Sign in with your new password.</div>
				<% } %>

				<form action="login" method="post">
					<div class="mvc-form-group">
						<label for="email" style="color:#9A2814;">Email Address</label>
						<input type="email" id="email" name="email" class="mvc-input" required placeholder="you@example.com">
					</div>
					<div class="mvc-form-group">
						<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
							<label for="password" style="color:#9A2814;margin-bottom:0;">Password</label>
							<a href="forgot-password" style="font-size:0.84rem;font-weight:700;color:#D9381E;text-decoration:none;">Forgot Password?</a>
						</div>
						<input type="password" id="password" name="password" class="mvc-input" required placeholder="Enter password">
					</div>
					<button type="submit" class="mvc-btn mvc-auth-submit">Sign In &rarr;</button>
				</form>

				<p class="mvc-meta" style="margin-top:20px; text-align:center;">
					New to TastyGo? <a href="signup.jsp" style="color:#D9381E; font-weight:700;">Create Customer Account</a>
				</p>
			</section>
		</div>
	</main>
</body>
</html>
