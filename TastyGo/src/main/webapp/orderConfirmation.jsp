<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.tastygo.model.Order, com.tastygo.model.Payment, com.tastygo.model.User, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	Order lastOrder = (Order) session.getAttribute("lastOrder");
	Payment lastPayment = (Payment) session.getAttribute("lastPayment");
	User assignedRider = (User) session.getAttribute("assignedRider");
	if (lastOrder == null) {
		response.sendRedirect("orders");
		return;
	}
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Order Confirmed — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
	<link rel="stylesheet" href="assets/vendor/leaflet/leaflet.css?v=20261217m">
	<style>
		.oc-stage {
			position: relative;
			overflow: hidden;
		}
		.oc-burst-wrap {
			position: relative;
			width: 108px;
			height: 108px;
			margin: 0 auto 18px;
			display: grid;
			place-items: center;
		}
		.oc-pulse-ring {
			position: absolute;
			inset: 0;
			border-radius: 50%;
			background: rgba(22, 138, 91, 0.16);
			animation: ocPulse 1.8s ease-out infinite;
		}
		@keyframes ocPulse {
			0% { transform: scale(0.82); opacity: 0.9; }
			100% { transform: scale(1.42); opacity: 0; }
		}
		.oc-svg {
			width: 88px;
			height: 88px;
			position: relative;
			z-index: 2;
		}
		.oc-circle {
			stroke: #168A5B;
			stroke-width: 4;
			fill: #E9F7F1;
			stroke-dasharray: 240;
			stroke-dashoffset: 240;
			animation: ocDrawCircle 0.65s ease-out forwards;
		}
		.oc-check {
			stroke: #168A5B;
			stroke-width: 5;
			stroke-linecap: round;
			stroke-linejoin: round;
			fill: none;
			stroke-dasharray: 70;
			stroke-dashoffset: 70;
			animation: ocDrawCheck 0.45s 0.4s cubic-bezier(0.22, 1, 0.36, 1) forwards;
		}
		@keyframes ocDrawCircle { to { stroke-dashoffset: 0; } }
		@keyframes ocDrawCheck { to { stroke-dashoffset: 0; } }

		.oc-confetti-layer {
			pointer-events: none;
			position: absolute;
			inset: 0;
			overflow: hidden;
		}
		.oc-dot {
			position: absolute;
			width: 9px;
			height: 9px;
			border-radius: 3px;
			opacity: 0;
		}
		.oc-timeline {
			display: grid;
			grid-template-columns: repeat(4, 1fr);
			gap: 8px;
			margin: 22px 0;
			text-align: center;
		}
		.oc-step {
			padding: 10px 6px;
			border-radius: 12px;
			background: var(--color-surface-muted, #F5EFE8);
			font-size: 0.78rem;
			font-weight: 600;
			color: var(--color-text-secondary, #6F625C);
		}
		.oc-step.active {
			background: rgba(22, 138, 91, 0.14);
			color: #116944;
			border: 1px solid rgba(22, 138, 91, 0.35);
		}
		@media (prefers-reduced-motion: reduce) {
			.oc-pulse-ring, .oc-circle, .oc-check { animation: none !important; stroke-dashoffset: 0 !important; }
		}
	</style>
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<div class="mvc-panel oc-stage" style="max-width:660px; margin:20px auto; text-align:center;">
			<div class="oc-confetti-layer" id="oc-confetti-layer" aria-hidden="true"></div>

			<div class="oc-burst-wrap" id="oc-burst-wrap">
				<div class="oc-pulse-ring"></div>
				<svg class="oc-svg" viewBox="0 0 88 88" aria-hidden="true">
					<circle class="oc-circle" cx="44" cy="44" r="38"></circle>
					<path class="oc-check" d="M27 45 L39 57 L62 32"></path>
				</svg>
			</div>

			<span class="mvc-pill mvc-pill-veg" style="margin-bottom:10px;">ORDER CONFIRMED &bull; +25 TASTYPOINTS</span>
			<h1 class="mvc-title" id="oc-heading">Order #<%= lastOrder.getOrderId() %> Placed!</h1>
			<p class="mvc-subtitle" style="margin-bottom:18px;">
				Kitchen <strong><%= HtmlUtil.esc(lastOrder.getRestaurantName() != null ? lastOrder.getRestaurantName() : "TastyGo Partner") %></strong>
				has received your order and payment.
			</p>

			<div class="oc-timeline">
				<div class="oc-step active">&#10003; Placed</div>
				<div class="oc-step">Preparing</div>
				<div class="oc-step">Out for Delivery</div>
				<div class="oc-step">Delivered</div>
			</div>

			<div style="text-align:left; background:var(--color-surface-muted); padding:18px; border-radius:14px; margin-bottom:22px;">
				<p style="margin:6px 0;"><strong>Order Status:</strong> <%= HtmlUtil.esc(lastOrder.getStatus()) %></p>
				<p style="margin:6px 0;"><strong>Total Paid:</strong> &#8377;<%= String.format("%.2f", lastOrder.getTotalAmount()) %></p>
				<p style="margin:6px 0;"><strong>Payment Mode:</strong> <%= HtmlUtil.esc(lastOrder.getPaymentMode()) %>
					<% if (lastPayment != null) { %>
						(<%= HtmlUtil.esc(lastPayment.getPaymentStatus()) %> &bull; Ref: <code><%= HtmlUtil.esc(lastPayment.getTransactionRef()) %></code>)
					<% } %>
				</p>
				<p style="margin:6px 0;"><strong>Deliver To:</strong> <%= HtmlUtil.esc(lastOrder.getDeliveryAddress()) %></p>
				<% if (lastOrder.getCookingRequests() != null && !lastOrder.getCookingRequests().isEmpty()) { %>
					<p style="margin:6px 0;"><strong>Cooking Request:</strong> <%= HtmlUtil.esc(lastOrder.getCookingRequests()) %></p>
				<% } %>
				<% if (assignedRider != null) { %>
					<p style="margin:6px 0;"><strong>Delivery Partner:</strong> <%= HtmlUtil.esc(assignedRider.getFullName()) %> (<%= HtmlUtil.esc(assignedRider.getPhone()) %>)</p>
				<% } %>
			</div>

			<section class="tg-live-tracking-widget" data-order-id="<%= lastOrder.getOrderId() %>" style="text-align:left;background:#fff;border:1px solid var(--color-border);border-radius:16px;padding:18px;margin-bottom:22px;">
				<div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:10px;">
					<div>
						<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:4px;">
							<span class="mvc-pill mvc-pill-veg tg-track-status-badge"><%= HtmlUtil.esc(lastOrder.getStatus()) %></span>
							<span class="mvc-meta tg-track-sync-time" style="font-size:0.76rem;color:#168A5B;font-weight:600;">Connecting...</span>
						</div>
						<div class="tg-track-headline" style="font-weight:700;font-size:1rem;">Loading live route...</div>
					</div>
					<div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;">
						<span class="mvc-pill mvc-badge-danger tg-chat-unread-badge" hidden>0</span>
						<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-track-min-btn" aria-expanded="true">Minimize</button>
						<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-track-max-btn">Maximize</button>
					</div>
				</div>

				<div class="tg-live-tracking-body" style="margin-top:12px;">
					<div class="tg-step-bar">
						<div class="tg-step-pill" data-step="PLACED">Placed</div>
						<div class="tg-step-pill" data-step="ACCEPTED">Accepted</div>
						<div class="tg-step-pill" data-step="PREPARING">Preparing</div>
						<div class="tg-step-pill" data-step="READY">Ready</div>
						<div class="tg-step-pill" data-step="PICKED_UP">Picked Up</div>
						<div class="tg-step-pill" data-step="ON_THE_WAY">On the Way</div>
					</div>

					<div style="background:#FFFBF7;border:1px solid var(--color-border);border-radius:14px;padding:12px;margin-bottom:12px;">
						<svg viewBox="0 0 640 230" width="100%" style="display:block;max-height:220px;" role="img" aria-label="Live delivery route">
							<defs>
								<linearGradient id="ocRouteGrad" x1="0" y1="0" x2="1" y2="0">
									<stop offset="0%" stop-color="#D9381E"/>
									<stop offset="100%" stop-color="#168A5B"/>
								</linearGradient>
							</defs>
							<rect x="0" y="0" width="640" height="230" rx="14" fill="#FFFBF7"/>
							<path d="M 40 90 L 600 90 M 40 165 L 600 165 M 210 20 L 210 210 M 430 20 L 430 210" stroke="#EFE6DD" stroke-width="2"/>
							<path d="M 95 178 Q 320 52 545 175" fill="none" stroke="#E5D9CD" stroke-width="8" stroke-linecap="round" stroke-dasharray="10 10"/>
							<path class="tg-route-active" d="M 95 178 Q 320 52 545 175" fill="none" stroke="url(#ocRouteGrad)" stroke-width="8" stroke-linecap="round" style="transition:stroke-dashoffset 0.8s ease;"/>
							<g transform="translate(95,178)">
								<circle r="16" fill="#D9381E"/>
								<text y="5" text-anchor="middle" fill="#fff" font-size="11" font-weight="700">K</text>
								<text y="32" text-anchor="middle" fill="#231A16" font-size="11" font-weight="700">Kitchen Pickup</text>
							</g>
							<g transform="translate(545,175)">
								<circle r="16" fill="#168A5B"/>
								<text y="5" text-anchor="middle" fill="#fff" font-size="11" font-weight="700">H</text>
								<text y="32" text-anchor="middle" fill="#231A16" font-size="11" font-weight="700">Your Dropoff</text>
							</g>
							<g class="tg-bike-marker" transform="translate(75,156)" style="transition:transform 0.75s cubic-bezier(.22,1,.36,1);">
								<circle cx="20" cy="22" r="20" fill="#FFFFFF" stroke="#D9381E" stroke-width="3"/>
								<circle cx="11" cy="28" r="5.5" fill="none" stroke="#231A16" stroke-width="2.2"/>
								<circle cx="29" cy="28" r="5.5" fill="none" stroke="#231A16" stroke-width="2.2"/>
								<path d="M11 28 L18 19 L25 19 L29 28 M18 19 L16 14 L21 14 M24 19 L27 14" fill="none" stroke="#D9381E" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"/>
							</g>
						</svg>
					</div>

					<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:10px;margin-bottom:12px;">
						<div style="background:var(--color-surface-muted);padding:10px 12px;border-radius:10px;">
							<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;">1. PICKUP KITCHEN</div>
							<div class="tg-track-pickup-text" style="font-weight:600;font-size:0.88rem;margin-top:3px;"><%= HtmlUtil.esc(lastOrder.getRestaurantName() != null ? lastOrder.getRestaurantName() : "TastyGo Partner") %></div>
						</div>
						<div style="background:var(--color-surface-muted);padding:10px 12px;border-radius:10px;">
							<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;">2. DELIVERY PARTNER</div>
							<div class="tg-track-rider-name" style="font-weight:600;font-size:0.88rem;margin-top:3px;"><%= assignedRider != null ? HtmlUtil.esc(assignedRider.getFullName()) : "Checking active partner..." %></div>
							<div class="tg-track-rider-origin mvc-meta" style="font-size:0.78rem;margin-top:2px;">Waiting for partner route...</div>
							<div class="tg-track-gps-pill mvc-meta" style="font-size:0.76rem;color:#168A5B;font-weight:700;margin-top:3px;">Checking GPS...</div>
						</div>
						<div style="background:var(--color-surface-muted);padding:10px 12px;border-radius:10px;">
							<div class="mvc-meta" style="font-size:0.74rem;font-weight:700;">3. YOUR DROPOFF</div>
							<div class="tg-track-dropoff-text" style="font-weight:600;font-size:0.88rem;margin-top:3px;"><%= HtmlUtil.esc(lastOrder.getDeliveryAddress()) %></div>
						</div>
					</div>

					<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:10px;">
						<span style="font-size:0.84rem;font-weight:700;color:#231A16;">Interactive Street Map (Rider &amp; Dropoff)</span>
						<div style="display:flex;gap:6px;flex-wrap:wrap;">
							<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-share-cust-gps">Share My Pin</button>
							<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-map-recenter-btn">Recenter Map</button>
							<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-osm-toggle">Hide Live Street Map</button>
						</div>
					</div>
					<div class="tg-osm-frame-wrap" style="margin-bottom:12px;border:1px solid var(--color-border);border-radius:12px;overflow:hidden;background:#fff;">
						<div class="tg-leaflet-map" style="width:100%;height:240px;display:block;"></div>
						<div class="tg-map-empty-msg mvc-meta" hidden style="padding:12px;text-align:center;"></div>
					</div>

					<div class="tg-chat-panel" style="border:1px solid var(--color-border);border-radius:14px;padding:14px;background:#fff;">
						<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap;padding-bottom:8px;border-bottom:1px solid var(--color-border);">
							<div style="display:flex;align-items:center;gap:6px;">
								<strong style="font-size:0.92rem;">Live Chat with Delivery Partner</strong>
								<span class="mvc-pill mvc-badge-success" style="font-size:0.72rem;padding:2px 8px;">Live</span>
								<span class="mvc-pill mvc-badge-danger tg-chat-unread-badge" hidden style="font-size:0.72rem;padding:2px 8px;">0</span>
							</div>
							<div style="display:flex;gap:6px;">
								<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm tg-chat-min-btn" style="font-size:0.74rem;padding:4px 9px;" aria-expanded="true">Minimize</button>
								<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm tg-chat-max-btn" style="font-size:0.74rem;padding:4px 9px;">Maximize</button>
							</div>
						</div>
						<div class="tg-chat-body" style="display:flex;flex-direction:column;margin-top:8px;">
							<div class="tg-chat-messages" style="display:flex;flex-direction:column;gap:8px;min-height:140px;max-height:190px;overflow-y:auto;padding:10px;background:#FAF6F1;border-radius:12px;margin-bottom:6px;"></div>
							<div class="tg-chat-status mvc-meta" style="font-size:0.76rem;color:#D9381E;margin-bottom:6px;"></div>
							<div style="display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px;">
								<button type="button" class="mvc-pill tg-chat-quick" style="cursor:pointer;border:1px solid var(--color-border);background:#fff;" data-msg="Please call when you arrive">Please call when you arrive</button>
								<button type="button" class="mvc-pill tg-chat-quick" style="cursor:pointer;border:1px solid var(--color-border);background:#fff;" data-msg="Leave at the security gate">Leave at the security gate</button>
							</div>
							<form class="tg-chat-form" style="display:flex;gap:8px;">
								<input type="text" class="mvc-input tg-chat-input" placeholder="Message your delivery partner..." maxlength="400" style="flex:1;">
								<button type="submit" class="mvc-btn mvc-btn-primary mvc-btn-sm">Send</button>
							</form>
						</div>
					</div>
				</div>
			</section>

			<div style="display:flex; justify-content:center; gap:12px; flex-wrap:wrap;">
				<a href="orders" class="mvc-btn mvc-btn-primary">Track in My Orders</a>
				<a href="home" class="mvc-btn mvc-btn-outline">Order More Food</a>
			</div>
		</div>
	</main>

	<script defer src="assets/vendor/leaflet/leaflet.js?v=20261217m"></script>
	<script defer src="assets/js/mvc-live-tracking.js?v=20261217n"></script>
	<script src="assets/js/vendor/gsap.min.js"></script>
	<script>
	(function () {
		const reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
		const layer = document.getElementById('oc-confetti-layer');
		if (reduced || !layer || typeof gsap === 'undefined') return;

		gsap.from('#oc-heading', { y: 18, opacity: 0, duration: 0.55, delay: 0.35, ease: 'power3.out' });
		gsap.from('.oc-step', { y: 14, opacity: 0, stagger: 0.08, duration: 0.45, delay: 0.45, ease: 'power2.out' });

		const colors = ['#D9381E', '#F49824', '#F9D65C', '#168A5B', '#6C4CF1'];
		for (let i = 0; i < 28; i++) {
			const dot = document.createElement('span');
			dot.className = 'oc-dot';
			dot.style.background = colors[i % colors.length];
			dot.style.left = '50%';
			dot.style.top = '72px';
			layer.appendChild(dot);

			const angle = (Math.PI * 2 * i) / 28 + (Math.random() * 0.3);
			const dist = 80 + Math.random() * 140;
			gsap.fromTo(
				dot,
				{ x: 0, y: 0, scale: 0.4, opacity: 1, rotation: 0 },
				{
					x: Math.cos(angle) * dist,
					y: Math.sin(angle) * dist * 0.75 + 40,
					scale: 1,
					opacity: 0,
					rotation: 180 + Math.random() * 180,
					duration: 1.2 + Math.random() * 0.5,
					delay: 0.25,
					ease: 'power3.out',
					onComplete: function () { dot.remove(); }
				}
			);
		}
	})();
	</script>
</body>
</html>
