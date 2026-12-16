(function () {
  'use strict';

  function ensureToastRoot() {
    let root = document.getElementById('mvc-toast-root');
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
    const root = ensureToastRoot();
    const toast = document.createElement('div');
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
      setTimeout(function () { toast.remove(); }, 220);
    }, 2200);
  }

  function updateHeaderCount(count) {
    const badge = document.getElementById('mvc-nav-cart-count');
    if (badge) {
      badge.textContent = String(count);
      badge.style.display = 'inline-block';
      badge.style.transform = 'scale(1.25)';
      setTimeout(function () { badge.style.transform = 'scale(1)'; }, 180);
    }
    const bar = document.getElementById('mvc-floating-cart-bar');
    const barCount = document.getElementById('mvc-bar-count');
    const barTotal = document.getElementById('mvc-bar-total');
    if (bar && barCount) {
      bar.hidden = Number(count) <= 0;
      barCount.textContent = count + (Number(count) === 1 ? ' item' : ' items');
    }
    return barTotal;
  }

  async function postCart(params) {
    const body = new URLSearchParams(params);
    body.set('ajax', '1');
    const res = await fetch('cart', {
      method: 'POST',
      headers: {
        'X-Requested-With': 'fetch',
        'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
      },
      body: body.toString()
    });
    return res.json();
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

  document.addEventListener('click', async function (e) {
    const addBtn = e.target.closest('.mvc-add-btn');
    if (addBtn) {
      e.preventDefault();
      const itemId = addBtn.dataset.itemId;
      const box = addBtn.closest('.mvc-cart-action');
      addBtn.disabled = true;
      try {
        const data = await postCart({ action: 'add', itemId: itemId, quantity: '1' });
        if (data.success && box) {
          box.innerHTML = renderStepperHtml(itemId, data.itemQty);
          const barTotal = updateHeaderCount(data.cartCount);
          if (barTotal) barTotal.textContent = Number(data.itemSubtotal).toFixed(2);
          showToast(data.message);
        } else {
          showToast(data.message || 'Unable to add item', true);
        }
      } catch (_) {
        showToast('Network error adding item', true);
      } finally {
        addBtn.disabled = false;
      }
      return;
    }

    const stepBtn = e.target.closest('.mvc-step-dec, .mvc-step-inc');
    if (stepBtn) {
      e.preventDefault();
      const itemId = stepBtn.dataset.itemId;
      const nextQty = Number(stepBtn.dataset.nextQty);
      const menuBox = stepBtn.closest('.mvc-cart-action');
      const cartRow = stepBtn.closest('tr[data-cart-row]');
      stepBtn.disabled = true;

      try {
        const data = await postCart({ action: 'update', itemId: itemId, quantity: String(nextQty) });
        if (data.success) {
          if (menuBox) {
            menuBox.innerHTML = renderStepperHtml(itemId, data.itemQty);
          }
          if (cartRow) {
            if (data.itemQty <= 0) {
              cartRow.remove();
            } else {
              const qtyEl = cartRow.querySelector('.mvc-step-qty');
              const decBtn = cartRow.querySelector('.mvc-step-dec');
              const incBtn = cartRow.querySelector('.mvc-step-inc');
              const lineEl = cartRow.querySelector('.mvc-line-total');
              if (qtyEl) qtyEl.textContent = String(data.itemQty);
              if (decBtn) decBtn.dataset.nextQty = String(data.itemQty - 1);
              if (incBtn) incBtn.dataset.nextQty = String(data.itemQty + 1);
              if (lineEl) lineEl.innerHTML = '&#8377;' + Number(data.lineTotal).toFixed(2);
            }
            const subEl = document.getElementById('cart-bill-subtotal');
            const gstEl = document.getElementById('cart-bill-gst');
            const delEl = document.getElementById('cart-bill-delivery');
            const grandEl = document.getElementById('cart-bill-grand');
            if (subEl) subEl.innerHTML = '&#8377;' + Number(data.itemSubtotal).toFixed(2);
            if (gstEl) gstEl.innerHTML = '&#8377;' + Number(data.gst).toFixed(2);
            if (delEl) delEl.innerHTML = '&#8377;' + Number(data.deliveryFee).toFixed(2);
            if (grandEl) grandEl.innerHTML = '&#8377;' + Number(data.grandTotal).toFixed(2);
            if (data.cartCount <= 0) {
              window.location.reload();
              return;
            }
          }
          const barTotal = updateHeaderCount(data.cartCount);
          if (barTotal) barTotal.textContent = Number(data.itemSubtotal).toFixed(2);
        }
      } catch (_) {
        showToast('Unable to update quantity', true);
      } finally {
        stepBtn.disabled = false;
      }
      return;
    }

    const saveNoteBtn = e.target.closest('.js-save-item-note');
    if (saveNoteBtn) {
      e.preventDefault();
      const itemId = saveNoteBtn.dataset.itemId;
      const row = saveNoteBtn.closest('tr');
      const input = row ? row.querySelector('.js-item-cook-input') : null;
      const note = input ? input.value.trim() : '';
      saveNoteBtn.disabled = true;
      try {
        const data = await postCart({ action: 'updateItemNote', itemId: itemId, cookingRequest: note });
        if (data.success) {
          showToast('Saved note for item');
        }
      } catch (_) {
        showToast('Could not save item note', true);
      } finally {
        saveNoteBtn.disabled = false;
      }
      return;
    }

    const removeBtn = e.target.closest('.mvc-remove-btn');
    if (removeBtn) {
      e.preventDefault();
      const itemId = removeBtn.dataset.itemId;
      const cartRow = removeBtn.closest('tr[data-cart-row]');
      try {
        const data = await postCart({ action: 'remove', itemId: itemId });
        if (data.success) {
          if (cartRow) cartRow.remove();
          updateHeaderCount(data.cartCount);
          const subEl = document.getElementById('cart-bill-subtotal');
          const gstEl = document.getElementById('cart-bill-gst');
          const delEl = document.getElementById('cart-bill-delivery');
          const grandEl = document.getElementById('cart-bill-grand');
          if (subEl) subEl.innerHTML = '&#8377;' + Number(data.itemSubtotal).toFixed(2);
          if (gstEl) gstEl.innerHTML = '&#8377;' + Number(data.gst).toFixed(2);
          if (delEl) delEl.innerHTML = '&#8377;' + Number(data.deliveryFee).toFixed(2);
          if (grandEl) grandEl.innerHTML = '&#8377;' + Number(data.grandTotal).toFixed(2);
          if (data.cartCount <= 0) {
            window.location.reload();
          }
        }
      } catch (_) {
        showToast('Unable to remove item', true);
      }
    }
  });
})();
