(function () {
  'use strict';

  function injectTrackingStyles() {
    if (document.getElementById('tg-live-tracking-styles')) return;
    const style = document.createElement('style');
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
      '.tg-live-tracking-widget.is-maximized .tg-osm-frame { height: 340px !important; }',
      '.tg-live-tracking-widget.is-maximized .tg-chat-messages { max-height: 360px !important; }',
      '.tg-track-backdrop { position: fixed; inset: 0; background: rgba(18, 14, 24, 0.62); z-index: 1190; backdrop-filter: blur(3px); }',
      '.tg-step-bar { display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 6px; margin-bottom: 12px; }',
      '@media (max-width: 720px) { .tg-step-bar { grid-template-columns: repeat(3, minmax(0, 1fr)); } }',
      '.tg-step-pill { text-align: center; font-size: 0.72rem; font-weight: 700; padding: 6px 8px; border-radius: 999px; border: 1px solid #E7DDD4; background: #FAF6F1; color: #7C6E66; transition: all 0.25s ease; }',
      '.tg-step-pill.is-done { background: #E9F7F1; border-color: #168A5B; color: #168A5B; }',
      '.tg-step-pill.is-current { background: #D9381E; border-color: #D9381E; color: #fff; box-shadow: 0 4px 12px rgba(217, 56, 30, 0.25); }',
      '@keyframes tgPulseDot { 0%, 100% { transform: scale(1); opacity: 1; } 50% { transform: scale(1.45); opacity: 0.5; } }',
      '.tg-live-dot { display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #168A5B; margin-right: 6px; animation: tgPulseDot 1.6s infinite; }'
    ].join('\n');
    document.head.appendChild(style);
  }

  const STAGES = ['PLACED', 'ACCEPTED', 'PREPARING', 'READY', 'PICKED_UP', 'ON_THE_WAY', 'DELIVERED'];

  function statusToProgress(status, data) {
    const s = (status || 'PLACED').toUpperCase();
    let base = 0.05;
    if (s === 'DELIVERED') return 1.0;
    if (s === 'ON_THE_WAY') base = 0.72;
    else if (s === 'PICKED_UP') base = 0.50;
    else if (s === 'READY') base = 0.36;
    else if (s === 'PREPARING') base = 0.24;
    else if (s === 'ACCEPTED') base = 0.14;

    if ((s === 'PICKED_UP' || s === 'ON_THE_WAY') && data && typeof data.distanceKm === 'number') {
      const gpsProgress = Math.max(0.50, Math.min(0.96, 0.96 - (data.distanceKm / 8.0) * 0.44));
      return Math.max(base, gpsProgress);
    }
    return base;
  }

  function statusHeadline(status, orderId, data) {
    const s = (status || 'PLACED').toUpperCase();
    const prefix = 'Order #' + orderId + ' \u2022 ';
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

  // Quadratic Bezier point & tangent angle along route: Pickup(95,178) -> Control(320,52) -> Dropoff(545,175)
  function routePoint(t) {
    const p0 = { x: 95, y: 178 };
    const p1 = { x: 320, y: 52 };
    const p2 = { x: 545, y: 175 };
    const mt = 1 - t;
    const x = mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x;
    const y = mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y;
    const dx = 2 * mt * (p1.x - p0.x) + 2 * t * (p2.x - p1.x);
    const dy = 2 * mt * (p1.y - p0.y) + 2 * t * (p2.y - p1.y);
    const deg = Math.atan2(dy, dx) * (180 / Math.PI);
    return { x: x, y: y, deg: Math.max(-18, Math.min(18, deg)) };
  }

  function escapeHtml(s) {
    return String(s || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;');
  }

  function getBackdrop() {
    let bd = document.getElementById('tg-track-backdrop');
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
    let orderId = root.dataset.orderId;
    if (!orderId) return;

    const isChatOnly = root.dataset.chatOnly === 'true';
    const statusBadge = root.querySelector('.tg-track-status-badge');
    const headlineEl = root.querySelector('.tg-track-headline');
    const pickupTextEl = root.querySelector('.tg-track-pickup-text');
    const dropoffTextEl = root.querySelector('.tg-track-dropoff-text');
    const riderNameEl = root.querySelector('.tg-track-rider-name');
    const riderOriginEl = root.querySelector('.tg-track-rider-origin');
    const gpsPillEl = root.querySelector('.tg-track-gps-pill');
    const syncTimeEl = root.querySelector('.tg-track-sync-time');
    const bikeGroup = root.querySelector('.tg-bike-marker');
    const activeRoutePath = root.querySelector('.tg-route-active');
    const osmToggleBtn = root.querySelector('.tg-osm-toggle');
    const osmFrameWrap = root.querySelector('.tg-osm-frame-wrap');
    const osmFrame = root.querySelector('.tg-osm-frame');
    const minBtn = root.querySelector('.tg-track-min-btn');
    const maxBtn = root.querySelector('.tg-track-max-btn');
    const unreadBadge = root.querySelector('.tg-chat-unread-badge');
    const stepPills = root.querySelectorAll('.tg-step-pill');

    const chatBox = root.querySelector('.tg-chat-messages');
    const chatForm = root.querySelector('.tg-chat-form');
    const chatInput = root.querySelector('.tg-chat-input');
    const chatStatusEl = root.querySelector('.tg-chat-status');

    let latestTrackData = null;
    let lastRenderedMsgKey = '';
    let seenLastMsgId = 0;
    let unreadCount = 0;
    let chatPolling = false;
    let trackPolling = false;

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
        unreadCount = 0;
        if (unreadBadge) {
          unreadBadge.hidden = true;
          unreadBadge.textContent = '0';
        }
        if (chatBox) {
          chatBox.scrollTop = chatBox.scrollHeight;
        }
      }
    }

    function updateMaximizeState(maximized) {
      const backdrop = getBackdrop();
      if (maximized && root.classList.contains('is-minimized')) {
        updateMinimizeState(false);
      }
      root.classList.toggle('is-maximized', maximized);
      backdrop.hidden = !maximized;
      if (maxBtn) {
        maxBtn.textContent = maximized ? 'Restore Size' : 'Maximize';
      }
      if (maximized) {
        if (osmFrameWrap && osmFrameWrap.hidden && osmToggleBtn) {
          osmFrameWrap.hidden = false;
          osmToggleBtn.textContent = 'Hide Live Street Map';
          if (latestTrackData) updateRouteVisual(latestTrackData);
        }
      }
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

    function updateStepPills(status) {
      if (!stepPills || !stepPills.length) return;
      const normalized = (status || 'PLACED').toUpperCase();
      const idx = STAGES.indexOf(normalized);
      stepPills.forEach(function (pill) {
        const sIdx = STAGES.indexOf((pill.dataset.step || '').toUpperCase());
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

    function updateRouteVisual(data) {
      latestTrackData = data;
      const pct = statusToProgress(data.status, data);
      const pt = routePoint(pct);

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
          const distLabel = typeof data.distanceKm === 'number'
            ? (' \u2022 ' + Number(data.distanceKm).toFixed(2) + ' km away (~' + data.etaMinutes + ' min)')
            : '';
          gpsPillEl.textContent = 'GPS: ' + Number(data.lat).toFixed(4) + ', ' + Number(data.lng).toFixed(4) + distLabel;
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
        const totalLen = 520;
        const dashOffset = Math.max(0, totalLen * (1 - pct));
        activeRoutePath.style.strokeDasharray = String(totalLen);
        activeRoutePath.style.strokeDashoffset = String(dashOffset);
      }

      if (osmFrame && data.hasGps && osmFrameWrap && !osmFrameWrap.hidden) {
        const lat = Number(data.lat);
        const lng = Number(data.lng);
        const bbox = (lng - 0.012) + ',' + (lat - 0.012) + ',' + (lng + 0.012) + ',' + (lat + 0.012);
        const nextSrc = 'https://www.openstreetmap.org/export/embed.html?bbox=' + encodeURIComponent(bbox) +
          '&layer=mapnik&marker=' + encodeURIComponent(lat + ',' + lng);
        if (osmFrame.dataset.lastSrc !== nextSrc) {
          osmFrame.dataset.lastSrc = nextSrc;
          osmFrame.src = nextSrc;
        }
      }
    }

    async function pollTrack() {
      if (isChatOnly || trackPolling) return;
      trackPolling = true;
      try {
        const res = await fetch('track-order?orderId=' + encodeURIComponent(orderId) + '&_t=' + Date.now(), {
          cache: 'no-store',
          credentials: 'same-origin'
        });
        if (res.status === 401 || res.status === 403 || res.status === 404) {
          if (syncTimeEl) syncTimeEl.textContent = 'Session switched — please sign in as Customer';
          return;
        }
        if (!res.ok) return;
        const data = await res.json();
        if (String(data.orderId) !== String(orderId)) return;
        updateRouteVisual(data);
      } catch (_) {
      } finally {
        trackPolling = false;
      }
    }

    function renderMessages(messages) {
      if (!chatBox) return;
      if (!messages || !messages.length) {
        const emptyKey = orderId + ':empty';
        if (lastRenderedMsgKey !== emptyKey) {
          lastRenderedMsgKey = emptyKey;
          chatBox.innerHTML = '<div class="mvc-meta" style="text-align:center;padding:18px 8px;">No messages yet. Start a live chat for Order #' + escapeHtml(orderId) + '.</div>';
        }
        return;
      }

      const lastMsg = messages[messages.length - 1];
      const nextKey = orderId + ':' + messages.length + ':' + lastMsg.messageId;
      if (lastRenderedMsgKey === nextKey) return;

      if (seenLastMsgId > 0 && lastMsg.messageId > seenLastMsgId && !lastMsg.isMine && root.classList.contains('is-minimized')) {
        unreadCount += 1;
        if (unreadBadge) {
          unreadBadge.textContent = String(unreadCount);
          unreadBadge.hidden = false;
        }
      }
      seenLastMsgId = lastMsg.messageId;
      lastRenderedMsgKey = nextKey;

      chatBox.innerHTML = messages.map(function (m) {
        const align = m.isMine ? 'flex-end' : 'flex-start';
        const bg = m.isMine ? '#D9381E' : '#F5EFE8';
        const fg = m.isMine ? '#FFFFFF' : '#231A16';
        const roleLabel = m.senderRole === 'DeliveryAgent' ? 'Delivery Partner' : 'Customer';
        const timeStr = m.createdAt ? String(m.createdAt).slice(11, 16) : '';
        return (
          '<div style="display:flex;flex-direction:column;align-items:' + align + ';">' +
            '<div style="max-width:85%;padding:8px 12px;border-radius:12px;background:' + bg + ';color:' + fg + ';font-size:0.86rem;">' +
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

    async function pollChat() {
      if (!chatBox || chatPolling) return;
      chatPolling = true;
      try {
        const res = await fetch('delivery-chat?orderId=' + encodeURIComponent(orderId) + '&_t=' + Date.now(), {
          cache: 'no-store',
          credentials: 'same-origin'
        });
        if (res.status === 401 || res.status === 403) {
          if (chatStatusEl) {
            chatStatusEl.textContent = 'Sign-in changed in another tab — use an Incognito/separate window to keep both Customer and Delivery Partner signed in together.';
          }
          return;
        }
        if (!res.ok) return;
        const data = await res.json();
        if (String(data.orderId) !== String(orderId)) return;
        renderMessages(data.messages || []);
      } catch (_) {
      } finally {
        chatPolling = false;
      }
    }

    async function sendChatMessage(msg) {
      const text = (msg || '').trim();
      if (!text) return;
      if (chatInput) chatInput.value = '';
      try {
        const body = new URLSearchParams({ orderId: orderId, message: text, ajax: '1' });
        const res = await fetch('delivery-chat?_t=' + Date.now(), {
          method: 'POST',
          cache: 'no-store',
          credentials: 'same-origin',
          headers: {
            'X-Requested-With': 'fetch',
            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
          },
          body: body.toString()
        });
        if (res.status === 401 || res.status === 403) {
          if (chatStatusEl) chatStatusEl.textContent = 'Unable to send: account session changed or expired. Refresh and sign in again.';
          return;
        }
        if (res.ok) {
          const data = await res.json();
          lastRenderedMsgKey = '';
          renderMessages(data.messages || []);
        }
      } catch (_) {
        if (chatStatusEl) chatStatusEl.textContent = 'Connection issue while sending message.';
      }
    }

    if (chatForm && chatInput) {
      chatForm.addEventListener('submit', function (e) {
        e.preventDefault();
        sendChatMessage(chatInput.value);
      });
    }

    root.querySelectorAll('.tg-chat-quick').forEach(function (btn) {
      btn.addEventListener('click', function () {
        sendChatMessage(btn.dataset.msg || btn.textContent);
      });
    });

    if (osmToggleBtn && osmFrameWrap) {
      osmToggleBtn.addEventListener('click', function () {
        osmFrameWrap.hidden = !osmFrameWrap.hidden;
        osmToggleBtn.textContent = osmFrameWrap.hidden ? 'Show Live Street Map' : 'Hide Live Street Map';
        if (!osmFrameWrap.hidden && latestTrackData) {
          updateRouteVisual(latestTrackData);
        }
      });
    }

    // Multi-order switching inside top widget (for Customers with multiple active orders)
    function switchToOrder(nextOrderId) {
      if (!nextOrderId || String(nextOrderId) === String(orderId)) {
        updateMinimizeState(false);
        return;
      }
      orderId = String(nextOrderId);
      root.dataset.orderId = orderId;
      lastRenderedMsgKey = '';
      seenLastMsgId = 0;
      unreadCount = 0;
      if (unreadBadge) unreadBadge.hidden = true;
      document.querySelectorAll('.tg-track-order-switch').forEach(function (btn) {
        const active = btn.dataset.orderId === orderId;
        btn.classList.toggle('mvc-btn-primary', active);
        btn.classList.toggle('mvc-btn-outline', !active);
      });
      updateMinimizeState(false);
      pollTrack();
      pollChat();
    }

    document.querySelectorAll('.tg-track-order-switch').forEach(function (btn) {
      btn.addEventListener('click', function () {
        switchToOrder(btn.dataset.orderId);
      });
    });

    document.querySelectorAll('.tg-focus-order-btn').forEach(function (btn) {
      btn.addEventListener('click', function () {
        switchToOrder(btn.dataset.orderId);
        root.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
    });

    if (!isChatOnly) {
      pollTrack();
      setInterval(pollTrack, 2000);
    }
    pollChat();
    setInterval(pollChat, 1500);
  }

  document.addEventListener('DOMContentLoaded', function () {
    injectTrackingStyles();
    document.querySelectorAll('.tg-live-tracking-widget').forEach(initWidget);
  });
})();
