<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.tastygo.model.Cart, com.tastygo.model.CartItem, com.tastygo.model.User, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	User user = (User) session.getAttribute("user");
	Cart cart = (Cart) session.getAttribute("cart");
	if (user == null) {
		response.sendRedirect("login.jsp");
		return;
	}
	if (cart == null || cart.isEmpty()) {
		response.sendRedirect("cart.jsp");
		return;
	}
	double itemTotal = cart.getTotalPrice();
	double gst = Math.round(itemTotal * 0.05 * 100.0) / 100.0;
	double delivery = itemTotal >= 499.0 ? 0.0 : 29.0;
	double grandTotal = itemTotal + gst + delivery;
	String error = (String) request.getAttribute("error");
	Integer onlineRidersObj = (Integer) request.getAttribute("onlineRiders");
	int onlineRiders = (onlineRidersObj != null) ? onlineRidersObj : 1;
	User activeRider = (User) request.getAttribute("activeRider");
	String checkoutToken = (String) session.getAttribute("checkoutToken");
	if (checkoutToken == null) {
		checkoutToken = java.util.UUID.randomUUID().toString();
		session.setAttribute("checkoutToken", checkoutToken);
	}
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>Checkout — TastyGo</title>
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/base.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/components.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/pages.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
</head>
<body class="mvc-body">
	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container">
		<div style="margin-bottom:20px;">
			<a href="cart.jsp" class="mvc-meta" style="text-decoration:none;">&larr; Back to Cart</a>
			<h1 class="mvc-title" style="margin-top:6px;">Complete Your Order</h1>
			<p class="mvc-subtitle">Use live GPS location or fill in your doorstep details, delivery preferences, coupon, and payment method.</p>
		</div>

		<% if (error != null) { %>
			<div class="mvc-alert-error"><%= HtmlUtil.esc(error) %></div>
		<% } %>

		<% if (onlineRiders <= 0) { %>
			<div class="mvc-alert-error" style="font-weight:700;">
				No delivery partner is available right now. Ordering is paused until a delivery partner comes online.
			</div>
		<% } else if (activeRider != null) { %>
			<div class="mvc-alert-success" style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
				<span><strong>Delivery Partner Ready:</strong> <%= HtmlUtil.esc(activeRider.getFullName()) %> (<%= onlineRiders %> partner<%= onlineRiders == 1 ? "" : "s" %> online)</span>
				<span>Avg pickup in 20–30 mins</span>
			</div>
		<% } %>

		<form id="mvc-checkout-form" action="checkout" method="post" class="checkout-grid">
			<input type="hidden" name="checkoutToken" value="<%= HtmlUtil.esc(checkoutToken) %>">
			<input type="hidden" id="liveCoords" name="liveCoords" value="">

			<div style="display:flex;flex-direction:column;gap:20px;">
				<!-- Step 1: Address + Live Location -->
				<section class="mvc-panel">
					<div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px;margin-bottom:16px;">
						<h2 class="mvc-card-title" style="margin:0;">1. Delivery Address &amp; Live Location</h2>
						<button type="button" id="detect-location-btn" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="border-color:var(--color-primary);color:var(--color-primary);">
							&#128205; Use Live Location
						</button>
					</div>

					<div id="live-location-status" class="mvc-meta" style="margin-bottom:12px;display:none;padding:10px 12px;border-radius:10px;background:var(--color-surface-muted);"></div>

					<div class="mvc-form-group">
						<label>Address Label</label>
						<div style="display:flex;gap:10px;flex-wrap:wrap;">
							<label class="chip active" style="cursor:pointer;">
								<input type="radio" name="addressType" value="Home" checked style="display:none;"> Home
							</label>
							<label class="chip" style="cursor:pointer;">
								<input type="radio" name="addressType" value="Work" style="display:none;"> Work
							</label>
							<label class="chip" style="cursor:pointer;">
								<input type="radio" name="addressType" value="Other" style="display:none;"> Other
							</label>
						</div>
					</div>

					<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:12px;">
						<div class="mvc-form-group">
							<label for="contactPhone">Contact Phone *</label>
							<input id="contactPhone" name="contactPhone" type="tel" class="mvc-input" required value="<%= HtmlUtil.esc(user.getPhone()) %>" placeholder="+91 98765 43210">
						</div>
						<div class="mvc-form-group">
							<label for="houseNo">House / Flat / Door No. *</label>
							<input id="houseNo" name="houseNo" type="text" class="mvc-input" required placeholder="e.g., Flat 302, Sai Arcade">
						</div>
						<div class="mvc-form-group" style="grid-column:1/-1;">
							<label for="street">Street / Locality / Area *</label>
							<input id="street" name="street" type="text" class="mvc-input" required value="<%= HtmlUtil.esc(user.getAddress()) %>" placeholder="e.g., 12th Main, Indiranagar">
						</div>
						<div class="mvc-form-group">
							<label for="landmark">Landmark</label>
							<input id="landmark" name="landmark" type="text" class="mvc-input" placeholder="e.g., Opposite Metro Station">
						</div>
						<div class="mvc-form-group">
							<label for="city">City *</label>
							<input id="city" name="city" type="text" class="mvc-input" required placeholder="e.g., Bengaluru">
						</div>
						<div class="mvc-form-group">
							<label for="pinCode">Postal / PIN Code *</label>
							<input id="pinCode" name="pinCode" type="text" class="mvc-input" required pattern="[0-9]{5,6}" placeholder="e.g., 560038">
						</div>
					</div>
				</section>

				<!-- Step 2: Delivery Preferences & Tip -->
				<section class="mvc-panel">
					<h2 class="mvc-card-title" style="margin-bottom:14px;">2. Delivery Preferences &amp; Tip</h2>
					<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:12px;margin-bottom:14px;">
						<label class="selectable-card selected" style="cursor:pointer;">
							<input type="radio" name="deliveryMode" value="STANDARD" checked style="margin-right:8px;">
							<strong>Standard Delivery</strong>
							<div class="mvc-meta" style="margin-top:4px;">Fresh arrival in 25–30 mins</div>
						</label>
						<label class="selectable-card" style="cursor:pointer;">
							<input type="radio" name="deliveryMode" value="SCHEDULED" style="margin-right:8px;">
							<strong>Scheduled Delivery</strong>
							<div class="mvc-meta" style="margin-top:4px;">Choose a later time window</div>
						</label>
					</div>

					<div id="scheduled-slot-group" class="mvc-form-group" style="display:none;">
						<label for="scheduledSlot">Select Time Window</label>
						<select id="scheduledSlot" name="scheduledSlot" class="mvc-select">
							<option value="Today, 7:30 PM - 8:00 PM">Today, 7:30 PM - 8:00 PM</option>
							<option value="Today, 8:30 PM - 9:00 PM">Today, 8:30 PM - 9:00 PM</option>
							<option value="Tomorrow, 1:00 PM - 1:30 PM">Tomorrow, 1:00 PM - 1:30 PM</option>
						</select>
					</div>

					<label style="display:flex;align-items:center;justify-content:space-between;padding:12px 14px;border:1px solid var(--color-border);border-radius:12px;margin-bottom:14px;cursor:pointer;">
						<div>
							<div class="fw-600">Contactless Doorstep Delivery</div>
							<div class="mvc-meta">Delivery partner leaves the sealed order safely at your door</div>
						</div>
						<input type="checkbox" name="contactless" value="true">
					</label>

					<div class="mvc-form-group">
						<label for="cookingRequests">Cooking Requests for Kitchen</label>
						<input id="cookingRequests" name="cookingRequests" type="text" class="mvc-input"
							value="<%= HtmlUtil.esc(cart.getCookingRequests()) %>"
							placeholder="e.g., Less spicy, extra raita, no onion/garlic">
					</div>

					<div class="mvc-form-group">
						<label for="deliveryInstructions">Instructions for Delivery Partner</label>
						<input id="deliveryInstructions" name="deliveryInstructions" type="text" class="mvc-input" placeholder="e.g., Do not ring bell, call on arrival">
					</div>

					<div class="mvc-form-group" style="margin-bottom:0;">
						<label>Tip Your Delivery Partner (100% goes to rider)</label>
						<input type="hidden" id="tipAmountInput" name="tipAmount" value="0">
						<div style="display:flex;gap:8px;flex-wrap:wrap;" id="tip-chips">
							<button type="button" class="chip active" data-tip="0">No Tip</button>
							<button type="button" class="chip" data-tip="20">&#8377;20</button>
							<button type="button" class="chip" data-tip="30">&#8377;30</button>
							<button type="button" class="chip" data-tip="50">&#8377;50</button>
						</div>
					</div>
				</section>

				<!-- Step 3: Coupon & Payment Method -->
				<section class="mvc-panel">
					<h2 class="mvc-card-title" style="margin-bottom:14px;">3. Coupon &amp; Payment Method</h2>

					<div class="mvc-form-group">
						<label for="couponCode">Promo Code (Try <code>TASTY50</code> or <code>WELCOME20</code>)</label>
						<div style="display:flex;gap:8px;">
							<input id="couponCode" name="couponCode" type="text" class="mvc-input" placeholder="Enter coupon code">
							<button type="button" id="apply-coupon-btn" class="mvc-btn mvc-btn-outline">Apply</button>
						</div>
						<div id="coupon-feedback" class="mvc-meta" style="margin-top:6px;"></div>
					</div>

					<div style="display:flex;flex-direction:column;gap:10px;margin-top:14px;">
						<label class="selectable-card selected" style="display:flex;align-items:flex-start;gap:12px;cursor:pointer;">
							<input type="radio" name="paymentMode" value="UPI" checked style="margin-top:4px;">
							<div style="flex:1;">
								<div class="fw-700">UPI (GPay, PhonePe, Paytm)</div>
								<div class="mvc-meta">Instant verification &bull; Zero fee</div>
								<input type="text" id="upi-id" class="mvc-input" style="margin-top:8px;" placeholder="yourname@upi" value="">
							</div>
						</label>
						<label class="selectable-card" style="display:flex;align-items:flex-start;gap:12px;cursor:pointer;">
							<input type="radio" name="paymentMode" value="CARD" style="margin-top:4px;">
							<div>
								<div class="fw-700">Credit / Debit Card</div>
								<div class="mvc-meta">Card credentials are encrypted and never stored on our servers</div>
							</div>
						</label>
						<label class="selectable-card" style="display:flex;align-items:flex-start;gap:12px;cursor:pointer;">
							<input type="radio" name="paymentMode" value="NET_BANKING" style="margin-top:4px;">
							<div>
								<div class="fw-700">Net Banking</div>
								<div class="mvc-meta">All major Indian banks supported</div>
							</div>
						</label>
						<label class="selectable-card" style="display:flex;align-items:flex-start;gap:12px;cursor:pointer;">
							<input type="radio" name="paymentMode" value="WALLET" style="margin-top:4px;">
							<div>
								<div class="fw-700">Digital Wallet</div>
								<div class="mvc-meta">TastyGo Pay / Amazon Pay</div>
							</div>
						</label>
						<label class="selectable-card" style="display:flex;align-items:flex-start;gap:12px;cursor:pointer;">
							<input type="radio" name="paymentMode" value="COD" style="margin-top:4px;">
							<div>
								<div class="fw-700">Cash on Delivery</div>
								<div class="mvc-meta">Pay cash or scan QR on arrival</div>
							</div>
						</label>
					</div>
				</section>
			</div>

			<!-- Sticky Order Summary -->
			<aside class="mvc-panel" style="position:sticky;top:88px;">
				<h2 class="mvc-card-title" style="margin-bottom:12px;">Order Summary (<%= cart.getTotalItems() %> items)</h2>
				<% for (CartItem item : cart.getItems().values()) { %>
					<div style="margin-bottom:10px;padding-bottom:8px;border-bottom:1px dashed var(--color-border);">
						<div style="display:flex;justify-content:space-between;font-size:0.9rem;">
							<span><%= item.getQuantity() %>&times; <%= HtmlUtil.esc(item.getName()) %></span>
							<span>&#8377;<%= String.format("%.2f", item.getTotalPrice()) %></span>
						</div>
						<input type="text" name="cookingRequest_<%= item.getItemId() %>" class="mvc-input"
							value="<%= HtmlUtil.esc(item.getCookingRequest()) %>"
							placeholder="Cooking request for <%= HtmlUtil.esc(item.getName()) %>..."
							style="margin-top:6px;padding:6px 10px;font-size:0.8rem;">
					</div>
				<% } %>
				<hr style="border:none;border-top:1px solid var(--color-border);margin:12px 0;">
				<div style="display:flex;justify-content:space-between;margin-bottom:6px;" class="mvc-meta">
					<span>Item Subtotal</span>
					<span>&#8377;<%= String.format("%.2f", itemTotal) %></span>
				</div>
				<div id="sum-discount-row" style="display:none;justify-content:space-between;margin-bottom:6px;color:var(--color-success);font-size:0.88rem;font-weight:600;">
					<span>Coupon Discount</span>
					<span id="sum-discount-val">-&#8377;0.00</span>
				</div>
				<div style="display:flex;justify-content:space-between;margin-bottom:6px;" class="mvc-meta">
					<span>GST (5%)</span>
					<span id="sum-gst-val">&#8377;<%= String.format("%.2f", gst) %></span>
				</div>
				<div style="display:flex;justify-content:space-between;margin-bottom:6px;" class="mvc-meta">
					<span>Delivery Fee</span>
					<span><%= delivery == 0 ? "FREE" : "&#8377;" + String.format("%.2f", delivery) %></span>
				</div>
				<div id="sum-tip-row" style="display:none;justify-content:space-between;margin-bottom:6px;" class="mvc-meta">
					<span>Partner Tip</span>
					<span id="sum-tip-val">&#8377;0.00</span>
				</div>
				<hr style="border:none;border-top:1px solid var(--color-border);margin:12px 0;">
				<div style="display:flex;justify-content:space-between;font-weight:800;font-size:1.15rem;margin-bottom:16px;">
					<span>Grand Total</span>
					<span id="sum-grand-val">&#8377;<%= String.format("%.2f", grandTotal) %></span>
				</div>
				<button type="submit" id="place-order-btn" class="mvc-btn mvc-btn-primary" style="width:100%;padding:13px 18px;font-size:1rem;" <%= onlineRiders <= 0 ? "disabled" : "" %>>
					<%= onlineRiders <= 0 ? "No Delivery Partner Available" : ("Confirm &amp; Pay &#8377;<span id=\"btn-grand-val\">" + String.format("%.2f", grandTotal) + "</span>") %>
				</button>
				<p class="mvc-meta" style="text-align:center;margin-top:10px;font-size:0.78rem;">
					Protected by ACID MySQL InnoDB transaction
				</p>
			</aside>
		</form>
	</main>

	<script>
	(function () {
		const subtotal = <%= String.format(java.util.Locale.US, "%.2f", itemTotal) %>;
		const deliveryFee = <%= String.format(java.util.Locale.US, "%.2f", delivery) %>;
		let discount = 0;
		let tip = 0;

		function recalc() {
			const taxable = Math.max(0, subtotal - discount);
			const gst = Math.round(taxable * 0.05 * 100) / 100;
			const grand = Math.round((taxable + gst + deliveryFee + tip) * 100) / 100;

			const discRow = document.getElementById('sum-discount-row');
			const discVal = document.getElementById('sum-discount-val');
			if (discRow && discVal) {
				discRow.style.display = discount > 0 ? 'flex' : 'none';
				discVal.innerHTML = '-&#8377;' + discount.toFixed(2);
			}
			const tipRow = document.getElementById('sum-tip-row');
			const tipVal = document.getElementById('sum-tip-val');
			if (tipRow && tipVal) {
				tipRow.style.display = tip > 0 ? 'flex' : 'none';
				tipVal.innerHTML = '&#8377;' + tip.toFixed(2);
			}
			document.getElementById('sum-gst-val').innerHTML = '&#8377;' + gst.toFixed(2);
			document.getElementById('sum-grand-val').innerHTML = '&#8377;' + grand.toFixed(2);
			document.getElementById('btn-grand-val').textContent = grand.toFixed(2);
		}

		// Address Type chips
		document.querySelectorAll('input[name="addressType"]').forEach(function (r) {
			r.addEventListener('change', function () {
				document.querySelectorAll('input[name="addressType"]').forEach(function (x) {
					x.parentElement.classList.toggle('active', x.checked);
				});
			});
		});

		// Delivery Mode toggle
		document.querySelectorAll('input[name="deliveryMode"]').forEach(function (r) {
			r.addEventListener('change', function () {
				document.querySelectorAll('input[name="deliveryMode"]').forEach(function (x) {
					x.closest('.selectable-card').classList.toggle('selected', x.checked);
				});
				document.getElementById('scheduled-slot-group').style.display =
					r.value === 'SCHEDULED' && r.checked ? 'block' : 'none';
			});
		});

		// Payment Method selection highlight
		document.querySelectorAll('input[name="paymentMode"]').forEach(function (r) {
			r.addEventListener('change', function () {
				document.querySelectorAll('input[name="paymentMode"]').forEach(function (x) {
					x.closest('.selectable-card').classList.toggle('selected', x.checked);
				});
			});
		});

		// Tip selection
		document.querySelectorAll('#tip-chips [data-tip]').forEach(function (btn) {
			btn.addEventListener('click', function () {
				tip = Number(btn.dataset.tip) || 0;
				document.getElementById('tipAmountInput').value = String(tip);
				document.querySelectorAll('#tip-chips [data-tip]').forEach(function (b) {
					b.classList.toggle('active', b === btn);
				});
				recalc();
			});
		});

		// Coupon validation preview
		document.getElementById('apply-coupon-btn').addEventListener('click', function () {
			const code = (document.getElementById('couponCode').value || '').trim().toUpperCase();
			const fb = document.getElementById('coupon-feedback');
			if (code === 'TASTY50') {
				if (subtotal >= 299) {
					discount = 50;
					fb.style.color = '#168A5B';
					fb.textContent = 'Applied TASTY50: Rs.50.00 saved!';
				} else {
					discount = 0;
					fb.style.color = '#C93246';
					fb.textContent = 'Minimum order Rs.299 required for TASTY50.';
				}
			} else if (code === 'WELCOME20') {
				if (subtotal >= 199) {
					discount = Math.min(100, Math.round(subtotal * 0.20 * 100) / 100);
					fb.style.color = '#168A5B';
					fb.textContent = 'Applied WELCOME20: 20% off!';
				} else {
					discount = 0;
					fb.style.color = '#C93246';
					fb.textContent = 'Minimum order Rs.199 required for WELCOME20.';
				}
			} else {
				discount = 0;
				fb.style.color = '#C93246';
				fb.textContent = code ? 'Invalid coupon code. Try TASTY50 or WELCOME20.' : '';
			}
			recalc();
		});

		// Browser Geolocation (Live Location)
		const locBtn = document.getElementById('detect-location-btn');
		const locStatus = document.getElementById('live-location-status');
		if (locBtn) {
			locBtn.addEventListener('click', function () {
				if (!navigator.geolocation) {
					locStatus.style.display = 'block';
					locStatus.textContent = 'Geolocation is not supported by your browser.';
					return;
				}
				locBtn.disabled = true;
				locStatus.style.display = 'block';
				locStatus.textContent = 'Detecting your live GPS coordinates...';

				navigator.geolocation.getCurrentPosition(
					async function (pos) {
						const lat = pos.coords.latitude.toFixed(5);
						const lon = pos.coords.longitude.toFixed(5);
						document.getElementById('liveCoords').value = lat + ',' + lon;
						locStatus.textContent = 'GPS locked: ' + lat + ', ' + lon + '. Resolving address...';

						try {
							const resp = await fetch('https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=' + lat + '&lon=' + lon);
							if (resp.ok) {
								const data = await resp.json();
								const addr = data.address || {};
								const streetParts = [addr.road, addr.suburb || addr.neighbourhood].filter(Boolean);
								if (streetParts.length) {
									document.getElementById('street').value = streetParts.join(', ');
								}
								if (addr.city || addr.town || addr.state_district) {
									document.getElementById('city').value = addr.city || addr.town || addr.state_district;
								}
								if (addr.postcode) {
									document.getElementById('pinCode').value = addr.postcode.replace(/\D/g, '').slice(0, 6);
								}
								locStatus.textContent =  (data.display_name || (lat + ', ' + lon));
							} else {
								locStatus.textContent = 'Live GPS coordinates attached (' + lat + ', ' + lon + ').';
							}
						} catch (_) {
							locStatus.textContent = 'Live GPS coordinates attached (' + lat + ', ' + lon + ').';
						} finally {
							locBtn.disabled = false;
						}
					},
					function (err) {
						locBtn.disabled = false;
						locStatus.textContent = 'Could not access live location (' + err.message + '). You can enter your address manually.';
					},
					{ enableHighAccuracy: true, timeout: 8000 }
				);
			});

			if (navigator.permissions && navigator.geolocation) {
				navigator.permissions.query({ name: 'geolocation' }).then(function (perm) {
					if (perm.state === 'granted' && !document.getElementById('liveCoords').value) {
						navigator.geolocation.getCurrentPosition(function (pos) {
							const lat = pos.coords.latitude.toFixed(5);
							const lon = pos.coords.longitude.toFixed(5);
							document.getElementById('liveCoords').value = lat + ',' + lon;
							locStatus.style.display = 'block';
							locStatus.textContent = 'Live dropoff GPS ready (' + lat + ', ' + lon + ') — delivery partner will see your pin on the live map.';
						}, function () {}, { maximumAge: 30000, timeout: 5000 });
					}
				}).catch(function () {});
			}
		}

		// Prevent duplicate submissions
		document.getElementById('mvc-checkout-form').addEventListener('submit', function () {
			const btn = document.getElementById('place-order-btn');
			btn.disabled = true;
			btn.textContent = 'Processing Secure Payment...';
		});
	})();
	</script>
</body>
</html>
