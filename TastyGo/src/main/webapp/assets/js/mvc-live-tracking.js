(function () {
  'use strict';

  function injectTrackingStyles() {
    if (document.getElementById('tg-live-tracking-styles')) return;
    var style = document.createElement('style');
    style.id = 'tg-live-tracking-styles';
    style.textContent = [
      '.tg-live-tracking-widget.is-minimized .tg-live-tracking-body { display: none !important; }',
      '.tg-live-tracking-widget.is-minimized { padding-bottom: 14px !important; }',
      '.tg-live-tracking-widget.is-maximized {',
      '  position: fixed !important; inset: 16px !important; z-index: 1200 !important;',
      '  margin: 0 !important; overflow-y: auto !important; background: #fff !important;',
      '  box-shadow: 0 24px 64px rgba(17, 13, 28, 0.35) !important; border-radius: 22px !important;',
      '  padding: 22px !important; display: flex; flex-direction: column;',
      '}',
      '.tg-live-tracking-widget.is-maximized .tg-leaflet-map { height: 360px !important; }',
      '.tg-live-tracking-widget.is-maximized .tg-chat-messages { max-height: 360px !important; }',
      '.tg-chat-panel.is-chat-minimized .tg-chat-body { display: none !important; }',
      '.tg-chat-panel.is-chat-maximized {',
      '  position: fixed !important; inset: 0 !important; margin: auto !important;',
      '  width: min(680px, calc(100vw - 28px)) !important; height: min(84vh, 660px) !important;',
      '  z-index: 1260 !important; background: #fff !important; border-radius: 22px !important;',
      '  padding: 20px !important; box-shadow: 0 28px 72px rgba(17, 13, 28, 0.38) !important;',
      '  display: flex !important; flex-direction: column !important;',
      '}',
      '.tg-chat-panel.is-chat-maximized .tg-chat-body { flex: 1 !important; min-height: 0 !important; }',
      '.tg-chat-panel.is-chat-maximized .tg-chat-messages { flex: 1 !important; max-height: none !important; min-height: 0 !important; }',
      '.tg-track-backdrop { position: fixed; inset: 0; background: rgba(18, 14, 24, 0.62); z-index: 1190; backdrop-filter: blur(3px); }',
      '.tg-step-bar { display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 6px; margin-bottom: 12px; }',
      '@media (max-width: 720px) { .tg-step-bar { grid-template-columns: repeat(3, minmax(0, 1fr)); } }',
      '.tg-step-pill { text-align: center; font-size: 0.72rem; font-weight: 700; padding: 6px 8px; border-radius: 999px; border: 1px solid #E7DDD4; background: #FAF6F1; color: #7C6E66; transition: all 0.25s ease; }',
      '.tg-step-pill.is-done { background: #E9F7F1; border-color: #168A5B; color: #168A5B; }',
      '.tg-step-pill.is-current { background: #D9381E; border-color: #D9381E; color: #fff; box-shadow: 0 4px 12px rgba(217, 56, 30, 0.25); }',
      '.tg-leaflet-map { width: 100%; height: 260px; border-radius: 14px; border: 1px solid #E5D9CD; background: #F5EFE8; z-index: 1; }',
      '@media (max-width: 640px) { .tg-leaflet-map { height: 215px; } }',
      '.tg-map-pin-bike { background: #231A16; border: 3px solid #F9D65C; border-radius: 50%; width: 38px; height: 38px; display: flex; align-items: center; justify-content: center; box-shadow: 0 6px 16px rgba(0,0,0,0.32); }',
      '.tg-map-pin-home { background: #168A5B; border: 3px solid #FFFFFF; color: #FFFFFF; font-weight: 800; font-size: 11px; border-radius: 999px; padding: 4px 10px; box-shadow: 0 6px 16px rgba(22,138,91,0.35); white-space: nowrap; }',
      '.tg-map-pin-kitchen { background: #D9381E; border: 3px solid #FFFFFF; color: #FFFFFF; font-weight: 800; font-size: 11px; border-radius: 999px; padding: 4px 9px; box-shadow: 0 6px 16px rgba(217,56,30,0.35); white-space: nowrap; }',
      '.tg-map-pin-rider-tag { background: #D9381E; border: 2px solid #FFFFFF; color: #FFFFFF; font-weight: 700; font-size: 10px; border-radius: 999px; padding: 2px 7px; margin-top: 2px; white-space: nowrap; }',
      '@keyframes tgPulseDot { 0%, 100% { transform: scale(1); opacity: 1; } 50% { transform: scale(1.45); opacity: 0.5; } }',
      '.tg-live-dot { display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #168A5B; margin-right: 6px; animation: tgPulseDot 1.6s infinite; }'
    ].join('\n');
    document.head.appendChild(style);
  }

  var STAGES = ['PLACED', 'ACCEPTED', 'PREPARING', 'READY', 'PICKED_UP', 'ON_THE_WAY', 'DELIVERED'];

  function statusToProgress(status, data) {
    var s = (status || 'PLACED').toUpperCase();
    var base = 0.05;
    if (s === 'DELIVERED') return 1.0;
    if (s === 'ON_THE_WAY') base = 0.72;
    else if (s === 'PICKED_UP') base = 0.50;
    else if (s === 'READY') base = 0.36;
    else if (s === 'PREPARING') base = 0.24;
    else if (s === 'ACCEPTED') base = 0.14;

    if ((s === 'PICKED_UP' || s === 'ON_THE_WAY') && data && typeof data.distanceKm === 'number') {
      var gpsProgress = Math.max(0.50, Math.min(0.96, 0.96 - (data.distanceKm / 8.0) * 0.44));
      return Math.max(base, gpsProgress);
    }
    return base;
  }

  function statusHeadline(status, orderId, data) {
    var s = (status || 'PLACED').toUpperCase();
    var prefix = 'Order #' + orderId + ' \u2022 ';
    if (s === 'DELIVERED') return prefix + 'Delivered to your doorstep';
    if (s === 'ON_THE_WAY') {
      if (data && typeof data.etaMinutes === 'number') {
        return prefix + 'On the way (~' + data.etaMinutes + ' mins away)';
      }
      return prefix + 'Delivery partner is on the way';
    }
    if (s === 'PICKED_UP') return prefix + 'Picked up from kitchen, heading to you';
    if (s === 'READY') return prefix + 'Packed and ready for pickup';
    if (s === 'PREPARING') return prefix + 'Kitchen is preparing your order';
    if (s === 'ACCEPTED') return prefix + 'Kitchen accepted your order';
    return prefix + 'Order confirmed, awaiting kitchen';
  }

  function routePoint(t) {
    var p0 = { x: 95, y: 178 };
    var p1 = { x: 320, y: 52 };
    var p2 = { x: 545, y: 175 };
    var mt = 1 - t;
    var x = mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x;
    var y = mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y;
    var dx = 2 * mt * (p1.x - p0.x) + 2 * t * (p2.x - p1.x);
    var dy = 2 * mt * (p1.y - p0.y) + 2 * t * (p2.y - p1.y);
    var deg = Math.atan2(dy, dx) * (180 / Math.PI);
    return { x: x, y: y, deg: Math.max(-18, Math.min(18, deg)) };
  }

  var geocodeCache = {};

  function cleanAddressForGeocode(raw) {
    if (!raw) return '';
    return String(raw)
      .replace(/\[[^\]]*\]/g, ' ')
      .replace(/\|.*$/g, ' ')
      .replace(/\(Near [^)]*\)/gi, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  function geocodeAddressOnce(rawAddress, callback) {
    var cleaned = cleanAddressForGeocode(rawAddress);
    if (!cleaned || cleaned.length < 4) return;
    if (Object.prototype.hasOwnProperty.call(geocodeCache, cleaned)) {
      if (geocodeCache[cleaned]) callback(geocodeCache[cleaned]);
      return;
    }
    geocodeCache[cleaned] = null;
    fetch('https://nominatim.openstreetmap.org/search?format=json&limit=1&q=' + encodeURIComponent(cleaned))
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (list) {
        if (list && list.length && list[0].lat && list[0].lon) {
          var coords = { lat: Number(list[0].lat), lng: Number(list[0].lon) };
          geocodeCache[cleaned] = coords;
          callback(coords);
        }
      })
      .catch(function () {});
  }

  function escapeHtml(s) {
    return String(s || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;');
  }

  function getBackdrop() {
    var bd = document.getElementById('tg-track-backdrop');
    if (!bd) {
      bd = document.createElement('div');
      bd.id = 'tg-track-backdrop';
      bd.className = 'tg-track-backdrop';
      bd.hidden = true;
      document.body.appendChild(bd);
    }
    return bd;
  }

  function initWidget(root) {
    var orderId = root.getAttribute('data-order-id');
    if (!orderId) return;

    var isChatOnly = root.getAttribute('data-chat-only') === 'true';
    var isRiderMap = root.getAttribute('data-rider-map') === 'true';
    var statusBadge = root.querySelector('.tg-track-status-badge');
    var headlineEl = root.querySelector('.tg-track-headline');
    var pickupTextEl = root.querySelector('.tg-track-pickup-text');
    var dropoffTextEl = root.querySelector('.tg-track-dropoff-text');
    var riderNameEl = root.querySelector('.tg-track-rider-name');
    var riderOriginEl = root.querySelector('.tg-track-rider-origin');
    var gpsPillEl = root.querySelector('.tg-track-gps-pill');
    var syncTimeEl = root.querySelector('.tg-track-sync-time');
    var bikeGroup = root.querySelector('.tg-bike-marker');
    var activeRoutePath = root.querySelector('.tg-route-active');
    var osmToggleBtn = root.querySelector('.tg-osm-toggle');
    var osmFrameWrap = root.querySelector('.tg-osm-frame-wrap');
    var mapEl = root.querySelector('.tg-leaflet-map');
    var mapEmptyMsg = root.querySelector('.tg-map-empty-msg');
    var shareCustPinBtn = root.querySelector('.tg-share-cust-gps');
    var shareRiderPinBtn = root.querySelector('.tg-share-rider-gps');
    var recenterBtn = root.querySelector('.tg-map-recenter-btn');
    var minBtn = root.querySelector('.tg-track-min-btn');
    var maxBtn = root.querySelector('.tg-track-max-btn');
    var unreadBadges = root.querySelectorAll('.tg-chat-unread-badge');
    var stepPills = root.querySelectorAll('.tg-step-pill');

    var chatPanel = root.classList.contains('tg-chat-panel') ? root : root.querySelector('.tg-chat-panel');
    var chatMinBtn = root.querySelector('.tg-chat-min-btn');
    var chatMaxBtn = root.querySelector('.tg-chat-max-btn');
    var chatBox = root.querySelector('.tg-chat-messages');
    var chatForm = root.querySelector('.tg-chat-form');
    var chatInput = root.querySelector('.tg-chat-input');
    var chatStatusEl = root.querySelector('.tg-chat-status');

    var latestTrackData = null;
    var lastRenderedMsgKey = '';
    var seenLastMsgId = 0;
    var unreadCount = 0;
    var chatPolling = false;
    var trackPolling = false;

    // Leaflet dual-pin live street map state
    var leafletMap = null;
    var riderMarker = null;
    var customerMarker = null;
    var kitchenMarker = null;
    var routeLine = null;
    var mapFittedOnce = false;
    var geocodedCustCoords = null;
    var geocodedKitchenCoords = null;
    var lastCustGeocodeAddr = '';
    var lastKitchenGeocodeAddr = '';

    function resetUnreadBadges() {
      unreadCount = 0;
      Array.prototype.forEach.call(unreadBadges, function (b) {
        b.hidden = true;
        b.textContent = '0';
      });
    }

    function refreshMapSize() {
      if (leafletMap) {
        setTimeout(function () {
          leafletMap.invalidateSize();
        }, 120);
      }
    }

    function updateMinimizeState(minimized) {
      root.classList.toggle('is-minimized', minimized);
      if (minimized && root.classList.contains('is-maximized')) {
        updateMaximizeState(false);
      }
      if (minBtn) {
        minBtn.textContent = minimized ? 'Expand' : 'Minimize';
        minBtn.setAttribute('aria-expanded', String(!minimized));
      }
      if (!minimized) {
        resetUnreadBadges();
        refreshMapSize();
        if (chatBox) {
          chatBox.scrollTop = chatBox.scrollHeight;
        }
      }
    }

    function updateMaximizeState(maximized) {
      var backdrop = getBackdrop();
      if (maximized && root.classList.contains('is-minimized')) {
        updateMinimizeState(false);
      }
      root.classList.toggle('is-maximized', maximized);
      backdrop.hidden = !maximized && !(chatPanel && chatPanel.classList.contains('is-chat-maximized'));
      if (maxBtn) {
        maxBtn.textContent = maximized ? 'Restore Size' : 'Maximize';
      }
      if (maximized && osmFrameWrap && osmFrameWrap.hidden && osmToggleBtn) {
        osmFrameWrap.hidden = false;
        osmToggleBtn.textContent = 'Hide Live Street Map';
        if (latestTrackData) updateRouteVisual(latestTrackData);
      }
      refreshMapSize();
    }

    if (minBtn) {
      minBtn.addEventListener('click', function () {
        updateMinimizeState(!root.classList.contains('is-minimized'));
      });
    }
    if (maxBtn) {
      maxBtn.addEventListener('click', function () {
        updateMaximizeState(!root.classList.contains('is-maximized'));
      });
      getBackdrop().addEventListener('click', function () {
        if (root.classList.contains('is-maximized')) {
          updateMaximizeState(false);
        }
      });
      document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && root.classList.contains('is-maximized')) {
          updateMaximizeState(false);
        }
      });
    }

    function updateChatMinimizeState(minimized) {
      if (!chatPanel) return;
      chatPanel.classList.toggle('is-chat-minimized', minimized);
      if (minimized && chatPanel.classList.contains('is-chat-maximized')) {
        updateChatMaximizeState(false);
      }
      if (chatMinBtn) {
        chatMinBtn.textContent = minimized ? 'Expand' : 'Minimize';
        chatMinBtn.setAttribute('aria-expanded', String(!minimized));
      }
      if (!minimized) {
        resetUnreadBadges();
        if (chatBox) {
          chatBox.scrollTop = chatBox.scrollHeight;
        }
      }
    }

    function updateChatMaximizeState(maximized) {
      if (!chatPanel) return;
      var backdrop = getBackdrop();
      if (maximized && chatPanel.classList.contains('is-chat-minimized')) {
        updateChatMinimizeState(false);
      }
      chatPanel.classList.toggle('is-chat-maximized', maximized);
      backdrop.hidden = !maximized && !root.classList.contains('is-maximized');
      if (chatMaxBtn) {
        chatMaxBtn.textContent = maximized ? 'Restore' : 'Maximize';
      }
      if (maximized && chatBox) {
        chatBox.scrollTop = chatBox.scrollHeight;
      }
    }

    if (chatMinBtn) {
      chatMinBtn.addEventListener('click', function () {
        updateChatMinimizeState(!chatPanel.classList.contains('is-chat-minimized'));
      });
    }
    if (chatMaxBtn) {
      chatMaxBtn.addEventListener('click', function () {
        updateChatMaximizeState(!chatPanel.classList.contains('is-chat-maximized'));
      });
      getBackdrop().addEventListener('click', function () {
        if (chatPanel && chatPanel.classList.contains('is-chat-maximized')) {
          updateChatMaximizeState(false);
        }
      });
      document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && chatPanel && chatPanel.classList.contains('is-chat-maximized')) {
          updateChatMaximizeState(false);
        }
      });
    }

    function updateStepPills(status) {
      if (!stepPills || !stepPills.length) return;
      var normalized = (status || 'PLACED').toUpperCase();
      var idx = STAGES.indexOf(normalized);
      Array.prototype.forEach.call(stepPills, function (pill) {
        var sIdx = STAGES.indexOf((pill.getAttribute('data-step') || '').toUpperCase());
        pill.classList.remove('is-done', 'is-current');
        if (sIdx >= 0 && idx >= 0) {
          if (sIdx < idx || normalized === 'DELIVERED') {
            pill.classList.add('is-done');
          } else if (sIdx === idx) {
            pill.classList.add('is-current');
          }
        }
      });
    }

    function buildBikeIcon(labelText) {
      return window.L.divIcon({
        className: 'tg-bike-div-icon',
        iconSize: [44, 54],
        iconAnchor: [22, 22],
        html: '<div style="display:flex;flex-direction:column;align-items:center;">'
          + '<div class="tg-map-pin-bike">'
          + '<svg viewBox="0 0 36 36" width="22" height="22" aria-hidden="true">'
          + '<circle cx="9" cy="24" r="4.5" fill="none" stroke="#FFFFFF" stroke-width="2.4"/>'
          + '<circle cx="27" cy="24" r="4.5" fill="none" stroke="#FFFFFF" stroke-width="2.4"/>'
          + '<path d="M9 24 L16 14 L23 14 L27 24 M16 14 L14 9 L19 9" fill="none" stroke="#F9D65C" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'
          + '</svg></div>'
          + '<span class="tg-map-pin-rider-tag">' + escapeHtml(labelText) + '</span>'
          + '</div>'
      });
    }

    function buildCustomerIcon(labelText) {
      return window.L.divIcon({
        className: 'tg-home-div-icon',
        iconSize: [120, 28],
        iconAnchor: [60, 14],
        html: '<div class="tg-map-pin-home">' + escapeHtml(labelText) + '</div>'
      });
    }

    function buildKitchenIcon(labelText) {
      return window.L.divIcon({
        className: 'tg-kitchen-div-icon',
        iconSize: [110, 28],
        iconAnchor: [55, 14],
        html: '<div class="tg-map-pin-kitchen">' + escapeHtml(labelText) + '</div>'
      });
    }

    function fitMapToMarkers(forceFit) {
      if (!leafletMap || !window.L) return;
      var pts = [];
      if (riderMarker) pts.push(riderMarker.getLatLng());
      if (customerMarker) pts.push(customerMarker.getLatLng());
      if (kitchenMarker) pts.push(kitchenMarker.getLatLng());
      if (!pts.length) return;
      if (pts.length === 1) {
        if (!mapFittedOnce || forceFit) {
          leafletMap.setView(pts[0], 15);
          mapFittedOnce = true;
        }
      } else if (!mapFittedOnce || forceFit) {
        leafletMap.fitBounds(window.L.latLngBounds(pts), {
          paddingTopLeft: [62, 46],
          paddingBottomRight: [62, 64],
          maxZoom: 15
        });
        mapFittedOnce = true;
      }
    }

    function updateLeafletMap(data) {
      if (!mapEl || (osmFrameWrap && osmFrameWrap.hidden)) return;
      if (typeof window.L === 'undefined') {
        if (mapEmptyMsg) {
          mapEmptyMsg.textContent = 'Street map library failed to load; route progress remains active.';
          mapEmptyMsg.hidden = false;
        }
        return;
      }

      if (!data.hasCustomerGps && data.deliveryAddress && data.deliveryAddress !== lastCustGeocodeAddr) {
        lastCustGeocodeAddr = data.deliveryAddress;
        geocodeAddressOnce(data.deliveryAddress, function (coords) {
          geocodedCustCoords = coords;
          mapFittedOnce = false;
          if (latestTrackData) updateLeafletMap(latestTrackData);
        });
      }
      if (!data.hasRestaurantGps && data.restaurantAddress && data.restaurantAddress !== lastKitchenGeocodeAddr) {
        lastKitchenGeocodeAddr = data.restaurantAddress;
        geocodeAddressOnce(data.restaurantAddress, function (coords) {
          geocodedKitchenCoords = coords;
          mapFittedOnce = false;
          if (latestTrackData) updateLeafletMap(latestTrackData);
        });
      }

      var hasRider = Boolean(data.hasGps && data.lat != null && data.lng != null);
      var custLatLng = null;
      var custIsExactGps = false;
      if (data.hasCustomerGps && data.customerLat != null && data.customerLng != null) {
        custLatLng = [Number(data.customerLat), Number(data.customerLng)];
        custIsExactGps = true;
      } else if (geocodedCustCoords) {
        custLatLng = [geocodedCustCoords.lat, geocodedCustCoords.lng];
      }

      var kitchenLatLng = null;
      if (data.hasRestaurantGps && data.restaurantLat != null && data.restaurantLng != null) {
        kitchenLatLng = [Number(data.restaurantLat), Number(data.restaurantLng)];
      } else if (geocodedKitchenCoords) {
        kitchenLatLng = [geocodedKitchenCoords.lat, geocodedKitchenCoords.lng];
      }

      mapEl.hidden = false;
      if (mapEmptyMsg) {
        if (!hasRider && !custIsExactGps) {
          mapEmptyMsg.textContent = isRiderMap
            ? 'Showing address map. Click "Share Location" to broadcast your live bike GPS to the customer.'
            : 'Showing street map. Click "Share My Pin" so your delivery partner can lock your exact GPS pin.';
          mapEmptyMsg.hidden = false;
        } else if (!hasRider) {
          mapEmptyMsg.textContent = isRiderMap
            ? 'Customer pin is visible on map. Click "Share Location" so customer sees your bike coming live.'
            : 'Your dropoff pin is set. Waiting for delivery partner to share live GPS.';
          mapEmptyMsg.hidden = false;
        } else if (!custIsExactGps) {
          mapEmptyMsg.textContent = isRiderMap
            ? 'Your bike GPS is live. Showing customer street area (exact GPS pin appears once customer shares pin).'
            : 'Rider bike is live on the map! Click "Share My Pin" to show your exact GPS pin to the rider.';
          mapEmptyMsg.hidden = false;
        } else {
          mapEmptyMsg.hidden = true;
        }
      }

      if (!leafletMap) {
        var initCenter = hasRider ? [Number(data.lat), Number(data.lng)]
          : (custLatLng || kitchenLatLng || [12.9716, 77.5946]);
        var initZoom = (hasRider || custLatLng || kitchenLatLng) ? 14 : 12;
        leafletMap = window.L.map(mapEl, { zoomControl: true }).setView(initCenter, initZoom);
        window.L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
          maxZoom: 19,
          attribution: '&copy; OpenStreetMap'
        }).addTo(leafletMap);
      }

      if (kitchenLatLng) {
        var kLabel = data.restaurantName ? ('Kitchen: ' + data.restaurantName.split(' ')[0]) : 'Kitchen';
        if (!kitchenMarker) {
          kitchenMarker = window.L.marker(kitchenLatLng, { icon: buildKitchenIcon(kLabel) }).addTo(leafletMap);
        } else {
          kitchenMarker.setLatLng(kitchenLatLng);
          kitchenMarker.setIcon(buildKitchenIcon(kLabel));
        }
        kitchenMarker.bindPopup('<strong>Pickup: ' + escapeHtml(data.restaurantName || 'Kitchen') + '</strong><br>' + escapeHtml(data.restaurantAddress || ''));
      } else if (kitchenMarker) {
        leafletMap.removeLayer(kitchenMarker);
        kitchenMarker = null;
      }

      if (hasRider) {
        var rLatLng = [Number(data.lat), Number(data.lng)];
        var rLabel = isRiderMap ? 'You (Bike)' : (data.riderName ? data.riderName.split(' ')[0] + ' (Bike)' : 'Rider');
        if (!riderMarker) {
          riderMarker = window.L.marker(rLatLng, { icon: buildBikeIcon(rLabel) }).addTo(leafletMap);
        } else {
          riderMarker.setLatLng(rLatLng);
          riderMarker.setIcon(buildBikeIcon(rLabel));
        }
        riderMarker.bindPopup('<strong>' + escapeHtml(data.riderName || 'Delivery Partner') + '</strong><br>Live Bike GPS Location');
      } else if (riderMarker) {
        leafletMap.removeLayer(riderMarker);
        riderMarker = null;
      }

      if (custLatLng) {
        var cLabel = isRiderMap
          ? (custIsExactGps ? 'Customer (Live Pin)' : 'Customer Area')
          : (custIsExactGps ? 'Your Live Pin' : 'Dropoff Area');
        if (!customerMarker) {
          customerMarker = window.L.marker(custLatLng, { icon: buildCustomerIcon(cLabel) }).addTo(leafletMap);
        } else {
          customerMarker.setLatLng(custLatLng);
          customerMarker.setIcon(buildCustomerIcon(cLabel));
        }
        customerMarker.bindPopup('<strong>' + escapeHtml(cLabel) + '</strong><br>' + escapeHtml(data.deliveryAddress || ''));
      } else if (customerMarker) {
        leafletMap.removeLayer(customerMarker);
        customerMarker = null;
      }

      if (hasRider && custLatLng) {
        var linePts = [[Number(data.lat), Number(data.lng)], custLatLng];
        if (!routeLine) {
          routeLine = window.L.polyline(linePts, {
            color: '#D9381E',
            weight: 4,
            dashArray: '8, 8',
            opacity: 0.9
          }).addTo(leafletMap);
        } else {
          routeLine.setLatLngs(linePts);
        }
      } else if (kitchenLatLng && custLatLng) {
        var kLinePts = [kitchenLatLng, custLatLng];
        if (!routeLine) {
          routeLine = window.L.polyline(kLinePts, {
            color: '#F47A20',
            weight: 3,
            dashArray: '6, 8',
            opacity: 0.85
          }).addTo(leafletMap);
        } else {
          routeLine.setLatLngs(kLinePts);
        }
      } else if (routeLine) {
        leafletMap.removeLayer(routeLine);
        routeLine = null;
      }

      refreshMapSize();
      fitMapToMarkers(false);
    }

    function updateRouteVisual(data) {
      latestTrackData = data;
      var pct = statusToProgress(data.status, data);
      var pt = routePoint(pct);

      if (statusBadge) statusBadge.textContent = data.status || 'PLACED';
      if (headlineEl) headlineEl.textContent = statusHeadline(data.status, orderId, data);
      updateStepPills(data.status);

      if (pickupTextEl) {
        pickupTextEl.textContent = (data.restaurantName || 'Kitchen') +
          (data.restaurantAddress ? ' \u2022 ' + data.restaurantAddress : '');
      }
      if (dropoffTextEl) {
        dropoffTextEl.textContent = data.deliveryAddress || 'Your Delivery Address';
      }
      if (riderNameEl) {
        riderNameEl.textContent = data.riderAvailable
          ? (data.riderName + (data.riderPhone ? ' (' + data.riderPhone + ')' : ''))
          : 'Waiting for an active delivery partner';
      }
      if (riderOriginEl) {
        riderOriginEl.textContent = data.riderAvailable
          ? ('Coming from: ' + (data.riderHub || 'Delivery Hub'))
          : 'No active delivery partner online right now';
      }
      if (gpsPillEl) {
        if (data.hasGps) {
          var distLabel = typeof data.distanceKm === 'number'
            ? (' \u2022 ' + Number(data.distanceKm).toFixed(2) + ' km away (~' + data.etaMinutes + ' min)')
            : '';
          gpsPillEl.textContent = (isRiderMap ? 'Route Distance' : 'Rider Live GPS: ' + Number(data.lat).toFixed(4) + ', ' + Number(data.lng).toFixed(4)) + distLabel;
          if (isRiderMap && typeof data.distanceKm !== 'number') {
            gpsPillEl.textContent = data.hasCustomerGps ? 'Live GPS Active' : 'Waiting for customer dropoff pin';
          }
        } else if (data.hasCustomerGps && isRiderMap) {
          gpsPillEl.textContent = 'Customer pin pinned \u2022 Share your GPS to see route';
        } else if (data.riderAvailable) {
          gpsPillEl.textContent = 'Rider GPS: waiting for coordinates';
        } else {
          gpsPillEl.textContent = 'Partner offline';
        }
      }
      if (syncTimeEl) {
        syncTimeEl.innerHTML = '<span class="tg-live-dot"></span>Synced ' + new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
      }

      if (bikeGroup) {
        bikeGroup.setAttribute('transform', 'translate(' + (pt.x - 20).toFixed(1) + ',' + (pt.y - 22).toFixed(1) + ') rotate(' + pt.deg.toFixed(1) + ' 20 22)');
      }
      if (activeRoutePath) {
        var totalLen = 520;
        var dashOffset = Math.max(0, totalLen * (1 - pct));
        activeRoutePath.style.strokeDasharray = String(totalLen);
        activeRoutePath.style.strokeDashoffset = String(dashOffset);
      }

      updateLeafletMap(data);
    }

    function pollTrack() {
      if (isChatOnly || trackPolling) return;
      trackPolling = true;
      fetch('track-order?orderId=' + encodeURIComponent(orderId) + '&_t=' + Date.now(), {
        cache: 'no-store',
        credentials: 'same-origin'
      }).then(function (res) {
        if (res.status === 401 || res.status === 403 || res.status === 404) {
          if (syncTimeEl) syncTimeEl.textContent = 'Session switched — please sign in again';
          return null;
        }
        if (!res.ok) return null;
        return res.json();
      }).then(function (data) {
        trackPolling = false;
        if (!data || String(data.orderId) !== String(orderId)) return;
        updateRouteVisual(data);
      }).catch(function () {
        trackPolling = false;
      });
    }

    if (shareCustPinBtn) {
      shareCustPinBtn.addEventListener('click', function () {
        if (!navigator.geolocation) {
          if (syncTimeEl) syncTimeEl.textContent = 'Geolocation not supported by browser';
          return;
        }
        shareCustPinBtn.disabled = true;
        shareCustPinBtn.textContent = 'Pinning GPS...';
        navigator.geolocation.getCurrentPosition(
          function (pos) {
            var bodyStr = 'action=updateCustomerLocation&orderId=' + encodeURIComponent(orderId)
              + '&lat=' + encodeURIComponent(String(pos.coords.latitude))
              + '&lng=' + encodeURIComponent(String(pos.coords.longitude));
            fetch('track-order?_t=' + Date.now(), {
              method: 'POST',
              cache: 'no-store',
              credentials: 'same-origin',
              headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
              body: bodyStr
            }).then(function (res) {
              shareCustPinBtn.disabled = false;
              shareCustPinBtn.textContent = 'Share My Pin';
              return res.ok ? res.json() : null;
            }).then(function (data) {
              if (data) {
                mapFittedOnce = false;
                updateRouteVisual(data);
              }
            }).catch(function () {
              shareCustPinBtn.disabled = false;
              shareCustPinBtn.textContent = 'Share My Pin';
            });
          },
          function () {
            shareCustPinBtn.disabled = false;
            shareCustPinBtn.textContent = 'Share My Pin';
            if (syncTimeEl) syncTimeEl.textContent = 'Allow location permission to share dropoff pin';
          },
          { enableHighAccuracy: true, timeout: 10000 }
        );
      });
    }

    if (shareRiderPinBtn) {
      shareRiderPinBtn.addEventListener('click', function () {
        var globalBtn = document.getElementById('rider-share-gps-btn');
        if (globalBtn) {
          globalBtn.click();
          setTimeout(pollTrack, 1200);
        }
      });
    }

    if (recenterBtn) {
      recenterBtn.addEventListener('click', function () {
        fitMapToMarkers(true);
      });
    }

    function renderMessages(messages) {
      if (!chatBox) return;
      if (!messages || !messages.length) {
        var emptyKey = orderId + ':empty';
        if (lastRenderedMsgKey !== emptyKey) {
          lastRenderedMsgKey = emptyKey;
          chatBox.innerHTML = '<div class="mvc-meta" style="text-align:center;padding:18px 8px;">No messages yet. Start a live chat for Order #' + escapeHtml(orderId) + '.</div>';
        }
        return;
      }

      var lastMsg = messages[messages.length - 1];
      var nextKey = orderId + ':' + messages.length + ':' + lastMsg.messageId;
      if (lastRenderedMsgKey === nextKey) return;

      var isCollapsed = root.classList.contains('is-minimized') || (chatPanel && chatPanel.classList.contains('is-chat-minimized'));
      if (seenLastMsgId > 0 && lastMsg.messageId > seenLastMsgId && !lastMsg.isMine && isCollapsed) {
        unreadCount += 1;
        Array.prototype.forEach.call(unreadBadges, function (b) {
          b.textContent = String(unreadCount);
          b.hidden = false;
        });
      }
      seenLastMsgId = lastMsg.messageId;
      lastRenderedMsgKey = nextKey;

      chatBox.innerHTML = messages.map(function (m) {
        var align = m.isMine ? 'flex-end' : 'flex-start';
        var bg = m.isMine ? '#D9381E' : '#FFFFFF';
        var fg = m.isMine ? '#FFFFFF' : '#231A16';
        var border = m.isMine ? 'none' : '1px solid #E5D9CD';
        var roleLabel = m.senderRole === 'DeliveryAgent' ? 'Delivery Partner' : 'Customer';
        var timeStr = m.createdAt ? String(m.createdAt).slice(11, 16) : '';
        return (
          '<div style="display:flex;flex-direction:column;align-items:' + align + ';">' +
            '<div style="max-width:85%;padding:8px 12px;border-radius:12px;background:' + bg + ';color:' + fg + ';border:' + border + ';font-size:0.86rem;">' +
              '<div style="font-size:0.71rem;font-weight:700;opacity:0.82;margin-bottom:2px;">' +
                escapeHtml(m.senderName) + ' \u2022 ' + roleLabel + (timeStr ? ' \u2022 ' + timeStr : '') +
              '</div>' +
              '<div>' + escapeHtml(m.message) + '</div>' +
            '</div>' +
          '</div>'
        );
      }).join('');
      chatBox.scrollTop = chatBox.scrollHeight;
      if (chatStatusEl) chatStatusEl.textContent = '';
    }

    function pollChat() {
      if (!chatBox || chatPolling) return;
      chatPolling = true;
      fetch('delivery-chat?orderId=' + encodeURIComponent(orderId) + '&_t=' + Date.now(), {
        cache: 'no-store',
        credentials: 'same-origin'
      }).then(function (res) {
        if (res.status === 401 || res.status === 403) {
          if (chatStatusEl) {
            chatStatusEl.textContent = 'Sign-in changed in another tab — use an Incognito/separate window to keep both Customer and Delivery Partner signed in together.';
          }
          return null;
        }
        if (!res.ok) return null;
        return res.json();
      }).then(function (data) {
        chatPolling = false;
        if (!data || String(data.orderId) !== String(orderId)) return;
        renderMessages(data.messages || []);
      }).catch(function () {
        chatPolling = false;
      });
    }

    function sendChatMessage(msg) {
      var text = (msg || '').trim();
      if (!text) return;
      if (chatInput) chatInput.value = '';
      var bodyStr = 'orderId=' + encodeURIComponent(orderId) + '&message=' + encodeURIComponent(text) + '&ajax=1';
      fetch('delivery-chat?_t=' + Date.now(), {
        method: 'POST',
        cache: 'no-store',
        credentials: 'same-origin',
        headers: {
          'X-Requested-With': 'fetch',
          'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
        },
        body: bodyStr
      }).then(function (res) {
        if (res.status === 401 || res.status === 403) {
          if (chatStatusEl) chatStatusEl.textContent = 'Unable to send: account session changed or expired. Refresh and sign in again.';
          return null;
        }
        if (!res.ok) return null;
        return res.json();
      }).then(function (data) {
        if (!data) return;
        lastRenderedMsgKey = '';
        renderMessages(data.messages || []);
      }).catch(function () {
        if (chatStatusEl) chatStatusEl.textContent = 'Connection issue while sending message.';
      });
    }

    if (chatForm && chatInput) {
      chatForm.addEventListener('submit', function (e) {
        e.preventDefault();
        sendChatMessage(chatInput.value);
      });
    }

    Array.prototype.forEach.call(root.querySelectorAll('.tg-chat-quick'), function (btn) {
      btn.addEventListener('click', function () {
        sendChatMessage(btn.getAttribute('data-msg') || btn.textContent);
      });
    });

    if (osmToggleBtn && osmFrameWrap) {
      osmToggleBtn.addEventListener('click', function () {
        osmFrameWrap.hidden = !osmFrameWrap.hidden;
        osmToggleBtn.textContent = osmFrameWrap.hidden ? 'Show Live Street Map' : 'Hide Live Street Map';
        if (!osmFrameWrap.hidden && latestTrackData) {
          updateLeafletMap(latestTrackData);
        }
      });
    }

    function switchToOrder(nextOrderId) {
      if (!nextOrderId || String(nextOrderId) === String(orderId)) {
        updateMinimizeState(false);
        return;
      }
      orderId = String(nextOrderId);
      root.setAttribute('data-order-id', orderId);
      lastRenderedMsgKey = '';
      seenLastMsgId = 0;
      mapFittedOnce = false;
      resetUnreadBadges();
      Array.prototype.forEach.call(document.querySelectorAll('.tg-track-order-switch'), function (btn) {
        var active = btn.getAttribute('data-order-id') === orderId;
        btn.classList.toggle('mvc-btn-primary', active);
        btn.classList.toggle('mvc-btn-outline', !active);
      });
      updateMinimizeState(false);
      pollTrack();
      pollChat();
    }

    Array.prototype.forEach.call(document.querySelectorAll('.tg-track-order-switch'), function (btn) {
      btn.addEventListener('click', function () {
        switchToOrder(btn.getAttribute('data-order-id'));
      });
    });

    Array.prototype.forEach.call(document.querySelectorAll('.tg-focus-order-btn'), function (btn) {
      btn.addEventListener('click', function () {
        switchToOrder(btn.getAttribute('data-order-id'));
        root.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
    });

    if (!isChatOnly) {
      pollTrack();
      setInterval(pollTrack, isRiderMap ? 2500 : 2000);
    }
    pollChat();
    setInterval(pollChat, 1500);
  }

  document.addEventListener('DOMContentLoaded', function () {
    injectTrackingStyles();
    Array.prototype.forEach.call(document.querySelectorAll('.tg-live-tracking-widget'), initWidget);
  });
})();
