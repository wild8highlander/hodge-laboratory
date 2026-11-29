/* ══════════════════════════════════════════════════════════════════
   HODGE LABORATORY — site.js
   Theme · i18n · nav · scroll · reveal · counters · command palette ·
   search · copy buttons · lightbox · toast
   ══════════════════════════════════════════════════════════════════ */
(function () {
  'use strict';

  const $ = (s, c) => (c || document).querySelector(s);
  const $$ = (s, c) => Array.from((c || document).querySelectorAll(s));
  const store = {
    get(k, d) { try { const v = localStorage.getItem('hl:' + k); return v === null ? d : v; } catch (e) { return d; } },
    set(k, v) { try { localStorage.setItem('hl:' + k, v); } catch (e) {} }
  };

  /* ── theme ─────────────────────────────────────── */
  function applyTheme(t) {
    document.documentElement.setAttribute('data-theme', t);
    store.set('theme', t);
    $$('[data-theme-toggle]').forEach(b => { b.textContent = t === 'dark' ? '☀' : '☾'; });
  }
  applyTheme(store.get('theme', null) || (matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark'));
  $$('[data-theme-toggle]').forEach(b => b.addEventListener('click', () => {
    applyTheme(document.documentElement.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
  }));

  /* ── i18n (chrome strings) ─────────────────────── */
  const I18N = {
    ru: {
      'nav.home': 'Главная', 'nav.ladder': 'Лестница', 'nav.certs': 'Сертификаты',
      'nav.protocol': 'Протокол', 'nav.stacks': 'Стеки', 'nav.lab': 'Лаборатория',
      'nav.theorems': 'Теоремы', 'nav.verify': 'Верификация', 'nav.gallery': 'Галерея',
      'nav.blueprint': 'Блупринт', 'nav.docs': 'Документы', 'nav.chess': 'Шахматы',
      'ui.search': 'Поиск…', 'ui.searchTitle': 'Поиск по сайту и теоремам',
      'ui.noResults': 'Ничего не найдено', 'ui.top': 'Наверх',
      'ui.theme': 'Тема', 'ui.lang': 'Язык', 'ui.github': 'GitHub',
      'ui.copied': 'Скопировано в буфер', 'ui.pages': 'Страницы',
      'ui.actions': 'Действия', 'ui.theorems': 'Теоремы',
      'hero.launch': 'Открыть лабораторию', 'hero.explore': 'Лестница стендов',
      'hero.verify': 'Верификация', 'footer.rights': 'Все права защищены'
    },
    en: {
      'nav.home': 'Home', 'nav.ladder': 'Ladder', 'nav.certs': 'Certificates',
      'nav.protocol': 'Protocol', 'nav.stacks': 'Stacks', 'nav.lab': 'Laboratory',
      'nav.theorems': 'Theorems', 'nav.verify': 'Verification', 'nav.gallery': 'Gallery',
      'nav.blueprint': 'Blueprint', 'nav.docs': 'Docs', 'nav.chess': 'Chess',
      'ui.search': 'Search…', 'ui.searchTitle': 'Search the site and theorems',
      'ui.noResults': 'Nothing found', 'ui.top': 'Back to top',
      'ui.theme': 'Theme', 'ui.lang': 'Language', 'ui.github': 'GitHub',
      'ui.copied': 'Copied to clipboard', 'ui.pages': 'Pages',
      'ui.actions': 'Actions', 'ui.theorems': 'Theorems',
      'hero.launch': 'Launch the Laboratory', 'hero.explore': 'Ladder of stands',
      'hero.verify': 'Verification', 'footer.rights': 'All rights reserved'
    }
  };
  let lang = store.get('lang', 'en');
  function t(key) { return (I18N[lang] && I18N[lang][key]) || I18N.en[key] || key; }
  function applyLang() {
    document.documentElement.setAttribute('lang', lang === 'ru' ? 'ru' : 'en');
    $$('[data-i18n]').forEach(el => { el.textContent = t(el.getAttribute('data-i18n')); });
    $$('[data-i18n-ph]').forEach(el => { el.placeholder = t(el.getAttribute('data-i18n-ph')); });
    $$('[data-lang-toggle]').forEach(b => b.textContent = lang === 'ru' ? 'EN' : 'RU');
  }
  $$('[data-lang-toggle]').forEach(b => b.addEventListener('click', () => {
    lang = lang === 'ru' ? 'en' : 'ru';
    store.set('lang', lang);
    applyLang();
    document.dispatchEvent(new CustomEvent('hl:lang'));
  }));
  applyLang();

  /* ── nav / scroll ──────────────────────────────── */
  const nav = $('.nav');
  const toTop = $('#totop');
  const bar = $('#scrollbar');
  function onScroll() {
    const y = scrollY;
    if (nav) nav.classList.toggle('scrolled', y > 8);
    if (toTop) toTop.classList.toggle('show', y > 600);
    if (bar) {
      const h = document.documentElement.scrollHeight - innerHeight;
      bar.style.width = (h > 0 ? (y / h) * 100 : 0) + '%';
    }
    // active section highlight
    const links = $$('.nav-links a[href^="#"]');
    let cur = null;
    links.forEach(a => {
      const sec = a.getAttribute('href').slice(1);
      const el = sec && document.getElementById(sec);
      if (el && el.getBoundingClientRect().top < 120) cur = a;
    });
    if (cur) links.forEach(a => a.classList.toggle('active', a === cur));
  }
  addEventListener('scroll', onScroll, { passive: true });
  onScroll();
  if (toTop) toTop.addEventListener('click', () => scrollTo({ top: 0, behavior: 'smooth' }));

  const burger = $('.nav-burger');
  if (burger) burger.addEventListener('click', () => $('.nav-links').classList.toggle('open'));
  $$('.nav-links a').forEach(a => a.addEventListener('click', () => {
    const nl = $('.nav-links'); if (nl) nl.classList.remove('open');
  }));

  /* ── reveal on scroll ──────────────────────────── */
  const io = new IntersectionObserver(entries => {
    entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
  }, { threshold: .12 });
  $$('.reveal').forEach(el => io.observe(el));

  /* ── animated counters ─────────────────────────── */
  const cio = new IntersectionObserver(entries => {
    entries.forEach(e => {
      if (!e.isIntersecting) return;
      cio.unobserve(e.target);
      const el = e.target;
      const target = parseFloat(el.getAttribute('data-count'));
      const decimals = (el.getAttribute('data-count').split('.')[1] || '').length;
      const dur = 1300, t0 = performance.now();
      const fmt = n => n.toLocaleString('en-US', { maximumFractionDigits: decimals, minimumFractionDigits: decimals });
      function tick(t) {
        const p = Math.min((t - t0) / dur, 1);
        const eased = 1 - Math.pow(1 - p, 3);
        el.textContent = fmt(target * eased);
        if (p < 1) requestAnimationFrame(tick);
      }
      requestAnimationFrame(tick);
    });
  }, { threshold: .5 });
  $$('[data-count]').forEach(el => cio.observe(el));

  /* ── terminal typing ───────────────────────────── */
  const term = $('#typed-terminal');
  if (term) {
    const rows = JSON.parse(term.getAttribute('data-lines') || '[]');
    const pre = term.querySelector('pre');
    let r = 0, c = 0, buf = '';
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduced) { pre.innerHTML = rows.join('\n'); }
    else {
      const tio = new IntersectionObserver(en => {
        if (!en[0].isIntersecting) return;
        tio.disconnect();
        (function type() {
          if (r >= rows.length) { pre.innerHTML = buf; return; }
          const line = rows[r];
          if (c <= line.length) {
            pre.innerHTML = buf + line.slice(0, c).replace(/PASS/g, '<span class="p-pass">PASS</span>').replace(/(PASS|ALL CHECKS PASSED[^<]*)$/g, m => m) + '<span class="cursor"></span>';
            c += 1 + Math.floor(Math.random() * 3);
            setTimeout(type, 8);
          } else {
            buf += line.replace(/PASS/g, '<span class="p-pass">PASS</span>') + '\n';
            r++; c = 0;
            setTimeout(type, 90);
          }
        })();
      }, { threshold: .35 });
      tio.observe(term);
    }
  }

  /* ── toast + copy buttons ──────────────────────── */
  const toastEl = $('#toast');
  let toastTimer = null;
  function toast(msg) {
    if (!toastEl) return;
    toastEl.textContent = msg;
    toastEl.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('show'), 1800);
  }
  document.addEventListener('click', e => {
    const btn = e.target.closest('.copy-btn');
    if (!btn) return;
    const pre = btn.parentElement.querySelector('code, pre') || btn.closest('pre');
    const text = (pre ? pre.textContent : btn.getAttribute('data-copy') || '').trim();
    (navigator.clipboard ? navigator.clipboard.writeText(text) : Promise.reject())
      .then(() => toast(t('ui.copied')))
      .catch(() => {});
  });

  /* ── lightbox ──────────────────────────────────── */
  const lb = $('#lightbox');
  if (lb) {
    const img = lb.querySelector('img'), cap = lb.querySelector('.cap');
    let items = [], idx = 0;
    function open(items_, i) { items = items_; idx = i; show(); lb.classList.add('open'); document.body.style.overflow = 'hidden'; }
    function show() {
      const it = items[idx];
      img.src = it.src; img.alt = it.alt || '';
      cap.textContent = it.cap || '';
    }
    function close() { lb.classList.remove('open'); document.body.style.overflow = ''; }
    lb.querySelector('.x').addEventListener('click', close);
    lb.querySelector('.prev').addEventListener('click', () => { idx = (idx - 1 + items.length) % items.length; show(); });
    lb.querySelector('.next').addEventListener('click', () => { idx = (idx + 1) % items.length; show(); });
    lb.addEventListener('click', e => { if (e.target === lb) close(); });
    addEventListener('keydown', e => {
      if (!lb.classList.contains('open')) return;
      if (e.key === 'Escape') close();
      if (e.key === 'ArrowLeft') { idx = (idx - 1 + items.length) % items.length; show(); }
      if (e.key === 'ArrowRight') { idx = (idx + 1) % items.length; show(); }
    });
    $$('.gal-item').forEach((el, i) => el.addEventListener('click', () => {
      const gallery = $$('.gal-item').map(el => ({
        src: el.getAttribute('data-full') || (el.querySelector('img') || {}).src,
        alt: (el.querySelector('img') || {}).alt,
        cap: (el.querySelector('figcaption') || {}).textContent
      }));
      open(gallery, i);
    }));
  }

  /* ── command palette ───────────────────────────── */
  const overlay = $('#overlay');
  const pal = $('#palette');
  const palInput = pal && pal.querySelector('input');
  const palRes = pal && pal.querySelector('.res');
  let palItems = [], palSel = 0;

  function paletteEntries() {
    const entries = [];
    // pages
    $$('#pal-pages span').forEach(s => {
      const [name, url, icon] = s.getAttribute('data-e').split('|');
      entries.push({ group: t('ui.pages'), icon: icon || '›', name, hint: url, url });
    });
    // actions
    entries.push(
      { group: t('ui.actions'), icon: '☾', name: 'Toggle theme / Сменить тему', hint: '', act: () => $$('[data-theme-toggle]')[0] && $$('[data-theme-toggle]')[0].click() },
      { group: t('ui.actions'), icon: 'РУ', name: 'Switch language RU/EN / Сменить язык', hint: '', act: () => $$('[data-lang-toggle]')[0] && $$('[data-lang-toggle]')[0].click() },
      { group: t('ui.actions'), icon: '↑', name: 'Back to top / Наверх', hint: '', act: () => scrollTo({ top: 0, behavior: 'smooth' }) }
    );
    // theorems from data.js
    (window.HL_THEOREMS || []).forEach(th => {
      entries.push({
        group: t('ui.theorems'), icon: 'T', name: th.id + ' · ' + th.title,
        hint: th.part, url: 'theorems.html?t=' + th.id.toLowerCase(),
        terms: (th.title + ' ' + th.result + ' ' + th.id).toLowerCase()
      });
    });
    return entries;
  }

  function openPalette() {
    if (!pal) return;
    overlay.classList.add('open');
    pal.classList.add('open');
    palInput.value = '';
    renderPal('');
    setTimeout(() => palInput.focus(), 30);
  }
  function closePalette() {
    if (!pal) return;
    overlay.classList.remove('open');
    pal.classList.remove('open');
  }
  function renderPal(q) {
    q = q.trim().toLowerCase();
    const entries = paletteEntries().filter(e => {
      if (!q) return true;
      const hay = ((e.name + ' ' + (e.hint || '') + ' ' + (e.terms || '')) + '').toLowerCase();
      return q.split(/\s+/).every(w => hay.includes(w));
    }).slice(0, 40);
    palItems = entries; palSel = 0;
    if (!entries.length) { palRes.innerHTML = '<div class="pal-empty">' + t('ui.noResults') + '</div>'; return; }
    let html = '', lastGroup = '';
    entries.forEach((e, i) => {
      if (e.group !== lastGroup) {
        html += '<div style="padding:9px 13px 4px;font-size:10.5px;letter-spacing:1.6px;text-transform:uppercase;color:var(--dim);font-weight:700">' + e.group + '</div>';
        lastGroup = e.group;
      }
      html += '<a class="pal-item' + (i === 0 ? ' sel' : '') + '" href="' + (e.url || '#') + '" data-i="' + i + '">' +
        '<span class="ic">' + e.icon + '</span><span class="t"><b>' + e.name + '</b>' +
        (e.hint ? '<span>' + e.hint + '</span>' : '') + '</span>' +
        (e.hint ? '<span class="hint">' + e.hint + '</span>' : '') + '</a>';
    });
    palRes.innerHTML = html;
    $$('.pal-item', palRes).forEach(el => {
      el.addEventListener('click', ev => {
        const e = palItems[+el.getAttribute('data-i')];
        if (e && e.act) { ev.preventDefault(); closePalette(); e.act(); }
        else closePalette();
      });
    });
  }
  if (pal) {
    $$('.palette-btn, [data-palette]').forEach(b => b.addEventListener('click', openPalette));
    overlay.addEventListener('click', closePalette);
    palInput.addEventListener('input', () => renderPal(palInput.value));
    addEventListener('keydown', e => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); openPalette(); }
      if (e.key === '/' && !/INPUT|TEXTAREA/.test(document.activeElement.tagName)) { e.preventDefault(); openPalette(); }
      if (!pal.classList.contains('open')) return;
      if (e.key === 'Escape') closePalette();
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        e.preventDefault();
        palSel = Math.min(Math.max(palSel + (e.key === 'ArrowDown' ? 1 : -1), 0), palItems.length - 1);
        $$('.pal-item', palRes).forEach((el, i) => el.classList.toggle('sel', i === palSel));
        const sel = $('.pal-item.sel', palRes);
        if (sel) sel.scrollIntoView({ block: 'nearest' });
      }
      if (e.key === 'Enter') {
        const e2 = palItems[palSel];
        if (e2) { closePalette(); if (e2.act) e2.act(); else if (e2.url && e2.url !== '#') location.href = e2.url; }
      }
    });
  }

  /* ── deep link ?t=t01 → filter theorem ─────────── */
  const params = new URLSearchParams(location.search);
  if (params.get('t')) {
    addEventListener('DOMContentLoaded', () => {
      const input = $('#theorem-search');
      if (input) { input.value = params.get('t'); input.dispatchEvent(new Event('input')); }
    });
  }

  /* ── constellation hero ────────────────────────── */
  const cv = $('#constellation');
  if (cv && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const ctx = cv.getContext('2d');
    let W, H, pts = [], raf;
    function resize() {
      W = cv.width = cv.offsetWidth * devicePixelRatio;
      H = cv.height = cv.offsetHeight * devicePixelRatio;
      const n = Math.min(90, Math.floor(W * H / 26000));
      pts = Array.from({ length: n }, () => ({
        x: Math.random() * W, y: Math.random() * H,
        vx: (Math.random() - .5) * .16 * devicePixelRatio,
        vy: (Math.random() - .5) * .16 * devicePixelRatio,
        r: (Math.random() * 1.3 + .4) * devicePixelRatio
      }));
    }
    function frame() {
      ctx.clearRect(0, 0, W, H);
      const light = document.documentElement.getAttribute('data-theme') === 'light';
      const dot = light ? '154,123,53' : '201,169,106';
      const line = light ? '154,123,53' : '120,150,200';
      for (const p of pts) {
        p.x += p.vx; p.y += p.vy;
        if (p.x < 0 || p.x > W) p.vx *= -1;
        if (p.y < 0 || p.y > H) p.vy *= -1;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r, 0, 7);
        ctx.fillStyle = 'rgba(' + dot + ',.55)';
        ctx.fill();
      }
      for (let i = 0; i < pts.length; i++) {
        for (let j = i + 1; j < pts.length; j++) {
          const dx = pts[i].x - pts[j].x, dy = pts[i].y - pts[j].y;
          const d2 = dx * dx + dy * dy, R = 130 * devicePixelRatio;
          if (d2 < R * R) {
            ctx.beginPath();
            ctx.moveTo(pts[i].x, pts[i].y);
            ctx.lineTo(pts[j].x, pts[j].y);
            ctx.strokeStyle = 'rgba(' + line + ',' + (0.14 * (1 - Math.sqrt(d2) / R)) + ')';
            ctx.lineWidth = devicePixelRatio * .7;
            ctx.stroke();
          }
        }
      }
      raf = requestAnimationFrame(frame);
    }
    resize(); frame();
    addEventListener('resize', () => { cancelAnimationFrame(raf); resize(); frame(); });
    document.addEventListener('visibilitychange', () => {
      if (document.hidden) cancelAnimationFrame(raf); else { cancelAnimationFrame(raf); frame(); }
    });
  }
})();
