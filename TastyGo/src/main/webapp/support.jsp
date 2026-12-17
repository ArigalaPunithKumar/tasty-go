<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map, com.tastygo.model.Order, com.tastygo.model.SupportMessage, com.tastygo.model.SupportTicket, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	List<SupportTicket> tickets = (List<SupportTicket>) request.getAttribute("tickets");
	Map<Integer, List<SupportMessage>> messagesMap = (Map<Integer, List<SupportMessage>>) request.getAttribute("messagesMap");
	List<Order> orders = (List<Order>) request.getAttribute("orders");
	if (tickets == null) {
		response.sendRedirect("support");
		return;
	}
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Help &amp; Support Tickets — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<h1 class="mvc-title">Customer Support &amp; Tickets</h1>
		<p class="mvc-subtitle" style="margin-bottom:24px;">Raise an issue to the Admin Support Desk and track live responses.</p>

		<div class="mvc-cart-layout">
			<section style="display:flex; flex-direction:column; gap:16px;">
				<% if (tickets.isEmpty()) { %>
					<div class="mvc-panel">
						<h3>No support tickets yet</h3>
						<p class="mvc-meta">Need help with an order? Raise a ticket using the form on the right.</p>
					</div>
				<% } else { for (SupportTicket t : tickets) {
					List<SupportMessage> msgs = messagesMap != null ? messagesMap.get(t.getTicketId()) : null;
				%>
					<article class="mvc-panel">
						<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px; margin-bottom:8px;">
							<h2 class="mvc-card-title">#<%= t.getTicketId() %> &mdash; <%= HtmlUtil.esc(t.getSubject()) %></h2>
							<div style="display:flex; gap:6px;">
								<span class="mvc-pill"><%= HtmlUtil.esc(t.getPriority()) %></span>
								<span class="mvc-pill <%= "OPEN".equalsIgnoreCase(t.getStatus()) ? "mvc-pill-nonveg" : "mvc-pill-veg" %>"><%= HtmlUtil.esc(t.getStatus()) %></span>
							</div>
						</div>
						<p class="mvc-meta">
							<%= t.getOrderId() > 0 ? "Order #" + t.getOrderId() + " &bull; " : "" %>Created: <%= t.getCreatedAt() %>
						</p>
						<% if (t.getProofImagePath() != null && !t.getProofImagePath().trim().isEmpty()) { %>
							<div style="margin-top:10px;">
								<div class="mvc-meta" style="font-weight:600;margin-bottom:4px;">Uploaded Complaint Proof:</div>
								<a href="<%= HtmlUtil.esc(t.getProofImagePath()) %>" target="_blank" rel="noopener">
									<img src="<%= HtmlUtil.esc(t.getProofImagePath()) %>" alt="Complaint proof" style="max-width:220px;max-height:150px;border-radius:10px;border:1px solid var(--color-border);object-fit:cover;">
								</a>
							</div>
						<% } %>
						<% if (msgs != null && !msgs.isEmpty()) { %>
							<div style="margin-top:12px; display:flex; flex-direction:column; gap:8px; background:var(--color-surface-muted); padding:12px; border-radius:12px;">
								<% for (SupportMessage m : msgs) { %>
									<div style="font-size:0.88rem;">
										<strong><%= HtmlUtil.esc(m.getSenderName() != null ? m.getSenderName() : "User") %> (<%= HtmlUtil.esc(m.getSenderRole()) %>):</strong>
										<span><%= HtmlUtil.esc(m.getMessage()) %></span>
									</div>
								<% } %>
							</div>
						<% } %>
						<form action="support" method="post" style="margin-top:10px; display:flex; gap:8px;">
							<input type="hidden" name="action" value="reply">
							<input type="hidden" name="ticketId" value="<%= t.getTicketId() %>">
							<input type="text" name="message" class="mvc-input" placeholder="Send follow-up message..." required>
							<button type="submit" class="mvc-btn mvc-btn-outline mvc-btn-sm">Reply</button>
						</form>
					</article>
				<% } } %>
			</section>

			<aside class="mvc-panel">
				<h2 class="mvc-card-title" style="margin-bottom:14px;">Raise a Support Ticket</h2>
				<form action="support" method="post" enctype="multipart/form-data">
					<div class="mvc-form-group">
						<label>Subject *</label>
						<input type="text" name="subject" class="mvc-input" required placeholder="e.g. Missing item or delivery delay">
					</div>
					<div class="mvc-form-group">
						<label>Related Order (Optional)</label>
						<select name="orderId" class="mvc-select">
							<option value="0">General Query</option>
							<% if (orders != null) { for (Order o : orders) { %>
								<option value="<%= o.getOrderId() %>">Order #<%= o.getOrderId() %> (&#8377;<%= String.format("%.2f", o.getTotalAmount()) %>)</option>
							<% } } %>
						</select>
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
						<label>Upload Complaint Proof Image (Optional)</label>
						<input type="file" name="proofImage" accept="image/*" class="mvc-input" style="padding:8px;">
					</div>
					<div class="mvc-form-group">
						<label>Message *</label>
						<textarea name="message" rows="3" class="mvc-textarea" required placeholder="Describe how our team can help..."></textarea>
					</div>
					<button type="submit" class="mvc-btn mvc-btn-primary" style="width:100%;">Submit Ticket to Admin</button>
				</form>
			</aside>
		</div>
	</main>
</body>
</html>
