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
    if (reduced || !matchMedia('(pointer: fine)').matches) return;
    var dot = document.createElement('div'); dot.id = 'cur-dot';
    var ring = document.createElement('div'); ring.id = 'cur-ring';
    document.body.appendChild(dot); document.body.appendChild(ring);
    var x = -100, y = -100, rx = -100, ry = -100, on = false;
    document.addEventListener('mousemove', function (e) {
      x = e.clientX; y = e.clientY;
      if (!on) { on = true; document.body.classList.add('cur-on'); rx = x; ry = y; }
      var t = e.target;
      var hot = t.closest && t.closest('a, button, .card, summary, [role="button"], input, .rung, .dia-pick');
      ring.classList.toggle('hot', !!hot);
    });
    document.addEventListener('mouseleave', function () {
      on = false; document.body.classList.remove('cur-on');
    });
    (function loop() {
      rx += (x - rx) * 0.16; ry += (y - ry) * 0.16;
      dot.style.left = x + 'px'; dot.style.top = y + 'px';
      ring.style.left = rx + 'px'; ring.style.top = ry + 'px';
      requestAnimationFrame(loop);
    })();
  })();

  /* ── 3. Ambient orbs on hero/page-hero ────────────── */
  (function orbs() {
    var host = document.querySelector('.hero, .page-hero');
    if (!host || reduced) return;
    ['orb orb-1', 'orb orb-2', 'orb orb-3'].forEach(function (cls) {
      var d = document.createElement('div');
      d.className = cls;
      host.insertBefore(d, host.firstChild);
    });
  })();

  /* ── 4. Shortcut modal (?) ────────────────────────── */
  (function shortcuts() {
    var ov = document.createElement('div'); ov.id = 'keys-overlay';
    ov.innerHTML =
      '<div class="keys-modal" role="dialog" aria-label="Keyboard shortcuts">' +
      '<h3>Keyboard shortcuts</h3>' +
      '<div class="kr"><b>Search / command palette</b><span><kbd>Ctrl</kbd><kbd>K</kbd> or <kbd>/</kbd></span></div>' +
      '<div class="kr"><b>This help</b><span><kbd>?</kbd></span></div>' +
      '<div class="kr"><b>Toggle theme</b><span><kbd>Shift</kbd><kbd>D</kbd></span></div>' +
      '<div class="kr"><b>Back to top</b><span><kbd>Shift</kbd><kbd>T</kbd></span></div>' +
      '<div class="kr"><b>Navigate palette</b><span><kbd>&#8593;</kbd><kbd>&#8595;</kbd> + <kbd>Enter</kbd></span></div>' +
      '<div class="kr"><b>Lightbox photos</b><span><kbd>&#8592;</kbd><kbd>&#8594;</kbd></span></div>' +
      '<div class="kr"><b>Close anything</b><span><kbd>Esc</kbd></span></div>' +
      '<div class="kx">Tip: type <b style="color:var(--gold)">hodge</b> anywhere&#8230;</div>' +
      '</div>';
    document.body.appendChild(ov);
    function close() { ov.classList.remove('open'); }
    ov.addEventListener('click', function (e) { if (e.target === ov) close(); });
    addEventListener('keydown', function (e) {
      var typing = /INPUT|TEXTAREA/.test(document.activeElement.tagName);
      if (e.key === '?' && !typing) {
        var pal = document.getElementById('palette');
        if (pal && pal.classList.contains('open')) return;
        e.preventDefault(); ov.classList.toggle('open');
      }
      if (e.key === 'Escape') close();
      if (e.shiftKey && !typing) {
        if (e.key === 'D' || e.key === 'В') {
          var tb = document.querySelector('[data-theme-toggle]');
          if (tb) tb.click();
        }
        if (e.key === 'T' || e.key === 'Е') {
          scrollTo({ top: 0, behavior: reduced ? 'auto' : 'smooth' });
        }
      }
    });
  })();

  /* ── 5. Share row in footer ───────────────────────── */
  (function share() {
    var foot = document.querySelector('footer .wrap');
    if (!foot) return;
    var row = document.createElement('div');
    row.className = 'share-row';
    var url = encodeURIComponent(location.href);
    var title = encodeURIComponent(document.title);
    row.innerHTML =
      '<span class="s-label">Share</span>' +
      '<button type="button" data-s="copy" title="Copy link">&#128279; Copy link</button>' +
      '<a href="https://t.me/share/url?url=' + url + '&text=' + title + '" target="_blank" rel="noopener">Telegram</a>' +
      '<a href="https://twitter.com/intent/tweet?url=' + url + '&text=' + title + '" target="_blank" rel="noopener">X / Twitter</a>' +
      '<a href="mailto:?subject=' + title + '&body=' + url + '">Email</a>';
    foot.appendChild(row);
    row.querySelector('[data-s="copy"]').addEventListener('click', function () {
      var u = location.href;
      if (navigator.clipboard) {
        navigator.clipboard.writeText(u).then(function () {
          var t = document.getElementById('toast');
          if (t) { t.textContent = 'Link copied'; t.classList.add('show');
            setTimeout(function () { t.classList.remove('show'); }, 1600); }
        });
      }
    });
    if (navigator.share) {
      var b = document.createElement('button');
      b.type = 'button'; b.innerHTML = '&#128640; More&#8230;';
      b.addEventListener('click', function () {
        navigator.share({ title: document.title, url: location.href }).catch(function () {});
      });
      row.appendChild(b);
    }
  })();

  /* ── 6. Heading anchor buttons (&#182;) ───────────── */
  (function anchors() {
    document.querySelectorAll('section[id] h2, section[id] h3').forEach(function (h) {
      if (h.querySelector('.anchor-btn')) return;
      var sec = h.closest('section[id]');
      var btn = document.createElement('a');
      btn.className = 'anchor-btn';
      btn.href = '#' + sec.id;
      btn.textContent = '\u00B6';
      btn.title = 'Link to this section';
      btn.addEventListener('click', function (ev) {
        ev.preventDefault();
        var u = location.origin + location.pathname + '#' + sec.id;
        if (navigator.clipboard) navigator.clipboard.writeText(u).catch(function () {});
        history.replaceState(null, '', '#' + sec.id);
        var t = document.getElementById('toast');
        if (t) { t.textContent = 'Section link copied'; t.classList.add('show');
          setTimeout(function () { t.classList.remove('show'); }, 1600); }
      });
      h.appendChild(btn);
    });
  })();


})();

  /* chained part loader: async=false guarantees execution order */
  (function () {
    var s = document.createElement('script');
    s.src = 'assets/js/site2.p2.js';
    s.async = false;
    document.head.appendChild(s);
  })();
