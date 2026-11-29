/* ══════════════════════════════════════════════════════════════════
   HODGE LABORATORY — site2.js (v2 upgrade layer)
   Preloader · custom cursor · ambient orbs · shortcut modal ·
   share row · heading anchors · hodge-diamond explorer ·
   live CI status · data observatory charts · timeline progress ·
   easter egg · service-worker registration
   Depends on site.js helpers being loaded first (window scope safe).
   ══════════════════════════════════════════════════════════════════ */
(function () {
  'use strict';
  var reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;

  function cssVar(name, fb) {
    var v = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
    return v || fb || '#888';
  }

  /* ── 1. Preloader ─────────────────────────────────── */
  (function preloader() {
    var pl = document.getElementById('preloader');
    if (!pl) {
      pl = document.createElement('div');
      pl.id = 'preloader';
      pl.innerHTML = '<div class="pl-sig">&#8459;</div>' +
        '<div class="pl-name">Hodge Laboratory</div>' +
        '<div class="pl-bar"><i></i></div>';
      document.body.insertBefore(pl, document.body.firstChild);
    }
    var bar = pl.querySelector('.pl-bar i');
    var p = 0;
    var tick = setInterval(function () {
      p = Math.min(p + 9 + Math.random() * 16, 92);
      bar.style.width = p + '%';
    }, 90);
    function finish() {
      clearInterval(tick);
      bar.style.width = '100%';
      setTimeout(function () { pl.classList.add('done'); }, 260);
      setTimeout(function () { if (pl.parentNode) pl.parentNode.removeChild(pl); }, 1100);
    }
    if (document.readyState === 'complete') finish();
    else addEventListener('load', finish);
    setTimeout(finish, 2600); /* failsafe */
  })();

  /* ── 2. Custom cursor ─────────────────────────────── */
  (function cursor() {
    if (reduced || matchMedia('(pointer: coarse)').matches) return;
    var dot = document.createElement('div');
    dot.id = 'cursor-dot';
    var ring = document.createElement('div');
    ring.id = 'cursor-ring';
    document.body.append(dot, ring);
    var x = -100, y = -100, rx = -100, ry = -100;
    addEventListener('mousemove', function (e) { x = e.clientX; y = e.clientY; });
    (function loop() {
      rx += (x - rx) * 0.16;
      ry += (y - ry) * 0.16;
      dot.style.transform = 'translate(' + x + 'px,' + y + 'px)';
      ring.style.transform = 'translate(' + rx + 'px,' + ry + 'px)';
      requestAnimationFrame(loop);
    })();
    document.addEventListener('mouseover', function (e) {
      var hot = e.target.closest('a, button, .rung, .cert, [data-hot]');
      ring.classList.toggle('hot', !!hot);
    });
  })();

  /* ── 3. Ambient orbs ──────────────────────────────── */
  (function orbs() {
    if (reduced) return;
    var n = 3;
    for (var i = 0; i < n; i++) {
      var orb = document.createElement('div');
      orb.className = 'orb orb-' + (i + 1);
      document.body.appendChild(orb);
    }
  })();

  /* ── 4. Shortcut hint modal (press ?) ─────────────── */
  (function shortcuts() {
    var made = false;
    function build() {
      if (made) return;
      made = true;
      var m = document.createElement('div');
      m.className = 'hl-modal';
      m.id = 'hl-shortcuts';
      var ru = document.documentElement.getAttribute('lang') === 'ru';
      var rows = ru
        ? [['/', 'поиск по сайту'], ['Ctrl + K', 'командная палитра'], ['T', 'сменить тему'],
           ['L', 'сменить язык'], ['G then H', 'домой'], ['?', 'эта справка']]
        : [['/', 'search the site'], ['Ctrl + K', 'command palette'], ['T', 'toggle theme'],
           ['L', 'toggle language'], ['G then H', 'go home'], ['?', 'this help']];
      var html = '<div class="hl-modal-card"><h3>' + (ru ? 'Горячие клавиши' : 'Keyboard shortcuts') + '</h3>';
      rows.forEach(function (r) {
        html += '<div class="hl-sc-row"><kbd>' + r[0] + '</kbd><span>' + r[1] + '</span></div>';
      });
      html += '<div class="hl-sc-foot">ESC — ' + (ru ? 'закрыть' : 'close') + '</div></div>';
      m.innerHTML = html;
      document.body.appendChild(m);
      m.addEventListener('click', function (e) { if (e.target === m) m.classList.remove('open'); });
    }
    addEventListener('keydown', function (e) {
      if (/INPUT|TEXTAREA/.test(document.activeElement.tagName)) return;
      if (e.key === '?') { build(); document.getElementById('hl-shortcuts').classList.toggle('open'); }
      if (e.key === 'Escape') {
        var m = document.getElementById('hl-shortcuts');
        if (m) m.classList.remove('open');
      }
    });
  })();

  /* ── 5. Share row (copy link / twitter / telegram) ── */
  (function share() {
    var host = document.querySelector('[data-share-row]');
    if (!host) return;
    var ru = document.documentElement.getAttribute('lang') === 'ru';
    function mk(label, fn) {
      var b = document.createElement('button');
      b.className = 'btn btn-ghost share-btn';
      b.type = 'button';
      b.textContent = label;
      b.addEventListener('click', fn);
      host.appendChild(b);
    }
    mk('🔗 ' + (ru ? 'Ссылка' : 'Copy link'), function () {
      (navigator.clipboard ? navigator.clipboard.writeText(location.href) :
        Promise.reject()).then(function () {
          var t = document.getElementById('toast');
          if (t) { t.textContent = ru ? 'Ссылка скопирована' : 'Link copied'; t.classList.add('show');
            setTimeout(function () { t.classList.remove('show'); }, 1800); }
        }).catch(function () {});
    });
    mk('𝕏', function () {
      open('https://twitter.com/intent/tweet?text=' +
        encodeURIComponent('Hodge Laboratory — The Dynamic Principle') +
        '&url=' + encodeURIComponent(location.href), '_blank', 'noopener');
    });
    mk('✈', function () {
      open('https://t.me/share/url?url=' + encodeURIComponent(location.href) +
        '&text=' + encodeURIComponent('Hodge Laboratory — The Dynamic Principle'), '_blank', 'noopener');
    });
  })();

  /* ── 6. Heading anchors (#links on hover) ─────────── */
  (function anchors() {
    var hs = document.querySelectorAll('h2[id], h3[id]');
    hs.forEach(function (h) {
      var a = document.createElement('a');
      a.className = 'h-anchor';
      a.href = '#' + h.id;
      a.textContent = '#';
      a.setAttribute('aria-label', 'link to ' + h.id);
      h.appendChild(a);
    });
  })();

  /* ── 7. Hodge-diamond explorer (data page) ────────── */
  (function diamond() {
    var host = document.getElementById('hodge-diamond');
    if (!host || !window.HL_DIAMOND) return;
    var d = window.HL_DIAMOND;
    var p = 0, q = 0;
    host.innerHTML =
      '<div class="dmd-wrap"><div class="dmd-grid"></div>' +
      '<div class="dmd-info"><div class="dmd-pos"></div><div class="dmd-note"></div></div></div>';
    var grid = host.querySelector('.dmd-grid');
    var pos = host.querySelector('.dmd-pos');
    var note = host.querySelector('.dmd-note');
    var R = 7, cells = {};
    for (var i = -R; i <= R; i++) {
      for (var j = Math.max(-R, -R - i); j <= Math.min(R, R - i); j++) {
        var c = document.createElement('button');
        c.className = 'dmd-cell';
        c.dataset.i = i; c.dataset.j = j;
        c.type = 'button';
        grid.appendChild(c);
        cells[i + ',' + j] = c;
      }
    }
    function show(i, j) {
      p = i; q = j;
      Object.keys(cells).forEach(function (k) {
        var ii = +k.split(',')[0], jj = +k.split(',')[1];
        cells[k].classList.toggle('in', Math.abs(i) + Math.abs(j) <= 15 && Math.abs(ii - i) + Math.abs(jj - j) === 0);
        cells[k].classList.toggle('sel', ii === i && jj === j);
        cells[k].classList.toggle('dim', Math.abs(ii - i) + Math.abs(jj - j) > 2);
      });
      var key = 'h' + p + ',' + q;
      var meta = d.cells && d.cells[key];
      pos.textContent = 'H^{p,q} = H^{' + p + ',' + q + '}';
      note.textContent = meta || (window.HL_DIAMOND_NOTE && window.HL_DIAMOND_NOTE(p, q)) || '';
    }
    grid.addEventListener('click', function (e) {
      var b = e.target.closest('.dmd-cell');
      if (b) show(+b.dataset.i, +b.dataset.j);
    });
    show(0, 0);
  })();

  /* ── 8. Live CI status badge ──────────────────────── */
  (function ciStatus() {
    var host = document.querySelector('[data-ci-status]');
    if (!host) return;
    var shields = 'https://img.shields.io/github/actions/workflow/status/' +
      'wild8highlander/hodge-laboratory/ci.yml?style=flat-square&label=CI';
    var img = new Image();
    img.alt = 'CI status';
    img.src = shields;
    host.appendChild(img);
  })();

  /* ── 9. Data observatory charts (canvas, no deps) ── */
  (function charts() {
    if (!window.HL_CHARTS) return;
    document.querySelectorAll('[data-chart]').forEach(function (cv) {
      var key = cv.getAttribute('data-chart');
      var spec = window.HL_CHARTS[key];
      if (!spec) return;
      var ctx = cv.getContext('2d');
      var W = cv.width = cv.clientWidth * 2;
      var H = cv.height = (cv.clientHeight || 220) * 2;
      var gold = cssVar('--gold', '#c9a96a');
      var line = cssVar('--line', '#22304a');
      var mut = cssVar('--mut', '#8fa3b8');
      var vals = spec.values, labels = spec.labels || [];
      var max = Math.max.apply(null, vals), min = Math.min.apply(null, vals);
      var pad = 30 * 2;
      ctx.strokeStyle = line; ctx.fillStyle = mut;
      ctx.font = '20px JetBrains Mono, monospace';
      vals.forEach(function (v, i) {
        var x = pad + (W - 2 * pad) * i / (vals.length - 1);
        var y = H - pad - (H - 2 * pad) * (v - min) / ((max - min) || 1);
        if (i) {
          ctx.beginPath();
          ctx.strokeStyle = gold;
          ctx.lineWidth = 3;
          ctx.moveTo(pad + (W - 2 * pad) * (i - 1) / (vals.length - 1),
                     H - pad - (H - 2 * pad) * (vals[i - 1] - min) / ((max - min) || 1));
          ctx.lineTo(x, y);
          ctx.stroke();
        }
        ctx.beginPath();
        ctx.fillStyle = gold;
        ctx.arc(x, y, 5, 0, 7);
        ctx.fill();
        if (labels[i]) {
          ctx.fillStyle = mut;
          ctx.fillText(labels[i], x - 14, H - 6);
        }
      });
    });
  })();

  /* ── 10. Timeline progress line ───────────────────── */
  (function timeline() {
    var tl = document.querySelector('.timeline');
    if (!tl) return;
    var bar = document.createElement('div');
    bar.className = 'tl-progress';
    tl.appendChild(bar);
    function upd() {
      var r = tl.getBoundingClientRect();
      var vh = innerHeight;
      var seen = Math.min(Math.max(vh * 0.7 - r.top, 0), r.height);
      bar.style.height = seen + 'px';
    }
    addEventListener('scroll', upd, { passive: true });
    upd();
  })();

  /* ── 11. Easter egg (type "hodge") ────────────────── */
  (function egg() {
    var buf = '';
    function burst() {
      var colors = [cssVar('--gold', '#c9a96a'), cssVar('--blue', '#5a8dd6'), '#e5484d'];
      for (var i = 0; i < 60; i++) {
        var s = document.createElement('span');
        s.textContent = ['ℋ', '∂', 'λ', '∑', 'π'][i % 5];
        s.style.cssText = 'position:fixed;z-index:9999;pointer-events:none;font-size:' +
          (14 + Math.random() * 26) + 'px;color:' + colors[i % 3] +
          ';left:' + (innerWidth / 2) + 'px;top:' + (innerHeight / 2) + 'px;';
        document.body.appendChild(s);
        var ang = Math.random() * Math.PI * 2;
        var dx = Math.cos(ang) * (120 + Math.random() * 260);
        var dy = Math.sin(ang) * (120 + Math.random() * 260) + 200;
        s.animate([
          { transform: 'translate(0,0) rotate(0)', opacity: 1 },
          { transform: 'translate(' + dx + 'px,' + dy + 'px) rotate(' + (Math.random() * 720 - 360) + 'deg)', opacity: 0 }
        ], { duration: 1200 + Math.random() * 800, easing: 'cubic-bezier(.16,.84,.44,1)' })
          .onfinish = function () { this.effect.target.remove(); };
      }
      var t = document.getElementById('toast');
      if (t) { t.textContent = 'ℋ The ladder unfolds!'; t.classList.add('show');
        setTimeout(function () { t.classList.remove('show'); }, 2600); }
    }
    addEventListener('keydown', function (e) {
      if (/INPUT|TEXTAREA/.test(document.activeElement.tagName)) return;
      if (e.key.length !== 1) return;
      buf = (buf + e.key.toLowerCase()).slice(-5);
      if (buf === 'hodge') { buf = ''; burst(); }
    });
  })();

  /* ── 12. Service worker (https only, self-healing) ── */
  (function sw() {
    if (!('serviceWorker' in navigator)) return;
    if (location.protocol !== 'https:') return;
    if (/localhost|127\.0\.0\.1/.test(location.hostname)) return;

    function reg() {
      return navigator.serviceWorker.register('sw.js', { updateViaCache: 'none', scope: './' });
    }

    addEventListener('load', function () {
      reg().then(function (r) {
        /* periodic update checks so fixes reach users without a manual reload */
        setInterval(function () { r.update().catch(function () {}); }, 30 * 60 * 1000);
        /* reload once when a freshly installed SW takes control */
        if (!sessionStorage.getItem('hl:swReloaded')) {
          navigator.serviceWorker.addEventListener('controllerchange', function () {
            if (sessionStorage.getItem('hl:swReloaded')) return;
            sessionStorage.setItem('hl:swReloaded', '1');
            location.reload();
          });
        }
      }).catch(function () {});
    });

    /* connectivity toasts: the user always knows why content may be stale */
    var ru = false;
    try { ru = localStorage.getItem('hl:lang') === 'ru'; } catch (e) {}
    addEventListener('offline', function () {
      toastNet(ru ? 'Нет связи — показана офлайн-версия' : 'Offline — showing cached pages');
    });
    addEventListener('online', function () {
      toastNet(ru ? 'Связь восстановлена — обновляем' : 'Back online — refreshing');
      reg().then(function (r) { return r.update(); }).catch(function () {});
    });
  })();

  /* ── 13. Reset site cache (footer control + API) ──── */
  (function resetCtl() {
    window.HL_RESET_CACHE = function () {
      var swJob = (navigator.serviceWorker)
        ? navigator.serviceWorker.getRegistrations()
            .then(function (rs) { rs.forEach(function (r) { r.unregister(); }); })
            .catch(function () {})
        : Promise.resolve();
      var cacheJob = (window.caches && caches.keys)
        ? caches.keys().then(function (keys) {
            return Promise.all(keys.map(function (k) { return caches.delete(k); }));
          }).catch(function () {})
        : Promise.resolve();
      Promise.all([swJob, cacheJob]).then(function () {
        try { sessionStorage.setItem('hl:swReloaded', '1'); } catch (e) {}
        location.reload(true);
      });
    };

    function wire() {
      var fb = document.querySelector('.foot-base');
      if (!fb || fb.querySelector('.reset-cache')) return;
      var a = document.createElement('a');
      a.href = '#';
      a.className = 'reset-cache';
      a.title = 'Unregister the service worker and wipe all offline caches';
      a.setAttribute('data-nosearch', '');
      a.style.cssText = 'cursor:pointer;opacity:.7';
      a.textContent = '⟳ Reset site cache';
      a.addEventListener('click', function (e) { e.preventDefault(); window.HL_RESET_CACHE(); });
      fb.appendChild(a);
    }
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', wire);
    } else { wire(); }
  })();

  /* tiny toast used by the connectivity notices (site.js toast is private) */
  function toastNet(msg) {
    var el = document.getElementById('toast');
    if (!el) return;
    el.textContent = msg;
    el.classList.add('show');
    setTimeout(function () { el.classList.remove('show'); }, 2600);
  }

})();
