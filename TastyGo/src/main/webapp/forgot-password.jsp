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
	String success = (String) request.getAttribute("success");
	String submittedEmail = (String) request.getAttribute("submittedEmail");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Forgot Password — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body mvc-auth-page">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" style="padding-top:18px;padding-bottom:28px;">
		<div class="mvc-auth-shell" style="max-width:860px;">
			<aside class="mvc-auth-visual">
				<div>
					<span class="mvc-auth-perk">ACCOUNT RECOVERY</span>
					<h2 style="font-size:1.75rem; line-height:1.22; margin:14px 0 8px; color:#fff;">Reset Your Password via Email.</h2>
					<div class="mvc-auth-dishes">
						<img class="mvc-auth-dish-ring" width="84" height="84" src="assets/images/dish-biryani.jpg" alt="Hyderabadi Dum Biryani">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-pizza.jpg" alt="Wood-Fired Pizza">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-south-indian.jpg" alt="Crispy Masala Dosa">
					</div>
				</div>
				<div class="mvc-auth-perks">
					<span class="mvc-auth-perk">30-Min Secure Link</span>
					<span class="mvc-auth-perk">Instant Email</span>
				</div>
			</aside>

			<section class="mvc-auth-form-panel">
				<span class="mvc-pill mvc-badge-warn" style="margin-bottom:10px;">FORGOT PASSWORD</span>
				<h1 class="mvc-title" style="margin-bottom:18px; background:linear-gradient(135deg,#D9381E,#F47A20); -webkit-background-clip:text; color:transparent;">Recover Access</h1>

				<% if (error != null) { %>
					<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
				<% } %>
				<% if (success != null) { %>
					<div class="mvc-alert-success"><%= HtmlUtil.esc(success) %></div>
				<% } %>

				<form action="forgot-password" method="post">
					<div class="mvc-form-group">
						<label for="reset-email" style="color:#9A2814;">Registered Email Address</label>
						<input type="email" id="reset-email" name="email" class="mvc-input" required
							value="<%= HtmlUtil.esc(submittedEmail) %>" placeholder="you@example.com">
					</div>
					<button type="submit" class="mvc-btn mvc-auth-submit">Send Password Reset Mail &rarr;</button>
				</form>

				<p class="mvc-meta" style="margin-top:20px; text-align:center;">
					Remembered your password? <a href="login.jsp" style="color:#D9381E; font-weight:700;">Back to Login</a>
				</p>
			</section>
		</div>
	</main>
</body>
</html>
