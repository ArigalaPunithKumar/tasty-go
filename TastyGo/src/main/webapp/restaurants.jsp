<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.net.URLEncoder, java.util.List, com.tastygo.model.Menu, com.tastygo.model.Restaurant, com.tastygo.util.HtmlUtil, com.tastygo.util.RoleGuardUtil" %>
<%
	if (RoleGuardUtil.redirectIfOperationalRole(request, response)) {
		return;
	}
	List<Restaurant> restaurants = (List<Restaurant>) request.getAttribute("restaurants");
	if (restaurants == null) {
		response.sendRedirect("home");
		return;
	}
	List<Menu> filteredDishes = (List<Menu>) request.getAttribute("filteredDishes");
	String searchQuery = (String) request.getAttribute("searchQuery");
	String activeQuery = searchQuery == null ? "" : searchQuery.trim();
	boolean vegMode = Boolean.TRUE.equals(request.getAttribute("vegMode"));
	double minRating = request.getAttribute("minRating") instanceof Double ? (Double) request.getAttribute("minRating") : 0.0;
	double maxPrice = request.getAttribute("maxPrice") instanceof Double ? (Double) request.getAttribute("maxPrice") : 0.0;
	int maxDelivery = request.getAttribute("maxDelivery") instanceof Integer ? (Integer) request.getAttribute("maxDelivery") : 0;
	String sort = (String) request.getAttribute("sort");
	if (sort == null) sort = "recommended";

	String encQ = activeQuery.isEmpty() ? "" : URLEncoder.encode(activeQuery, "UTF-8");
	String baseParams = (encQ.isEmpty() ? "" : "&q=" + encQ)
			+ (minRating > 0 ? "&minRating=" + minRating : "")
			+ (maxPrice > 0 ? "&maxPrice=" + maxPrice : "")
			+ (maxDelivery > 0 ? "&maxDelivery=" + maxDelivery : "")
			+ (!"recommended".equals(sort) ? "&sort=" + URLEncoder.encode(sort, "UTF-8") : "");
	String vegToggleUrl = "home?vegOnly=" + (!vegMode) + baseParams;
	String rating45Url = "home?vegOnly=" + vegMode + (minRating >= 4.5 ? "" : "&minRating=4.5")
			+ (maxPrice > 0 ? "&maxPrice=" + maxPrice : "")
			+ (maxDelivery > 0 ? "&maxDelivery=" + maxDelivery : "")
			+ (encQ.isEmpty() ? "" : "&q=" + encQ) + (!"recommended".equals(sort) ? "&sort=" + sort : "");
	String under199Url = "home?vegOnly=" + vegMode + (maxPrice == 199.0 ? "" : "&maxPrice=199")
			+ (minRating > 0 ? "&minRating=" + minRating : "")
			+ (maxDelivery > 0 ? "&maxDelivery=" + maxDelivery : "")
			+ (encQ.isEmpty() ? "" : "&q=" + encQ) + (!"recommended".equals(sort) ? "&sort=" + sort : "");
	String fastDelUrl = "home?vegOnly=" + vegMode + (maxDelivery == 25 ? "" : "&maxDelivery=25")
			+ (minRating > 0 ? "&minRating=" + minRating : "")
			+ (maxPrice > 0 ? "&maxPrice=" + maxPrice : "")
			+ (encQ.isEmpty() ? "" : "&q=" + encQ) + (!"recommended".equals(sort) ? "&sort=" + sort : "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>TastyGo — Fresh Food Delivery</title>
	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Manrope:wght@500;600;700;800&display=swap" rel="stylesheet">
	<link rel="stylesheet" href="assets/css/tokens.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/components.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/mvc.css?v=20261217m">
	<link rel="stylesheet" href="assets/css/cinematic-welcome.css?v=2">
	<style>
		.veg-toggle-btn {
			display: inline-flex;
			align-items: center;
			gap: 10px;
			padding: 8px 16px;
			border-radius: 999px;
			text-decoration: none;
			font-weight: 700;
			font-size: 0.86rem;
			border: 2px solid <%= vegMode ? "#168A5B" : "#D9CCC0" %>;
			background: <%= vegMode ? "rgba(22, 138, 91, 0.14)" : "#FFFFFF" %>;
			color: <%= vegMode ? "#116944" : "#231A16" %>;
			transition: all 0.18s ease;
		}
		.veg-toggle-track {
			width: 38px;
			height: 22px;
			border-radius: 999px;
			background: <%= vegMode ? "#168A5B" : "#C9BEB4" %>;
			position: relative;
			transition: background 0.18s ease;
		}
		.veg-toggle-thumb {
			width: 16px;
			height: 16px;
			border-radius: 50%;
			background: #fff;
			position: absolute;
			top: 3px;
			left: <%= vegMode ? "19px" : "3px" %>;
			transition: left 0.18s ease;
			box-shadow: 0 2px 6px rgba(0,0,0,0.2);
		}
		.tg-filter-bar {
			display: flex;
			align-items: center;
			justify-content: space-between;
			gap: 12px;
			flex-wrap: wrap;
			margin-bottom: 20px;
			padding: 14px 18px;
			background: #FFFFFF;
			border: 1px solid var(--color-border, #EAE1D8);
			border-radius: 16px;
			box-shadow: 0 4px 16px rgba(35, 26, 22, 0.04);
		}
		.tg-filter-chips {
			display: flex;
			align-items: center;
			gap: 8px;
			flex-wrap: wrap;
		}
		.tg-chip-link {
			display: inline-flex;
			align-items: center;
			gap: 6px;
			padding: 8px 14px;
			border-radius: 999px;
			font-size: 0.85rem;
			font-weight: 600;
			text-decoration: none;
			border: 1px solid var(--color-border-strong, #D9CCC0);
			background: #FFFFFF;
			color: var(--color-text, #231A16);
			transition: all 0.16s ease;
		}
		.tg-chip-link:hover {
			border-color: var(--color-primary, #D9381E);
			color: var(--color-primary, #D9381E);
		}
		.tg-chip-link.active {
			background: var(--color-primary, #D9381E);
			border-color: var(--color-primary, #D9381E);
			color: #FFFFFF;
		}
		@keyframes tgCardFadeUp {
			from { opacity: 0; transform: translateY(14px) scale(0.98); }
			to { opacity: 1; transform: translateY(0) scale(1); }
		}
		@keyframes tgShimmer {
			0% { background-position: -400px 0; }
			100% { background-position: 400px 0; }
		}
		.tg-skel-grid {
			display: none;
			grid-template-columns: repeat(auto-fill, minmax(min(270px, 100%), 1fr));
			gap: 20px;
			margin-bottom: 24px;
		}
		.tg-skel-card {
			height: 295px;
			border-radius: 18px;
			background: linear-gradient(90deg, #F3ECE5 25%, #FAF6F1 50%, #F3ECE5 75%);
			background-size: 800px 100%;
			animation: tgShimmer 1.1s infinite linear;
			border: 1px solid var(--color-border, #EAE1D8);
		}
		.tg-card-anim {
			animation: tgCardFadeUp 0.42s cubic-bezier(0.22, 1, 0.36, 1) both;
		}
		@media (prefers-reduced-motion: reduce) {
			.tg-card-anim, .tg-skel-card { animation: none !important; }
		}
	</style>
</head>
<body class="mvc-body">
	<section id="cinematic-welcome-root" class="cinematic-welcome" data-cw-mode="mvc" hidden aria-label="Featured Food Welcome Showcase"></section>

	<%@ include file="/WEB-INF/includes/mvc-navbar.jspf" %>

	<main class="mvc-container" id="restaurants-grid">
		<section class="mvc-panel tg-hero-panel" style="margin-bottom:22px; background:linear-gradient(125deg, #271F1C 0%, #5B1E14 55%, #D9381E 100%); color:#FAF5F0; border:none;">
			<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:20px;">
				<div style="max-width:640px;">
					<span class="mvc-pill" style="background:rgba(249, 214, 92, 0.22); color:#F9D65C; margin-bottom:10px;">HOT &amp; FRESH EVERY DAY</span>
					<h1 class="mvc-title" style="color:#fff; font-size:2rem; margin-bottom:8px;">Delicious Meals, Delivered to Your Doorstep</h1>
					<p style="margin:0; color:rgba(250,245,240,0.86); line-height:1.55;">
						Explore biryanis, artisan pizzas, crispy dosas, and chef specials from top kitchens near you.
					</p>
				</div>
				<div style="display:flex; gap:10px; flex-wrap:wrap;">
					<a href="home?vegOnly=<%= vegMode %>" class="mvc-btn <%= activeQuery.isEmpty() ? "mvc-btn-primary" : "mvc-btn-outline" %>" style="<%= activeQuery.isEmpty() ? "" : "color:#fff;border-color:rgba(255,255,255,0.4);background:transparent;" %>">All Kitchens</a>
					<a href="home?q=Biryani&vegOnly=<%= vegMode %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="color:#fff;border-color:rgba(255,255,255,0.35);background:rgba(255,255,255,0.08);">Biryani</a>
					<a href="home?q=North+Indian&vegOnly=<%= vegMode %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="color:#fff;border-color:rgba(255,255,255,0.35);background:rgba(255,255,255,0.08);">North Indian</a>
					<a href="home?q=Pizza&vegOnly=<%= vegMode %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="color:#fff;border-color:rgba(255,255,255,0.35);background:rgba(255,255,255,0.08);">Pizza</a>
					<a href="home?q=South+Indian&vegOnly=<%= vegMode %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="color:#fff;border-color:rgba(255,255,255,0.35);background:rgba(255,255,255,0.08);">Dosa &amp; South Indian</a>
					<a href="home?q=Burger&vegOnly=<%= vegMode %>" class="mvc-btn mvc-btn-outline mvc-btn-sm" style="color:#fff;border-color:rgba(255,255,255,0.35);background:rgba(255,255,255,0.08);">Burgers</a>
				</div>
			</div>
		</section>

		<!-- Multi-Filter & Sort Toolbar -->
		<div class="tg-filter-bar">
			<div class="tg-filter-chips">
				<a href="<%= vegToggleUrl %>" class="veg-toggle-btn tg-filter-trigger" id="veg-mode-toggle" role="switch" aria-checked="<%= vegMode %>">
					<span style="display:inline-block;width:12px;height:12px;border:2px solid #168A5B;border-radius:3px;position:relative;">
						<span style="display:block;width:6px;height:6px;background:#168A5B;border-radius:50%;margin:1px auto;"></span>
					</span>
					<span>Pure Veg</span>
					<span class="veg-toggle-track"><span class="veg-toggle-thumb"></span></span>
					<span><%= vegMode ? "ON" : "OFF" %></span>
				</a>

				<a href="<%= rating45Url %>" class="tg-chip-link tg-filter-trigger <%= minRating >= 4.5 ? "active" : "" %>">
					&#9733; Ratings 4.5+
				</a>

				<a href="<%= under199Url %>" class="tg-chip-link tg-filter-trigger <%= maxPrice == 199.0 ? "active" : "" %>">
					Under &#8377;199
				</a>

				<a href="<%= fastDelUrl %>" class="tg-chip-link tg-filter-trigger <%= maxDelivery == 25 ? "active" : "" %>">
					Fast Delivery (&le; 25m)
				</a>

				<% if (vegMode || minRating > 0 || maxPrice > 0 || maxDelivery > 0 || !activeQuery.isEmpty()) { %>
					<a href="home?vegOnly=false" class="tg-chip-link tg-filter-trigger" style="border-style:dashed;">Clear All</a>
				<% } %>
			</div>

			<form action="home" method="get" style="display:flex;align-items:center;gap:8px;">
				<% if (!activeQuery.isEmpty()) { %><input type="hidden" name="q" value="<%= HtmlUtil.esc(activeQuery) %>"><% } %>
				<input type="hidden" name="vegOnly" value="<%= vegMode %>">
				<% if (minRating > 0) { %><input type="hidden" name="minRating" value="<%= minRating %>"><% } %>
				<% if (maxPrice > 0) { %><input type="hidden" name="maxPrice" value="<%= maxPrice %>"><% } %>
				<% if (maxDelivery > 0) { %><input type="hidden" name="maxDelivery" value="<%= maxDelivery %>"><% } %>
				<label for="sort-select" class="mvc-meta" style="font-weight:600;">Sort:</label>
				<select id="sort-select" name="sort" class="mvc-select" style="width:auto;padding:7px 12px;" onchange="showRestaurantSkeleton();this.form.submit();">
					<option value="recommended" <%= "recommended".equalsIgnoreCase(sort) ? "selected" : "" %>>Recommended</option>
					<option value="rating" <%= "rating".equalsIgnoreCase(sort) ? "selected" : "" %>>Rating: High to Low</option>
					<option value="delivery" <%= "delivery".equalsIgnoreCase(sort) ? "selected" : "" %>>Fastest Delivery</option>
				</select>
			</form>
		</div>

		<!-- Skeleton Shimmer Loading Grid (briefly shown during filter transitions) -->
		<div id="restaurants-skeleton" class="tg-skel-grid" aria-hidden="true">
			<div class="tg-skel-card"></div>
			<div class="tg-skel-card"></div>
			<div class="tg-skel-card"></div>
			<div class="tg-skel-card"></div>
		</div>

		<div id="restaurants-live-section">
			<div class="mvc-page-head">
				<div>
					<h2 class="mvc-title">
						<%= !activeQuery.isEmpty() ? "Results for \"" + HtmlUtil.esc(activeQuery) + "\"" : (vegMode ? "Pure Veg Kitchens (" + restaurants.size() + ")" : "Restaurants Serving Now (" + restaurants.size() + ")") %>
					</h2>
					<p class="mvc-subtitle">
						<%= vegMode ? "Pure Veg filter active: showing 100% vegetarian kitchens and veg dishes." : "Choose your favourite neighbourhood restaurant and order freshly prepared meals." %>
					</p>
				</div>
			</div>

			<% if (restaurants.isEmpty()) { %>
				<div class="mvc-panel">
					<h3>No kitchens match the selected filters</h3>
					<p class="mvc-meta">Try resetting Rating, Under &#8377;199, or Pure Veg filters.</p>
					<a href="home?vegOnly=false" class="mvc-btn mvc-btn-primary mvc-btn-sm">Reset Filters</a>
				</div>
			<% } else { %>
				<div class="mvc-grid">
					<% int rIdx = 0;
					   for (Restaurant r : restaurants) {
						String dbImagePath = r.getImagePath();
						String imgSrc = (dbImagePath != null && !dbImagePath.trim().isEmpty())
								? dbImagePath.trim()
								: "assets/images/dish-biryani.jpg";
					%>
						<article class="mvc-card tg-card-anim" style="animation-delay:<%= (rIdx * 55) %>ms;">
							<a href="menu?restaurantId=<%= r.getRestaurantId() %>" style="display:block; overflow:hidden;">
								<img class="mvc-card-img"
									src="<%= HtmlUtil.esc(imgSrc) %>"
									alt="<%= HtmlUtil.esc(r.getName()) %>"
									onerror="this.onerror=null;this.src='assets/images/dish-biryani.jpg';">
							</a>
							<div class="mvc-card-body">
								<div style="display:flex; justify-content:space-between; align-items:center; gap:8px;">
									<h3 class="mvc-card-title"><%= HtmlUtil.esc(r.getName()) %></h3>
									<span class="mvc-rating">&#9733; <%= r.getRating() %></span>
								</div>
								<p class="mvc-meta"><%= HtmlUtil.esc(r.getCuisineType()) %></p>
								<p class="mvc-meta"><%= r.getDeliveryTime() %> mins &bull; <%= HtmlUtil.esc(r.getAddress()) %></p>
								<div style="margin-top:auto; padding-top:10px; display:flex; justify-content:space-between; align-items:center;">
									<span class="mvc-pill <%= r.isActive() ? "mvc-pill-veg" : "" %>"><%= r.isActive() ? "Open Now" : "Closed" %></span>
									<a href="menu?restaurantId=<%= r.getRestaurantId() %>" class="mvc-btn mvc-btn-primary mvc-btn-sm">View Menu &rarr;</a>
								</div>
							</div>
						</article>
					<% rIdx++; } %>
				</div>
			<% } %>

			<!-- Filtered Dishes Section (shows Veg / Under 199 / Matching Dishes dynamically) -->
			<% if (filteredDishes != null && !filteredDishes.isEmpty() && (vegMode || maxPrice > 0 || !activeQuery.isEmpty())) { %>
				<div class="mvc-page-head" style="margin-top:34px;">
					<div>
						<h2 class="mvc-title">Matching Dishes (<%= filteredDishes.size() %>)</h2>
						<p class="mvc-subtitle">
							<%= vegMode ? "Showing only vegetarian dishes" : "Dishes matching your active filters" %><%= maxPrice > 0 ? " under Rs." + (int) maxPrice : "" %>.
						</p>
					</div>
				</div>
				<div class="mvc-grid">
					<% int dIdx = 0;
					   for (Menu d : filteredDishes) {
					%>
						<article class="mvc-card tg-card-anim" style="animation-delay:<%= (dIdx * 45) %>ms;">
							<img class="mvc-card-img" src="<%= HtmlUtil.esc(d.getImagePath()) %>" alt="<%= HtmlUtil.esc(d.getItemName()) %>" style="height:155px;">
							<div class="mvc-card-body">
								<div style="display:flex;justify-content:space-between;align-items:center;">
									<span class="mvc-pill <%= d.isVeg() ? "mvc-pill-veg" : "mvc-pill-nonveg" %>"><%= d.isVeg() ? "VEG" : "NON-VEG" %></span>
									<span class="mvc-meta"><%= HtmlUtil.esc(d.getCategory()) %></span>
								</div>
								<h3 class="mvc-card-title"><%= HtmlUtil.esc(d.getItemName()) %></h3>
								<p class="mvc-meta"><%= HtmlUtil.esc(d.getDescription()) %></p>
								<div style="margin-top:auto;padding-top:10px;display:flex;justify-content:space-between;align-items:center;">
									<strong>&#8377;<%= String.format("%.2f", d.getPrice()) %></strong>
									<a href="menu?restaurantId=<%= d.getRestaurantId() %>" class="mvc-btn mvc-btn-outline mvc-btn-sm">Order from Kitchen &rarr;</a>
								</div>
							</div>
						</article>
					<% dIdx++; } %>
				</div>
			<% } %>
		</div>
	</main>

	<script>
		function showRestaurantSkeleton() {
			var skel = document.getElementById('restaurants-skeleton');
			var live = document.getElementById('restaurants-live-section');
			if (skel && live) {
				skel.style.display = 'grid';
				live.style.opacity = '0.35';
			}
		}
		document.querySelectorAll('.tg-filter-trigger').forEach(function (el) {
			el.addEventListener('click', showRestaurantSkeleton);
		});
	</script>
	<script defer src="assets/js/vendor/gsap.min.js"></script>
	<script defer src="assets/js/cinematic-welcome.js?v=4"></script>
</body>
</html>
