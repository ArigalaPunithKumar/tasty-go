<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.tastygo.util.HtmlUtil" %>
<%
	String token = (String) request.getAttribute("token");
	boolean tokenValid = Boolean.TRUE.equals(request.getAttribute("tokenValid"));
	String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Set New Password — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body mvc-auth-page">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" style="padding-top:18px;padding-bottom:28px;">
		<div class="mvc-auth-shell" style="max-width:860px;">
			<aside class="mvc-auth-visual is-signup">
				<div>
					<span class="mvc-auth-perk">SECURITY CHECK</span>
					<h2 style="font-size:1.75rem; line-height:1.22; margin:14px 0 8px; color:#fff;">Choose a Fresh Strong Password.</h2>
					<div class="mvc-auth-dishes">
						<img class="mvc-auth-dish-ring" width="84" height="84" src="assets/images/dish-north-indian.jpg" alt="North Indian Curry">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-dessert.jpg" alt="Desserts">
						<img class="mvc-auth-dish-ring is-sm" width="68" height="68" src="assets/images/dish-burger.jpg" alt="Gourmet Burgers">
					</div>
				</div>
				<div class="mvc-auth-perks">
					<span class="mvc-auth-perk">Salted Encryption</span>
					<span class="mvc-auth-perk">Single-Use Link</span>
				</div>
			</aside>

			<section class="mvc-auth-form-panel">
				<span class="mvc-pill mvc-badge-success" style="margin-bottom:10px;">RESET PASSWORD</span>
				<h1 class="mvc-title" style="margin-bottom:18px; background:linear-gradient(135deg,#168A5B,#F47A20); -webkit-background-clip:text; color:transparent;">New Password</h1>

				<% if (error != null) { %>
					<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
				<% } %>

				<% if (tokenValid) { %>
					<form action="reset-password" method="post">
						<input type="hidden" name="token" value="<%= HtmlUtil.esc(token) %>">
						<div class="mvc-form-group">
							<label for="new-pass" style="color:#116944;">New Password</label>
							<input type="password" id="new-pass" name="password" class="mvc-input" required minlength="4" placeholder="Enter new password">
						</div>
						<div class="mvc-form-group">
							<label for="conf-pass" style="color:#116944;">Confirm New Password</label>
							<input type="password" id="conf-pass" name="confirmPassword" class="mvc-input" required minlength="4" placeholder="Re-enter new password">
						</div>
						<button type="submit" class="mvc-btn mvc-auth-submit is-signup">Update Password &rarr;</button>
					</form>
				<% } else { %>
					<div class="mvc-alert-error">This password reset link is invalid or expired.</div>
					<a href="forgot-password" class="mvc-btn mvc-auth-submit">Request New Reset Link &rarr;</a>
				<% } %>
			</section>
		</div>
	</main>
</body>
</html>
