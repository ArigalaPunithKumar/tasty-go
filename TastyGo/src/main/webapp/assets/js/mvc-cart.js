(function () {
  'use strict';

  function ensureToastRoot() {
    var root = document.getElementById('mvc-toast-root');
    if (!root) {
      root = document.createElement('div');
      root.id = 'mvc-toast-root';
      root.style.cssText = 'position:fixed;bottom:22px;right:22px;z-index:9999;display:flex;flex-direction:column;gap:8px;';
      document.body.appendChild(root);
    }
    return root;
  }

  function showToast(msg, isError) {
    if (!msg) return;
    var root = ensureToastRoot();
    var toast = document.createElement('div');
    toast.textContent = msg;
    toast.style.cssText = [
      'padding:11px 16px',
      'border-radius:12px',
      'font-size:0.88rem',
      'font-weight:600',
      'color:#fff',
      'box-shadow:0 10px 26px rgba(20,14,12,0.2)',
      'background:' + (isError ? '#C93246' : '#231A16'),
      'transition:opacity 0.2s ease, transform 0.2s ease'
    ].join(';');
    root.appendChild(toast);
    setTimeout(function () {
      toast.style.opacity = '0';
      toast.style.transform = 'translateY(6px)';
      setTimeout(function () {
        if (toast.parentNode) toast.parentNode.removeChild(toast);
      }, 220);
    }, 2200);
  }

  function updateHeaderCount(count) {
    var badge = document.getElementById('mvc-nav-cart-count');
    if (badge) {
      badge.textContent = String(count);
      badge.style.display = 'inline-block';
      badge.style.transform = 'scale(1.25)';
      setTimeout(function () { badge.style.transform = 'scale(1)'; }, 180);
    }
    var mobileBadge = document.getElementById('tg-mobile-cart-badge');
    if (mobileBadge) {
      mobileBadge.textContent = String(count);
    }
    var bar = document.getElementById('mvc-floating-cart-bar');
    var barCount = document.getElementById('mvc-bar-count');
    var barTotal = document.getElementById('mvc-bar-total');
    if (bar && barCount) {
      bar.hidden = Number(count) <= 0;
      barCount.textContent = count + (Number(count) === 1 ? ' item' : ' items');
    }
    return barTotal;
  }

  function serializeParams(params) {
    var parts = ['ajax=1'];
    var key;
    for (key in params) {
      if (Object.prototype.hasOwnProperty.call(params, key) && params[key] !== undefined && params[key] !== null) {
        parts.push(encodeURIComponent(key) + '=' + encodeURIComponent(String(params[key])));
      }
    }
    return parts.join('&');
  }

  function postCart(params) {
    return fetch('cart', {
      method: 'POST',
      headers: {
        'X-Requested-With': 'fetch',
        'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
      },
      body: serializeParams(params)
    }).then(function (res) {
      return res.json();
    });
  }

  function renderStepperHtml(itemId, qty) {
    if (qty > 0) {
      return (
        '<div class="mvc-qty-stepper" data-stepper-item="' + itemId + '" style="display:inline-flex;align-items:center;gap:6px;background:var(--color-primary-soft,rgba(217,56,30,0.11));border:1px solid rgba(217,56,30,0.28);border-radius:10px;padding:3px 6px;">' +
          '<button type="button" class="mvc-btn mvc-btn-outline mvc-btn-sm mvc-step-dec" data-item-id="' + itemId + '" data-next-qty="' + (qty - 1) + '" style="padding:4px 10px;font-weight:800;">&minus;</button>' +
          '<strong class="mvc-step-qty" style="min-width:22px;text-align:center;color:var(--color-primary,#D9381E);">' + qty + '</strong>' +
          '<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm mvc-step-inc" data-item-id="' + itemId + '" data-next-qty="' + (qty + 1) + '" style="padding:4px 10px;font-weight:800;">+</button>' +
        '</div>'
      );
    }
    return '<button type="button" class="mvc-btn mvc-btn-primary mvc-btn-sm mvc-add-btn" data-item-id="' + itemId + '">Add to Cart</button>';
  }

  function updateBillSummary(data) {
    var subEl = document.getElementById('cart-bill-subtotal');
    var gstEl = document.getElementById('cart-bill-gst');
    var delEl = document.getElementById('cart-bill-delivery');
    var grandEl = document.getElementById('cart-bill-grand');
    if (subEl) subEl.innerHTML = '&#8377;' + Number(data.itemSubtotal).toFixed(2);
    if (gstEl) gstEl.innerHTML = '&#8377;' + Number(data.gst).toFixed(2);
    if (delEl) delEl.innerHTML = '&#8377;' + Number(data.deliveryFee).toFixed(2);
    if (grandEl) grandEl.innerHTML = '&#8377;' + Number(data.grandTotal).toFixed(2);
  }

  document.addEventListener('click', function (e) {
    var addBtn = e.target.closest ? e.target.closest('.mvc-add-btn') : null;
    if (addBtn) {
      e.preventDefault();
      var addItemId = addBtn.getAttribute('data-item-id');
      var box = addBtn.closest('.mvc-cart-action');
      addBtn.disabled = true;
      postCart({ action: 'add', itemId: addItemId, quantity: '1' })
        .then(function (data) {
          addBtn.disabled = false;
          if (data.success && box) {
            box.innerHTML = renderStepperHtml(addItemId, data.itemQty);
            var barTotal = updateHeaderCount(data.cartCount);
            if (barTotal) barTotal.textContent = Number(data.itemSubtotal).toFixed(2);
            showToast(data.message);
          } else {
            showToast(data.message || 'Unable to add item', true);
          }
        })
        .catch(function () {
          addBtn.disabled = false;
          showToast('Network error adding item', true);
        });
      return;
    }

    var stepBtn = e.target.closest ? e.target.closest('.mvc-step-dec, .mvc-step-inc') : null;
    if (stepBtn) {
      e.preventDefault();
      var stepItemId = stepBtn.getAttribute('data-item-id');
      var nextQty = Number(stepBtn.getAttribute('data-next-qty'));
      var menuBox = stepBtn.closest('.mvc-cart-action');
      var cartRow = stepBtn.closest('tr[data-cart-row]');
      stepBtn.disabled = true;

      postCart({ action: 'update', itemId: stepItemId, quantity: String(nextQty) })
        .then(function (data) {
          stepBtn.disabled = false;
          if (data.success) {
            if (menuBox) {
              menuBox.innerHTML = renderStepperHtml(stepItemId, data.itemQty);
            }
            if (cartRow) {
              if (data.itemQty <= 0) {
                if (cartRow.parentNode) cartRow.parentNode.removeChild(cartRow);
              } else {
                var qtyEl = cartRow.querySelector('.mvc-step-qty');
                var decBtn = cartRow.querySelector('.mvc-step-dec');
                var incBtn = cartRow.querySelector('.mvc-step-inc');
                var lineEl = cartRow.querySelector('.mvc-line-total');
                if (qtyEl) qtyEl.textContent = String(data.itemQty);
                if (decBtn) decBtn.setAttribute('data-next-qty', String(data.itemQty - 1));
                if (incBtn) incBtn.setAttribute('data-next-qty', String(data.itemQty + 1));
                if (lineEl) lineEl.innerHTML = '&#8377;' + Number(data.lineTotal).toFixed(2);
              }
              updateBillSummary(data);
              if (data.cartCount <= 0) {
                window.location.reload();
                return;
              }
            }
            var barTotal = updateHeaderCount(data.cartCount);
            if (barTotal) barTotal.textContent = Number(data.itemSubtotal).toFixed(2);
          }
        })
        .catch(function () {
          stepBtn.disabled = false;
          showToast('Unable to update quantity', true);
        });
      return;
    }

    var saveNoteBtn = e.target.closest ? e.target.closest('.js-save-item-note') : null;
    if (saveNoteBtn) {
      e.preventDefault();
      var noteItemId = saveNoteBtn.getAttribute('data-item-id');
      var row = saveNoteBtn.closest('tr');
      var input = row ? row.querySelector('.js-item-cook-input') : null;
      var note = input ? input.value.trim() : '';
      saveNoteBtn.disabled = true;
      postCart({ action: 'updateItemNote', itemId: noteItemId, cookingRequest: note })
        .then(function (data) {
          saveNoteBtn.disabled = false;
          if (data.success) {
            showToast('Saved note for item');
          }
        })
        .catch(function () {
          saveNoteBtn.disabled = false;
          showToast('Could not save item note', true);
        });
      return;
    }

    var removeBtn = e.target.closest ? e.target.closest('.mvc-remove-btn') : null;
    if (removeBtn) {
      e.preventDefault();
      var remItemId = removeBtn.getAttribute('data-item-id');
      var remRow = removeBtn.closest('tr[data-cart-row]');
      postCart({ action: 'remove', itemId: remItemId })
        .then(function (data) {
          if (data.success) {
            if (remRow && remRow.parentNode) remRow.parentNode.removeChild(remRow);
            updateHeaderCount(data.cartCount);
            updateBillSummary(data);
            if (data.cartCount <= 0) {
              window.location.reload();
            }
          }
        })
        .catch(function () {
          showToast('Unable to remove item', true);
        });
    }
  });
})();
