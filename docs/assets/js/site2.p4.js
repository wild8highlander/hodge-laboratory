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

  /* ── 11. Easter egg: type "hodge" ─────────────────── */
  (function egg() {
    var buf = '';
    var cv = document.createElement('canvas');
    cv.id = 'fx';
    document.body.appendChild(cv);
    var ctx = cv.getContext('2d');
    var parts = [], raf = null;
    function size() {
      cv.width = innerWidth * devicePixelRatio;
      cv.height = innerHeight * devicePixelRatio;
      ctx.setTransform(devicePixelRatio, 0, 0, devicePixelRatio, 0, 0);
    }
    size();
    addEventListener('resize', size);
    function burst() {
      var cx = innerWidth / 2, cy = innerHeight * 0.42;
      var colors = ['#c9a96a', '#e3c98f', '#5b9bd5', '#a78bfa', '#67e8f9'];
      for (var i = 0; i < 130; i++) {
        var a = Math.random() * Math.PI * 2;
        var sp = 2.5 + Math.random() * 7;
        parts.push({
          x: cx, y: cy,
          vx: Math.cos(a) * sp, vy: Math.sin(a) * sp - 2.4,
          r: 1.6 + Math.random() * 3.4,
          life: 1, col: colors[i % colors.length],
          ch: Math.random() < 0.22 ? '\u210B' : null
        });
      }
      if (!raf) (function loop() {
        ctx.clearRect(0, 0, innerWidth, innerHeight);
        parts = parts.filter(function (p) { return p.life > 0; });
        parts.forEach(function (p) {
          p.x += p.vx; p.y += p.vy; p.vy += 0.11; p.life -= 0.012;
          ctx.globalAlpha = Math.max(p.life, 0);
          if (p.ch) {
            ctx.fillStyle = p.col;
            ctx.font = (p.r * 7) + 'px Playfair Display, serif';
            ctx.fillText(p.ch, p.x, p.y);
          } else {
            ctx.beginPath();
            ctx.arc(p.x, p.y, p.r, 0, 7);
            ctx.fillStyle = p.col;
            ctx.fill();
          }
        });
        ctx.globalAlpha = 1;
        raf = parts.length ? requestAnimationFrame(loop) : null;
        if (!raf) ctx.clearRect(0, 0, innerWidth, innerHeight);
      })();
      var t = document.getElementById('toast');
      if (t) { t.textContent = '\u2726 The Dynamic Principle acknowledges you \u2726';
        t.classList.add('show');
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
      a.textContent = '\u27F3 Reset site cache';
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
