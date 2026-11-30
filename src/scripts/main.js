const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];

// header
const header = $('.site-header');
if (header) {
  const onScroll = () => header.classList.toggle('scrolled', scrollY > 40);
  onScroll();
  addEventListener('scroll', onScroll, { passive: true });
}

// reveal + count-up
const io = new IntersectionObserver((es) => es.forEach((e) => {
  if (!e.isIntersecting) return;
  e.target.classList.add('in'); io.unobserve(e.target);
  const c = e.target.querySelector('[data-count-to]');
  if (c) countUp(c);
}), { threshold: 0.2 });
$$('.reveal').forEach((el) => io.observe(el));
function countUp(el) {
  const to = +el.dataset.countTo, suf = el.dataset.suffix || '', t0 = performance.now();
  const tick = (t) => { const p = Math.min((t - t0) / 1400, 1); el.textContent = Math.round(to * (1 - Math.pow(1 - p, 3))) + suf; if (p < 1) requestAnimationFrame(tick); };
  requestAnimationFrame(tick);
}

// scrollytelling helper
function track(itemSel, attr, onActive) {
  const items = $$(itemSel);
  const ob = new IntersectionObserver((es) => es.forEach((e) => {
    if (e.isIntersecting) onActive(+e.target.dataset[attr]);
  }), { rootMargin: '-45% 0px -45% 0px' });
  items.forEach((i) => ob.observe(i));
}
track('[data-feature]', 'feature', (n) => {
  $$('[data-feature]').forEach((el) => el.classList.toggle('on', +el.dataset.feature === n));
  $$('[data-feature-img]').forEach((el) => el.classList.toggle('on', +el.dataset.featureImg === n));
});
track('[data-step]', 'step', (n) => {
  $$('[data-step]').forEach((el) => el.classList.toggle('on', +el.dataset.step === n));
  $$('[data-pane]').forEach((el) => el.classList.toggle('on', +el.dataset.pane === n));
});

// filters + search
let activeCat = 'All';
const activeBtn = $('[data-filter].on');
if (activeBtn) activeCat = activeBtn.dataset.filter || 'All';
const searchEl = $('[data-search]');
function applyFilters() {
  const q = (searchEl?.value || '').trim().toLowerCase();
  let shown = 0;
  $$('.card').forEach((c) => {
    const ok = (activeCat === 'All' || c.dataset.cat === activeCat) && (!q || (c.dataset.text || '').includes(q));
    c.hidden = !ok; if (ok) shown++;
  });
  const rc = $('[data-result-count]'); if (rc) rc.textContent = shown;
  const em = $('[data-empty-results]'); if (em) em.hidden = shown > 0;
}
$$('[data-filter]').forEach((b) => b.addEventListener('click', () => {
  activeCat = b.dataset.filter;
  $$('[data-filter]').forEach((x) => x.classList.toggle('on', x === b));
  applyFilters();
}));
searchEl?.addEventListener('input', applyFilters);
if (searchEl?.value || activeCat !== 'All') applyFilters();

// quote list
let saved = [];
try { saved = JSON.parse(sessionStorage.getItem('qls-list') || '[]'); } catch { }
const list = new Map(saved);
const drawer = $('[data-drawer]');
function render() {
  $$('[data-count]').forEach((el) => (el.textContent = list.size));
  const ul = $('[data-items]');
  if (ul) {
    ul.innerHTML = '';
    list.forEach((name, id) => {
      const li = document.createElement('li');
      li.innerHTML = `<span></span><button type="button">Remove</button>`;
      li.firstChild.textContent = name;
      li.lastChild.addEventListener('click', () => { list.delete(id); sync(); });
      ul.append(li);
    });
  }
  const emptyEl = $('[data-empty]');
  if (emptyEl) emptyEl.hidden = list.size > 0;
  const fl = $('[data-form-list]');
  if (fl) {
    if (!fl.dataset.empty) fl.dataset.empty = fl.innerHTML;
    if (list.size) fl.textContent = 'In your list: ' + [...list.values()].join(', ');
    else fl.innerHTML = fl.dataset.empty;
  }
}
function sync() {
  try { sessionStorage.setItem('qls-list', JSON.stringify([...list])); } catch { }
  $$('[data-add]').forEach((b) => {
    const on = list.has(b.dataset.id);
    b.classList.toggle('in', on);
    b.textContent = on ? 'In your list ✓' : 'Add to quote';
  });
  render();
}
$$('[data-add]').forEach((b) => b.addEventListener('click', () => {
  list.has(b.dataset.id) ? list.delete(b.dataset.id) : list.set(b.dataset.id, b.dataset.name);
  sync();
}));
const setDrawer = (open) => {
  if (!drawer) return;
  drawer.classList.toggle('open', open);
  drawer.setAttribute('aria-hidden', String(!open));
};
$$('[data-open-list]').forEach((b) => b.addEventListener('click', () => setDrawer(true)));
$$('[data-close-list]').forEach((b) => b.addEventListener('click', () => setDrawer(false)));
addEventListener('keydown', (e) => e.key === 'Escape' && setDrawer(false));
sync();

// product card carousel (rotates between ambient space photo and LEDYi product photo)
function initCarousels() {
  $$('[data-carousel]').forEach((car, idx) => {
    const slides = $$('.slide-img', car);
    const dots = $$('.carousel-indicators .dot', car);
    const badge = $('.thumb-badge', car);
    if (slides.length < 2) return;

    let current = 0;
    let timer = null;
    let isHovered = false;

    function goTo(index) {
      current = index % slides.length;
      slides.forEach((s, i) => s.classList.toggle('active', i === current));
      dots.forEach((d, i) => d.classList.toggle('active', i === current));
      if (badge) {
        const isFirstAmbient = slides[0].classList.contains('slide-ambient');
        badge.textContent = current === 0 ? (isFirstAmbient ? 'Space' : 'Product') : (isFirstAmbient ? 'Product' : 'Space');
      }
    }

    function startAuto() {
      if (timer) clearInterval(timer);
      timer = setInterval(() => {
        if (!isHovered) {
          goTo((current + 1) % slides.length);
        }
      }, 4200);
    }

    setTimeout(startAuto, 1600 + (idx % 6) * 650);

    const card = car.closest('.card') || car;
    card.addEventListener('mouseenter', () => { isHovered = true; });
    card.addEventListener('mouseleave', () => { isHovered = false; });

    dots.forEach((dot, i) => {
      dot.addEventListener('click', (e) => {
        e.stopPropagation();
        goTo(i);
        startAuto();
      });
    });

    car.addEventListener('click', (e) => {
      if (e.target.closest('.carousel-indicators') || e.target.closest('.tag')) return;
      goTo((current + 1) % slides.length);
      startAuto();
    });
  });
}
initCarousels();

// quote forms: POST to internal /api/quotes (persisted in CMS) and optional PUBLIC_FORM_ENDPOINT
const ENDPOINT = import.meta.env.PUBLIC_FORM_ENDPOINT;
const ACCESS_KEY = import.meta.env.PUBLIC_FORM_ACCESS_KEY;
$$('[data-quote-form]').forEach((form) => {
  const btn = $('button[type=submit]', form), ok = $('[data-ok]', form), err = $('[data-err]', form);
  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    ok.hidden = true; err.hidden = true;
    if (!form.reportValidity()) return;
    const data = Object.fromEntries(new FormData(form));
    if (data.website) { form.reset(); ok.textContent = 'Thank you.'; ok.hidden = false; return; }
    data.items = [...list.entries()].map(([id, name]) => ({ id, name }));
    data.products = [...list.values()].join(', ') || 'None selected';
    data.page = location.pathname;
    if (ACCESS_KEY) data.access_key = ACCESS_KEY;
    const label = btn.textContent;
    btn.disabled = true; btn.textContent = 'Sending…';
    try {
      const apiRes = await fetch('/api/quotes', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify(data),
      });
      if (!apiRes.ok) throw new Error(String(apiRes.status));
      const apiJson = await apiRes.json();

      if (ENDPOINT) {
        await fetch(ENDPOINT, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
          body: JSON.stringify(data),
        }).catch(() => { });
      }

      ok.textContent = `We’ve received your request (Ref: ${apiJson.reference}). Our team will be in touch shortly with your tailored quote.`;
      ok.hidden = false; form.reset(); list.clear(); sync();
    } catch {
      err.hidden = false;
    } finally {
      btn.disabled = false; btn.textContent = label;
    }
  });
});
