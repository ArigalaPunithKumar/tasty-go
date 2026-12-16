/* ==========================================================================
   CRAVE / TastyGo — Isolated GSAP Cinematic Welcome Screen
   Scoped strictly to #cinematic-welcome-root (.cinematic-welcome).
   Zero modifications to global styles, routing, auth, or dashboards.
   ========================================================================== */

(function (global) {
  'use strict';

  const SHOWCASE_ITEMS = [
    {
      id: 'burgers',
      kicker: 'FLAME-SEARED CLASSICS',
      lines: ['GOOD FOOD.', 'GREAT MOOD.'],
      productName: 'Double Cheddar Smash Burger',
      badge: '4.8 ★ • 22 Mins Delivery',
      description:
        'Discover irresistible flavours, delicious moments, and seared caramelized edges with melted cheddar that make every craving worthwhile.',
      image: 'assets/images/dish-burger.jpg',
      restaurantId: 5,
      themeGradient: 'radial-gradient(circle at 70% 45%, #E03C1F 0%, #8E1A12 48%, #240A08 100%)',
      accent: '#F9D65C',
      ingredients: ['tomato', 'cheese', 'onion', 'herb', 'chilli', 'tomato', 'cheese', 'onion', 'herb', 'sesame', 'chilli', 'tomato']
    },
    {
      id: 'pizza',
      kicker: 'WOOD-FIRED ARTISAN',
      lines: ['FIRED TO', 'PERFECTION.'],
      productName: 'Neapolitan Sourdough Margherita',
      badge: '4.7 ★ • 24 Mins Delivery',
      description:
        '48-hour fermented sourdough blistered in wood fire, finished with San Marzano tomatoes, buffalo mozzarella, and sweet garden basil.',
      image: 'assets/images/dish-pizza.jpg',
      restaurantId: 3,
      themeGradient: 'radial-gradient(circle at 70% 45%, #D9481E 0%, #7C1D13 48%, #220B07 100%)',
      accent: '#FFD166',
      ingredients: ['tomato', 'herb', 'cheese', 'tomato', 'onion', 'herb', 'cheese', 'tomato', 'chilli', 'herb', 'sesame', 'tomato']
    },
    {
      id: 'biryani',
      kicker: 'ROYAL DUM KITCHENS',
      lines: ['PURE AROMA.', 'ROYAL SPICE.'],
      productName: 'Hyderabadi Royal Dum Biryani',
      badge: '4.8 ★ • Bestseller',
      description:
        'Long-grain aged basmati slow-cooked with Kashmiri saffron, crispy caramelized birista, fresh mint, and aromatic whole spices.',
      image: 'assets/images/dish-biryani.jpg',
      restaurantId: 2,
      themeGradient: 'radial-gradient(circle at 70% 45%, #C95B16 0%, #6A220E 48%, #1C0B06 100%)',
      accent: '#F9D65C',
      ingredients: ['saffron', 'starAnise', 'herb', 'onion', 'tomato', 'chilli', 'saffron', 'herb', 'starAnise', 'onion', 'sesame', 'herb']
    },
    {
      id: 'wraps',
      kicker: 'FRESH STREET CRAFT',
      lines: ['BOLD BITES.', 'ZESTY WRAPS.'],
      productName: 'Smoky Paneer Tikka Kathi Roll',
      badge: '4.6 ★ • Fresh Off Tawa',
      description:
        'Flaky golden laccha paratha packed with charred tandoori paneer, pickled red onions, crisp lime zest, and house mint chutney.',
      image: 'assets/images/dish-rolls.jpg',
      restaurantId: 1,
      themeGradient: 'radial-gradient(circle at 70% 45%, #1E7A45 0%, #114729 50%, #091E12 100%)',
      accent: '#E2E957',
      ingredients: ['lime', 'herb', 'onion', 'chilli', 'tomato', 'lime', 'herb', 'onion', 'chilli', 'sesame', 'herb', 'lime']
    },
    {
      id: 'desserts',
      kicker: 'SWEET INDULGENCE',
      lines: ['WARM COCOA.', 'PURE BLISS.'],
      productName: 'Belgian Chocolate Lava & Gelato',
      badge: '4.9 ★ • Chef Special',
      description:
        'Molten 70% dark chocolate fondant served alongside vanilla bean gelato, fresh berries, and delicate mint garnish.',
      image: 'assets/images/dish-dessert.jpg',
      restaurantId: 3,
      themeGradient: 'radial-gradient(circle at 70% 45%, #6A359C 0%, #3E1C61 50%, #170B26 100%)',
      accent: '#F5D0FE',
      ingredients: ['berry', 'herb', 'berry', 'cocoa', 'cream', 'berry', 'herb', 'cocoa', 'berry', 'cream', 'herb', 'berry']
    }
  ];

  // Crisp vector food ingredient cutouts for multi-depth floating layers
  function getIngredientSvg(type, size) {
    const s = size;
    switch (type) {
      case 'tomato': {
        const gid = 'cwTom_' + Math.random().toString(36).slice(2, 7);
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><circle cx="32" cy="34" r="22" fill="url(#${gid})"/><ellipse cx="24" cy="24" rx="6" ry="3" transform="rotate(-25 24 24)" fill="rgba(255,255,255,0.45)"/><path d="M32 10l4 7 8-2-5 6 4 6-7-2-4 6-4-6-7 2 4-6-5-6 8 2 4-7Z" fill="#2E8B42"/><defs><radialGradient id="${gid}" cx="0" cy="0" r="1" gradientUnits="userSpaceOnUse" gradientTransform="translate(24 24) rotate(45) scale(32)"><stop stop-color="#FF785A"/><stop offset="0.55" stop-color="#D92D18"/><stop offset="1" stop-color="#7A1106"/></radialGradient></defs></svg>`;
      }
      case 'cheese':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M10 42L52 18L54 46L10 42Z" fill="#F9C83C"/><path d="M10 42L54 46L50 54L12 50L10 42Z" fill="#D99816"/><circle cx="34" cy="36" r="4" fill="#D99816"/><circle cx="46" cy="34" r="3" fill="#D99816"/><circle cx="24" cy="40" r="2.5" fill="#D99816"/></svg>`;
      case 'onion':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><circle cx="32" cy="32" r="20" stroke="#E9D6F5" stroke-width="6"/><circle cx="32" cy="32" r="16" stroke="#A64D9C" stroke-width="2.5"/></svg>`;
      case 'herb':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M32 10C48 18 50 42 32 54C14 42 16 18 32 10Z" fill="#2BB656"/><path d="M32 14V54" stroke="#A7F3BE" stroke-width="2" stroke-linecap="round"/></svg>`;
      case 'chilli':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M14 20C22 40 38 48 52 44" stroke="#E02D1B" stroke-width="9" stroke-linecap="round"/><path d="M14 20C11 15 12 10 16 8" stroke="#319B42" stroke-width="4" stroke-linecap="round"/></svg>`;
      case 'starAnise':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M32 8L37 24L54 20L41 32L54 44L37 40L32 56L27 40L10 44L23 32L10 20L27 24L32 8Z" fill="#7D3B1A"/><circle cx="32" cy="32" r="5" fill="#C47444"/></svg>`;
      case 'saffron':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M12 36C22 20 38 44 52 24" stroke="#E8331A" stroke-width="4" stroke-linecap="round"/><path d="M14 46C26 30 40 50 50 32" stroke="#F48024" stroke-width="3" stroke-linecap="round"/></svg>`;
      case 'lime':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><path d="M12 36A22 22 0 0 0 52 36H12Z" fill="#2D9C3C"/><path d="M16 36A18 18 0 0 0 48 36H16Z" fill="#B5EC5A"/></svg>`;
      case 'berry':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><circle cx="32" cy="34" r="18" fill="#4B2573"/><circle cx="26" cy="27" r="4" fill="rgba(255,255,255,0.35)"/></svg>`;
      case 'cocoa':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><rect x="14" y="14" width="36" height="36" rx="6" transform="rotate(14 32 32)" fill="#4A2518"/><rect x="20" y="20" width="24" height="24" rx="3" transform="rotate(14 32 32)" stroke="#753E2A" stroke-width="2"/></svg>`;
      case 'cream':
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><circle cx="32" cy="32" r="16" fill="#FFF7EB"/><circle cx="27" cy="26" r="5" fill="#FFFFFF"/></svg>`;
      default: // sesame
        return `<svg width="${s}" height="${s}" viewBox="0 0 64 64" fill="none"><ellipse cx="32" cy="32" rx="7" ry="14" transform="rotate(28 32 32)" fill="#F9E3A6"/></svg>`;
    }
  }

  // Outer perimeter slots so floating ingredients NEVER cover headline, CTA, or central food image
  const PERIMETER_SLOTS = [
    { layer: 'layer-bg', x: '1%', y: '12%', size: 32 },
    { layer: 'layer-bg', x: '47%', y: '9%', size: 28 },
    { layer: 'layer-bg', x: '93%', y: '16%', size: 34 },
    { layer: 'layer-bg', x: '47%', y: '80%', size: 30 },
    { layer: 'layer-mid', x: '1%', y: '82%', size: 46 },
    { layer: 'layer-mid', x: '50%', y: '22%', size: 44 },
    { layer: 'layer-mid', x: '93%', y: '76%', size: 50 },
    { layer: 'layer-mid', x: '84%', y: '9%', size: 42 },
    { layer: 'layer-fg', x: '93%', y: '44%', size: 60 },
    { layer: 'layer-fg', x: '51%', y: '56%', size: 52 },
    { layer: 'layer-fg', x: '49%', y: '78%', size: 54 },
    { layer: 'layer-fg', x: '26%', y: '6%', size: 48 }
  ];

  const SEEN_KEY = 'tastygo_welcome_seen';

  function init() {
    const root = document.getElementById('cinematic-welcome-root');
    if (!root) return null;

    // Show ONLY on initial site load before user enters the website
    try {
      if (global.sessionStorage && global.sessionStorage.getItem(SEEN_KEY) === '1') {
        root.hidden = true;
        return null;
      }
    } catch (_) {
      // Ignore storage restrictions
    }

    root.hidden = false;

    const gsap = global.gsap;
    const prefersReduced =
      global.matchMedia && global.matchMedia('(prefers-reduced-motion: reduce)').matches;

    let currentIdx = 0;
    let isTransitioning = false;
    let autoTimer = null;
    let progressTween = null;
    let ambientTweens = [];

    const first = SHOWCASE_ITEMS[0];

    root.style.setProperty('--cw-accent', first.accent);
    root.innerHTML = `
      <div class="cw-bg-base" id="cw-bg-base" style="background:${first.themeGradient};"></div>
      <div class="cw-bg-wipe" id="cw-bg-wipe"></div>
      <div class="cw-bg-ambient"></div>
      <div class="cw-ingredients-stage" id="cw-ingredients-stage" aria-hidden="true"></div>

      <div class="cw-shell">
        <div class="cw-topbar">
          <div class="cw-brand-pill" id="cw-brand-pill">
            <span>TASTYGO STUDIO</span>
            <span style="opacity:0.6;">•</span>
            <span style="color:var(--cw-accent);">FRESHLY CRAFTED</span>
          </div>
          <button type="button" class="cw-scroll-hint" id="cw-scroll-down-btn">
            Enter Restaurants →
          </button>
        </div>

        <div class="cw-stage-grid">
          <div class="cw-copy-col">
            <span class="cw-theme-kicker" id="cw-kicker">${first.kicker}</span>
            <h1 class="cw-headline" id="cw-headline">
              <span class="cw-mask-line"><span class="cw-mask-inner">${first.lines[0]}</span></span>
              <span class="cw-mask-line"><span class="cw-mask-inner">${first.lines[1]}</span></span>
            </h1>
            <div class="cw-product-title" id="cw-product-title">${first.productName}</div>
            <p class="cw-description" id="cw-description">${first.description}</p>
            <div class="cw-cta-row" id="cw-cta-row">
              <a href="home" id="cw-explore-btn" class="cw-btn-primary">Explore Menu →</a>
              <a href="menu?restaurantId=${first.restaurantId}" id="cw-order-now-btn" class="cw-btn-secondary">Order Now</a>
            </div>
          </div>

          <div class="cw-visual-col" id="cw-visual-col">
            <div class="cw-product-glow"></div>
            <div class="cw-product-parallax" id="cw-product-parallax">
              <div class="cw-product-frame" id="cw-product-frame">
                <img class="cw-product-img" id="cw-product-img" src="${first.image}" alt="${first.productName}">
                <span class="cw-product-badge" id="cw-product-badge">${first.badge}</span>
              </div>
            </div>
          </div>
        </div>

        <div class="cw-dock" role="region" aria-label="Featured Dish Selector">
          <div class="cw-thumbs-list" id="cw-thumbs-list">
            ${SHOWCASE_ITEMS.map((item, idx) => `
              <button type="button" class="cw-thumb-btn ${idx === 0 ? 'active' : ''}" data-cw-idx="${idx}" aria-label="Show ${item.productName}">
                <img class="cw-thumb-img" src="${item.image}" alt="">
                <span>${item.id.charAt(0).toUpperCase() + item.id.slice(1)}</span>
              </button>
            `).join('')}
          </div>

          <div class="cw-controls-right">
            <div class="cw-progress-track" aria-hidden="true">
              <div class="cw-progress-fill" id="cw-progress-fill"></div>
            </div>
            <span class="cw-counter" id="cw-counter">01 / 05</span>
            <button type="button" class="cw-arrow-btn" id="cw-prev-btn" aria-label="Previous featured dish">←</button>
            <button type="button" class="cw-arrow-btn" id="cw-next-btn" aria-label="Next featured dish">→</button>
          </div>
        </div>
      </div>
    `;

    const bgBase = root.querySelector('#cw-bg-base');
    const bgWipe = root.querySelector('#cw-bg-wipe');
    const ingStage = root.querySelector('#cw-ingredients-stage');
    const brandPill = root.querySelector('#cw-brand-pill');
    const kickerEl = root.querySelector('#cw-kicker');
    const headlineEl = root.querySelector('#cw-headline');
    const productTitleEl = root.querySelector('#cw-product-title');
    const descEl = root.querySelector('#cw-description');
    const ctaRowEl = root.querySelector('#cw-cta-row');
    const exploreBtn = root.querySelector('#cw-explore-btn');
    const orderNowBtn = root.querySelector('#cw-order-now-btn');
    const parallaxEl = root.querySelector('#cw-product-parallax');
    const productFrame = root.querySelector('#cw-product-frame');
    const productImg = root.querySelector('#cw-product-img');
    const productBadge = root.querySelector('#cw-product-badge');
    const progressFill = root.querySelector('#cw-progress-fill');
    const counterEl = root.querySelector('#cw-counter');
    const thumbBtns = root.querySelectorAll('.cw-thumb-btn');
    const prevBtn = root.querySelector('#cw-prev-btn');
    const nextBtn = root.querySelector('#cw-next-btn');
    const scrollDownBtn = root.querySelector('#cw-scroll-down-btn');

    function killAmbientIngredients() {
      ambientTweens.forEach((tw) => tw.kill());
      ambientTweens = [];
    }

    function spawnIngredients(item, animateIn) {
      killAmbientIngredients();
      const isMobile = global.innerWidth <= 640;
      const slots = isMobile ? PERIMETER_SLOTS.filter((s) => s.layer === 'layer-mid') : PERIMETER_SLOTS;

      ingStage.innerHTML = slots
        .map((slot, idx) => {
          const kind = item.ingredients[idx % item.ingredients.length];
          return `<div class="cw-ing-item ${slot.layer}" style="left:${slot.x};top:${slot.y};">${getIngredientSvg(kind, slot.size)}</div>`;
        })
        .join('');

      const nodes = ingStage.querySelectorAll('.cw-ing-item');
      if (!gsap || prefersReduced) return;

      nodes.forEach((el, idx) => {
        const dirX = idx % 2 === 0 ? -90 : 90;
        const dirY = idx % 3 === 0 ? -70 : 70;
        if (animateIn) {
          gsap.fromTo(
            el,
            { x: dirX, y: dirY, scale: 0.45, rotation: (idx % 2 === 0 ? -1 : 1) * 45, opacity: 0 },
            {
              x: 0,
              y: 0,
              scale: 1,
              rotation: 0,
              opacity: el.classList.contains('layer-bg') ? 0.42 : el.classList.contains('layer-mid') ? 0.88 : 0.96,
              duration: 0.85,
              delay: 0.08 + idx * 0.035,
              ease: 'power3.out'
            }
          );
        }

        // Independent continuous floating motion per element
        const floatTw = gsap.to(el, {
          y: `+=${14 + (idx % 4) * 6}`,
          x: `+=${(idx % 2 === 0 ? 1 : -1) * (8 + (idx % 3) * 5)}`,
          rotation: (idx % 2 === 0 ? 1 : -1) * (10 + (idx % 5) * 4),
          duration: 3.2 + (idx % 5) * 0.7,
          repeat: -1,
          yoyo: true,
          ease: 'sine.inOut',
          delay: idx * 0.15
        });
        ambientTweens.push(floatTw);
      });
    }

    function startProductFloat() {
      if (!gsap || prefersReduced) return;
      gsap.killTweensOf(productFrame, 'y,rotation');
      gsap.to(productFrame, {
        y: -12,
        rotation: 1.4,
        duration: 2.8,
        repeat: -1,
        yoyo: true,
        ease: 'sine.inOut'
      });
    }

    function resetAutoProgress() {
      clearTimeout(autoTimer);
      if (progressTween) progressTween.kill();
      if (prefersReduced) return;

      if (gsap) {
        gsap.set(progressFill, { width: '0%' });
        progressTween = gsap.to(progressFill, {
          width: '100%',
          duration: 2.6,
          ease: 'none'
        });
      }
      autoTimer = setTimeout(() => {
        switchTo((currentIdx + 1) % SHOWCASE_ITEMS.length, 1);
      }, 2600);
    }

    function playOpeningSequence() {
      const item = SHOWCASE_ITEMS[0];
      spawnIngredients(item, true);

      if (!gsap || prefersReduced) {
        startProductFloat();
        return;
      }

      const lines = headlineEl.querySelectorAll('.cw-mask-inner');
      const openTl = gsap.timeline({
        onComplete: () => {
          startProductFloat();
          resetAutoProgress();
        }
      });

      openTl
        .from(brandPill, { scale: 0.84, opacity: 0, duration: 0.5, ease: 'power3.out' })
        .from(kickerEl, { y: 14, opacity: 0, duration: 0.4, ease: 'power2.out' }, '-=0.25')
        .from(lines, { yPercent: 115, opacity: 0, duration: 0.65, stagger: 0.12, ease: 'power4.out' }, '-=0.2')
        .fromTo(
          productFrame,
          { x: 110, y: 40, scale: 0.68, rotation: -12, opacity: 0 },
          { x: 0, y: 0, scale: 1, rotation: 0, opacity: 1, duration: 0.9, ease: 'back.out(1.45)' },
          '-=0.55'
        )
        .from([productTitleEl, descEl, ctaRowEl], {
          y: 22,
          opacity: 0,
          duration: 0.5,
          stagger: 0.09,
          ease: 'power3.out'
        }, '-=0.55');
    }

    function updateProductDom(nextItem, idx) {
      root.style.setProperty('--cw-accent', nextItem.accent);
      kickerEl.textContent = nextItem.kicker;
      headlineEl.innerHTML = `
        <span class="cw-mask-line"><span class="cw-mask-inner">${nextItem.lines[0]}</span></span>
        <span class="cw-mask-line"><span class="cw-mask-inner">${nextItem.lines[1]}</span></span>
      `;
      productTitleEl.textContent = nextItem.productName;
      descEl.textContent = nextItem.description;
      productImg.src = nextItem.image;
      productImg.alt = nextItem.productName;
      productBadge.textContent = nextItem.badge;
      orderNowBtn.setAttribute('href', `menu?restaurantId=${nextItem.restaurantId}`);
      counterEl.textContent = `0${idx + 1} / 0${SHOWCASE_ITEMS.length}`;
      thumbBtns.forEach((b, i) => b.classList.toggle('active', i === idx));
    }

    function switchTo(nextIdx, dir = 1) {
      if (nextIdx === currentIdx || isTransitioning) return;
      isTransitioning = true;
      currentIdx = nextIdx;
      const nextItem = SHOWCASE_ITEMS[nextIdx];
      clearTimeout(autoTimer);
      if (progressTween) progressTween.kill();

      if (!gsap || prefersReduced) {
        bgBase.style.background = nextItem.themeGradient;
        updateProductDom(nextItem, nextIdx);
        spawnIngredients(nextItem, false);
        isTransitioning = false;
        return;
      }

      const oldLines = headlineEl.querySelectorAll('.cw-mask-inner');
      const oldIngredients = ingStage.querySelectorAll('.cw-ing-item');

      // Radial clip-path background wipe setup
      bgWipe.style.background = nextItem.themeGradient;
      gsap.set(bgWipe, { clipPath: 'circle(0% at 68% 48%)' });

      const tl = gsap.timeline({
        onComplete: () => {
          bgBase.style.background = nextItem.themeGradient;
          gsap.set(bgWipe, { clipPath: 'circle(0% at 68% 48%)' });
          isTransitioning = false;
          startProductFloat();
          resetAutoProgress();
        }
      });

      // 1. Outgoing product, typography & scattered ingredients + radial wipe (fast skip)
      tl.to(productFrame, {
        scale: 1.06,
        x: -dir * 60,
        rotation: dir * 10,
        opacity: 0,
        duration: 0.22,
        ease: 'power2.in'
      }, 0)
        .to(oldLines, {
          yPercent: -115,
          opacity: 0,
          duration: 0.2,
          stagger: 0.04,
          ease: 'power2.in'
        }, 0)
        .to([productTitleEl, descEl], { opacity: 0, y: -10, duration: 0.16 }, 0)
        .to(oldIngredients, {
          scale: 0.4,
          opacity: 0,
          x: (i) => (i % 2 === 0 ? -90 : 90),
          y: (i) => (i % 3 === 0 ? -75 : 75),
          duration: 0.22,
          ease: 'power2.in'
        }, 0)
        .to(bgWipe, {
          clipPath: 'circle(155% at 68% 48%)',
          duration: 0.46,
          ease: 'power3.inOut'
        }, 0.03)
        // 2. Swap DOM quickly and spring in new dish + masked headline + fresh ingredients
        .add(() => {
          updateProductDom(nextItem, nextIdx);
          spawnIngredients(nextItem, true);
          const newLines = headlineEl.querySelectorAll('.cw-mask-inner');
          gsap.set(newLines, { yPercent: 115, opacity: 0 });
          gsap.set(productFrame, { x: dir * 90, y: 14, scale: 0.78, rotation: -dir * 10, opacity: 0 });
          gsap.set([productTitleEl, descEl], { y: 14, opacity: 0 });
        }, 0.22)
        .to(productFrame, {
          x: 0,
          y: 0,
          scale: 1,
          rotation: 0,
          opacity: 1,
          duration: 0.42,
          ease: 'back.out(1.4)'
        }, 0.24)
        .add(() => {
          const newLines = headlineEl.querySelectorAll('.cw-mask-inner');
          gsap.to(newLines, { yPercent: 0, opacity: 1, duration: 0.34, stagger: 0.07, ease: 'power4.out' });
        }, 0.25)
        .to([productTitleEl, descEl], { y: 0, opacity: 1, duration: 0.3, stagger: 0.06, ease: 'power3.out' }, 0.28);
    }

    // Event bindings (all isolated and cleaned up on destroy)
    function onPrev() {
      switchTo((currentIdx - 1 + SHOWCASE_ITEMS.length) % SHOWCASE_ITEMS.length, -1);
    }
    function onNext() {
      switchTo((currentIdx + 1) % SHOWCASE_ITEMS.length, 1);
    }
    function onKeyDown(e) {
      if (e.target && /INPUT|TEXTAREA|SELECT/.test(e.target.tagName)) return;
      if (e.key === 'ArrowRight') onNext();
      if (e.key === 'ArrowLeft') onPrev();
    }
    function onMouseMove(e) {
      if (!gsap || prefersReduced || global.innerWidth <= 960) return;
      const nx = (e.clientX / global.innerWidth - 0.5) * 24;
      const ny = (e.clientY / global.innerHeight - 0.5) * 18;
      gsap.to(parallaxEl, { x: nx, y: ny, duration: 0.6, ease: 'power2.out' });
      gsap.to(ingStage, { x: -nx * 0.45, y: -ny * 0.45, duration: 0.8, ease: 'power2.out' });
    }
    function markWelcomeSeen() {
      try {
        if (global.sessionStorage) global.sessionStorage.setItem(SEEN_KEY, '1');
      } catch (_) {
        // Ignore storage restrictions
      }
    }

    function destroy() {
      clearTimeout(autoTimer);
      if (progressTween) progressTween.kill();
      killAmbientIngredients();
      document.removeEventListener('keydown', onKeyDown);
      root.removeEventListener('mousemove', onMouseMove);
      root.removeEventListener('mouseenter', onMouseEnter);
      root.removeEventListener('mouseleave', onMouseLeave);
    }

    function onEnterRestaurants() {
      markWelcomeSeen();
      if (!gsap || prefersReduced) {
        root.hidden = true;
        destroy();
        global.scrollTo({ top: 0, behavior: 'auto' });
        return;
      }
      gsap.to(root, {
        opacity: 0,
        duration: 0.25,
        ease: 'power2.out',
        onComplete: () => {
          root.hidden = true;
          root.style.opacity = '';
          destroy();
          global.scrollTo({ top: 0, behavior: 'auto' });
        }
      });
    }

    function onMouseEnter() {
      clearTimeout(autoTimer);
      if (progressTween) progressTween.pause();
    }
    function onMouseLeave() {
      clearTimeout(autoTimer);
      if (progressTween) progressTween.resume();
      autoTimer = setTimeout(() => {
        switchTo((currentIdx + 1) % SHOWCASE_ITEMS.length, 1);
      }, 2000);
    }

    prevBtn.addEventListener('click', onPrev);
    nextBtn.addEventListener('click', onNext);
    scrollDownBtn.addEventListener('click', onEnterRestaurants);
    if (exploreBtn) {
      exploreBtn.addEventListener('click', (e) => {
        if (root.dataset.cwMode === 'mvc') {
          e.preventDefault();
          onEnterRestaurants();
          return;
        }
        markWelcomeSeen();
      });
    }
    orderNowBtn.addEventListener('click', markWelcomeSeen);
    thumbBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        const targetIdx = Number(btn.dataset.cwIdx);
        switchTo(targetIdx, targetIdx > currentIdx ? 1 : -1);
      });
    });
    document.addEventListener('keydown', onKeyDown);
    root.addEventListener('mousemove', onMouseMove, { passive: true });
    root.addEventListener('mouseenter', onMouseEnter);
    root.addEventListener('mouseleave', onMouseLeave);

    playOpeningSequence();

    // Clean teardown method
    return destroy;
  }

  document.addEventListener('DOMContentLoaded', () => {
    global.TastyGoWelcome = { destroy: init() };
  });
})(window);
