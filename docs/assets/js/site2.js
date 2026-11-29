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

  /* ── 7. Hodge diamond explorer ────────────────────── */
  window.HL_DIAMONDS = {
    torus: { name: 'Calibration torus', sub: 'elliptic curve · genus 1',
      note: 'The genus-1 rung: <b>h<sup>1,0</sup> = h<sup>0,1</sup> = 1</b>. The whole Dynamic Principle is calibrated on this diamond before climbing.',
      rows: [[1], [1, 1], [1]] },
    k3: { name: 'K3 · Fermat quartic', sub: 'surface · &#961; = 20 = max',
      note: 'The K3 diamond: <b>h<sup>1,1</sup> = 20</b> — the Picard rank attains the Shioda maximum; Gram lattice signature (1, 19), determinant 64 = 2&#8310;.',
      rows: [[1], [0, 0], [1, 20, 1], [0, 0], [1]] },
    klein: { name: 'Klein quartic', sub: 'genus 3 · j = &#8722;3375',
      note: 'The Klein quartic rung: genus 3, so <b>h<sup>1,0</sup> = h<sup>0,1</sup> = 3</b>. Jacobian with j = &#8722;3375 = &#8722;15&#179;, &#916; = &#8722;7&#179;.',
      rows: [[1], [3, 3], [1]] },
    f7: { name: 'Fermat 7 · Hurwitz', sub: 'genus 15 · census h&#8327; = 15',
      note: 'First cubic rung: <b>h<sup>1,0</sup> = 15</b> — the conductor census h&#8327; = 15; the cubic layer lives in &#8484;[&#950;]/(&#934;&#8327;).',
      rows: [[1], [15, 15], [1]] },
    f9: { name: 'Fermat 9 · Macbeath', sub: 'genus 28 · 28 = 1 + 27',
      note: 'Second cubic rung: <b>h<sup>1,0</sup> = 28</b> = 1 + 27 by conductors 3 and 9; Cardano arguments become roots of unity.',
      rows: [[1], [28, 28], [1]] },
    f15: { name: 'Fermat 15', sub: 'genus 91 · 91 = 1 + 6 + 84',
      note: 'Cyclotomic stand: <b>h<sup>1,0</sup> = 91</b> = 1 + 6 + 84; radical b_Ch(15) = (7 &#8722; &#8730;5 &#8722; &#8730;(30&#8722;6&#8730;5))/8.',
      rows: [[1], [91, 91], [1]] },
    f30: { name: 'Fermat 30', sub: 'genus 406 · 406 = 1+6+9+30+84+276',
      note: 'The summit: <b>h<sup>1,0</sup> = 406</b> = 1 + 6 + 9 + 30 + 84 + 276; SNF (1,1,5,5,15,15,15,15); disc = 3&#8308;&#183;5&#8310; = 1125&#178;.',
      rows: [[1], [406, 406], [1]] }
  };
  (function diamond() {
    var cv = document.getElementById('dia-canvas');
    var box = cv && cv.closest('.dia-canvas-card');
    if (!cv || !box) return;
    var note = box.querySelector('.dia-note');
    var ctx = cv.getContext('2d');
    var cur = null, t0 = 0;

    function draw(key) {
      var d = window.HL_DIAMONDS[key];
      if (!d) return;
      cur = key; t0 = performance.now();
      if (note) note.innerHTML = '<b>' + d.name + '</b> — ' + d.sub + '<br>' + d.note;
      render();
    }
    function render() {
      if (!cur) return;
      var d = window.HL_DIAMONDS[cur];
      var W = cv.offsetWidth, H = Math.max(300, Math.min(430, W * 0.72));
      var dpr = Math.min(devicePixelRatio || 1, 2);
      cv.width = W * dpr; cv.height = H * dpr;
      cv.style.height = H + 'px';
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, W, H);

      var rows = d.rows, maxW = Math.max.apply(null, rows.map(function (r) { return r.length; }));
      var cell = Math.min(76, (W - 60) / maxW);
      var cx = W / 2, cy = H / 2;
      var prog = reduced ? 1 : Math.min(1, (performance.now() - t0) / 650);
      var ease = 1 - Math.pow(1 - prog, 3);
      var gold = cssVar('--gold', '#c9a96a');
      var mut = cssVar('--mut', '#8fa3b8');
      var line = cssVar('--line', 'rgba(120,150,200,.16)');
      var txt = cssVar('--txt', '#e8eef6');

      rows.forEach(function (row, ri) {
        var n = row.length;
        row.forEach(function (v, ci) {
          var x = cx + (ci - (n - 1) / 2) * cell;
          var y = cy + (ri - (rows.length - 1) / 2) * cell * 0.78;
          var s = cell / 2 - 4;
          var app = Math.max(0, Math.min(1, prog * 1.6 - ri * 0.12));
          ctx.save();
          ctx.translate(x, y);
          ctx.scale(ease, ease);
          ctx.globalAlpha = app;
          ctx.beginPath();
          ctx.moveTo(0, -s); ctx.lineTo(s, 0); ctx.lineTo(0, s); ctx.lineTo(-s, 0);
          ctx.closePath();
          if (v > 0) {
            var g = ctx.createLinearGradient(0, -s, 0, s);
            g.addColorStop(0, 'rgba(201,169,106,.55)');
            g.addColorStop(1, 'rgba(201,169,106,.16)');
            ctx.fillStyle = g;
            ctx.fill();
            ctx.strokeStyle = 'rgba(201,169,106,.85)';
            ctx.lineWidth = 1.4;
            ctx.stroke();
            ctx.fillStyle = txt;
            ctx.font = '600 ' + Math.min(16, cell / 4.4) + 'px Inter, sans-serif';
            ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
            ctx.fillText(String(v), 0, 0);
          } else {
            ctx.strokeStyle = line;
            ctx.lineWidth = 1;
            ctx.setLineDash([4, 4]);
            ctx.stroke();
            ctx.setLineDash([]);
          }
          ctx.restore();
        });
      });
      /* row labels h^{p,q} */
      ctx.fillStyle = mut;
      ctx.font = '11px JetBrains Mono, monospace';
      ctx.textAlign = 'right';
      ctx.fillText('h\u2070\u2070', cx - maxW * cell / 2 - 12, cy - (rows.length - 1) / 2 * cell * 0.78);
      ctx.fillText('h\u00b9\u2070', cx - 1 * cell / 2 - 14, cy - (rows.length - 3) / 2 * cell * 0.78);
      ctx.fillText('h\u00b9\u00b9', cx - maxW * cell / 2 - 12, cy);
      if (prog < 1) requestAnimationFrame(render);
    }
    document.querySelectorAll('.dia-pick').forEach(function (b) {
      b.addEventListener('click', function () {
        document.querySelectorAll('.dia-pick').forEach(function (x) { x.classList.remove('sel'); });
        b.classList.add('sel');
        draw(b.getAttribute('data-dia'));
      });
    });
    var sel = document.querySelector('.dia-pick.sel');
    draw(sel ? sel.getAttribute('data-dia') : 'f30');
    addEventListener('resize', function () { if (cur) { t0 = performance.now() - 660; render(); } });
  })();

  /* ── 8. Live status (GitHub API, graceful) ────────── */
  (function live() {
    var host = document.getElementById('live-status');
    if (!host) return;
    var REPO = 'wild8highlander/hodge-laboratory';
    var KEY = 'hl:live-cache';
    var TTL = 5 * 60 * 1000;

    function cell(k, vHtml, sub) {
      return '<div class="status-cell"><div class="sc-k">' + k + '</div>' +
        '<div class="sc-v">' + vHtml + '</div>' +
        (sub ? '<div class="sc-sub">' + sub + '</div>' : '') + '</div>';
    }
    function paint(data, liveTag) {
      var html = '';
      if (data.run) {
        var ok = data.run.conclusion === 'success';
        var run = data.run;
        var state = run.status === 'completed'
          ? (ok ? 'ok' : 'bad')
          : 'wait';
        var dotc = state === 'ok' ? 'ok' : state === 'bad' ? 'bad' : 'wait';
        var label = run.status === 'completed'
          ? (ok ? 'PASS' : (run.conclusion || 'failed').toUpperCase())
          : 'running&#8230;';
        html += cell('Pages deploy · latest run', '<span class="dot ' + dotc + '"></span> ' + label,
          '#' + run.id + ' · ' + (run.created_at || '').replace('T', ' ').slice(0, 16) + ' UTC');
      } else {
        html += cell('Pages deploy', '<span class="dot"></span> —', 'status unavailable');
      }
      html += cell('Stars', '&#9733; ' + (data.stars != null ? data.stars : '—'));
      html += cell('Forks', '&#8942;&#8942; ' + (data.forks != null ? data.forks : '—'));
      html += cell('Open issues', '&#9678; ' + (data.issues != null ? data.issues : '—'));
      if (data.release) {
        html += cell('Latest release', data.release.tag_name,
          (data.release.published_at || '').slice(0, 10));
      } else {
        html += cell('Latest release', 'v1.1.2', '2026-09-22');
      }
      host.innerHTML = html + (liveTag ? '<div class="status-live-tag">live · github api</div>' : '');
    }
    var cached = null;
    try { cached = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) {}
    if (cached && Date.now() - cached.at < TTL) { paint(cached.data, false); return; }

    paint({}, false);
    Promise.all([
      fetch('https://api.github.com/repos/' + REPO).then(function (r) { return r.ok ? r.json() : null; }),
      fetch('https://api.github.com/repos/' + REPO + '/actions/workflows/pages.yml/runs?per_page=1').then(function (r) { return r.ok ? r.json() : null; }),
      fetch('https://api.github.com/repos/' + REPO + '/releases/latest').then(function (r) { return r.ok ? r.json() : null; })
    ]).then(function (rs) {
      var repo = rs[0], runs = rs[1], rel = rs[2];
      var data = {
        stars: repo ? repo.stargazers_count : null,
        forks: repo ? repo.forks_count : null,
        issues: repo ? repo.open_issues_count : null,
        run: runs && runs.workflow_runs && runs.workflow_runs[0] ? {
          id: runs.workflow_runs[0].id,
          status: runs.workflow_runs[0].status,
          conclusion: runs.workflow_runs[0].conclusion,
          created_at: runs.workflow_runs[0].created_at
        } : null,
        release: rel && rel.tag_name ? { tag_name: rel.tag_name, published_at: rel.published_at } : null
      };
      paint(data, true);
      try { localStorage.setItem(KEY, JSON.stringify({ at: Date.now(), data: data })); } catch (e) {}
    }).catch(function () { paint({}, false); });
  })();

  /* ── 9. Data observatory charts ───────────────────── */
  (function charts() {
    var host = document.getElementById('dash');
    if (!host) return;
    var tip = document.createElement('div');
    tip.className = 'chart-tip';
    host.appendChild(tip);

    function setup(cv) {
      var dpr = Math.min(devicePixelRatio || 1, 2);
      var W = cv.offsetWidth, H = cv.offsetHeight;
      cv.width = W * dpr; cv.height = H * dpr;
      var ctx = cv.getContext('2d');
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      return { ctx: ctx, W: W, H: H };
    }
    function pal() {
      return {
        gold: cssVar('--gold', '#c9a96a'),
        gold2: cssVar('--gold2', '#e3c98f'),
        mut: cssVar('--mut', '#8fa3b8'),
        dim: cssVar('--dim', '#64748e'),
        line: 'rgba(120,150,200,.22)',
        txt: cssVar('--txt', '#e8eef6'),
        blue: cssVar('--blue', '#5b9bd5'),
        violet: cssVar('--violet', '#a78bfa'),
        green: cssVar('--green', '#5bbf7a'),
        cyan: cssVar('--cyan', '#67e8f9')
      };
    }
    function animIn(cv, fn) {
      if (reduced) { fn(1); return; }
      var t0 = null;
      function step(ts) {
        if (!t0) t0 = ts;
        var p = Math.min((ts - t0) / 800, 1);
        fn(1 - Math.pow(1 - p, 3));
        if (p < 1) requestAnimationFrame(step);
      }
      requestAnimationFrame(step);
    }

    var painters = {
      /* genus ladder — vertical bars, sqrt scale */
      genus: function (cv) {
        var data = [
          { l: 'Torus', v: 1 }, { l: 'Klein', v: 3 }, { l: 'N=7', v: 15 },
          { l: 'N=9', v: 28 }, { l: 'N=15', v: 91 }, { l: 'N=30', v: 406 }
        ];
        var hit = [];
        return function (e) {
          var s = setup(cv), c = s.ctx, W = s.W, H = s.H, P = pal();
          var pad = { l: 8, r: 8, b: 26, t: 14 };
          var bw = (W - pad.l - pad.r) / data.length;
          var maxS = Math.sqrt(406);
          hit = [];
          c.clearRect(0, 0, W, H);
          data.forEach(function (d, i) {
            var hFull = (H - pad.t - pad.b) * (Math.sqrt(d.v) / maxS);
            var h = hFull * e;
            var x = pad.l + i * bw + bw * 0.14;
            var y = H - pad.b - h;
            var w = bw * 0.72;
            var g = c.createLinearGradient(0, y, 0, y + h);
            g.addColorStop(0, 'rgba(201,169,106,.85)');
            g.addColorStop(1, 'rgba(201,169,106,.18)');
            c.fillStyle = g;
            c.beginPath();
            c.roundRect ? c.roundRect(x, y, w, Math.max(h, 2), 5) : c.rect(x, y, w, Math.max(h, 2));
            c.fill();
            c.fillStyle = P.txt;
            c.font = '600 12px JetBrains Mono, monospace';
            c.textAlign = 'center';
            if (e > 0.95) c.fillText(String(d.v), x + w / 2, y - 6);
            c.fillStyle = P.mut;
            c.font = '11px Inter, sans-serif';
            c.fillText(d.l, x + w / 2, H - 9);
            hit.push({ x: x, y: y, w: w, h: h, d: d });
          });
          cv._hit = hit;
        };
      },
      /* census donut N=30 */
      census: function (cv) {
        var parts = [
          { l: 'part 276', v: 276, col: '#c9a96a' },
          { l: 'part 84', v: 84, col: '#5b9bd5' },
          { l: 'part 30', v: 30, col: '#a78bfa' },
          { l: 'part 9', v: 9, col: '#5bbf7a' },
          { l: 'part 6', v: 6, col: '#67e8f9' },
          { l: 'part 1', v: 1, col: '#e3c98f' }
        ];
        var total = 406, hit = [];
        return function (e) {
          var s = setup(cv), c = s.ctx, W = s.W, H = s.H;
          var cx = W / 2, cy = H / 2 - 4, R = Math.min(W, H) / 2 - 18;
          c.clearRect(0, 0, W, H);
          var a0 = -Math.PI / 2, hit = [];
          parts.forEach(function (p) {
            var ang = (p.v / total) * Math.PI * 2 * e;
            c.beginPath();
            c.arc(cx, cy, R, a0, a0 + ang);
            c.arc(cx, cy, R * 0.62, a0 + ang, a0, true);
            c.closePath();
            c.fillStyle = p.col;
            c.globalAlpha = 0.88;
            c.fill();
            c.globalAlpha = 1;
            hit.push({ a0: a0, a1: a0 + ang, p: p });
            a0 += ang;
          });
          c.fillStyle = cssVar('--txt', '#e8eef6');
          c.font = '700 22px Playfair Display, serif';
          c.textAlign = 'center'; c.textBaseline = 'middle';
          c.fillText('406', cx, cy - 8);
          c.fillStyle = cssVar('--mut', '#8fa3b8');
          c.font = '10.5px Inter, sans-serif';
          c.fillText('1+6+9+30+84+276', cx, cy + 14);
          cv._hit = hit; cv._cx = cx; cv._cy = cy; cv._R = R;
        };
      },
      /* six stacks — horizontal bars */
      stacks: function (cv) {
        var data = [
          { l: 'Lean 4 · theorems', v: 52, col: '#c9a96a' },
          { l: 'C · checks', v: 38, col: '#5b9bd5' },
          { l: 'Rust · checks', v: 32, col: '#d96a6a' },
          { l: 'Fortran · checks', v: 24, col: '#8fa3cf' },
          { l: 'Julia · checks', v: 14, col: '#a78bfa' },
          { l: 'Python · V1\u2013V9', v: 9, col: '#5bbf7a' }
        ];
        return function (e) {
          var s = setup(cv), c = s.ctx, W = s.W, H = s.H, P = pal();
          c.clearRect(0, 0, W, H);
          var rowH = H / data.length;
          var maxV = 52;
          data.forEach(function (d, i) {
            var y = i * rowH + rowH * 0.22;
            var h = rowH * 0.5;
            var wFull = (W - 130) * (d.v / maxV);
            var w = Math.max(wFull * e, 3);
            c.fillStyle = 'rgba(120,150,200,.10)';
            c.fillRect(112, y, W - 122, h);
            var g = c.createLinearGradient(112, 0, 112 + w, 0);
            g.addColorStop(0, d.col);
            g.addColorStop(1, d.col + '');
            c.globalAlpha = 0.85;
            c.fillStyle = d.col;
            c.beginPath();
            c.roundRect ? c.roundRect(112, y, w, h, 4) : c.rect(112, y, w, h);
            c.fill();
            c.globalAlpha = 1;
            c.fillStyle = P.mut;
            c.font = '11px Inter, sans-serif';
            c.textAlign = 'right'; c.textBaseline = 'middle';
            c.fillText(d.l, 106, y + h / 2);
            c.fillStyle = P.txt;
            c.font = '600 12px JetBrains Mono, monospace';
            c.textAlign = 'left';
            var lx = Math.min(112 + w + 8, W - 30);
            c.fillText(String(d.v), lx, y + h / 2);
          });
        };
      },
      /* precision ladder — horizontal log10 depth */
      precision: function (cv) {
        var data = [
          { l: 'Julia threshold (strictest)', v: -30, col: '#a78bfa' },
          { l: 'Working protocol (dps=35)', v: -36, col: '#5b9bd5' },
          { l: 'Deep record (dps=70)', v: -71, col: '#c9a96a' }
        ];
        return function (e) {
          var s = setup(cv), c = s.ctx, W = s.W, H = s.H, P = pal();
          c.clearRect(0, 0, W, H);
          var rowH = H / data.length;
          var min = -74, max = -26;
          var x = function (v) { return 30 + (W - 60) * (v - max) / (min - max); };
          /* axis */
          c.strokeStyle = P.line; c.lineWidth = 1;
          c.beginPath(); c.moveTo(x(max), 8); c.lineTo(x(max), H - 6); c.stroke();
          [30, 40, 50, 60, 70].forEach(function (t) {
            c.fillStyle = P.dim;
            c.font = '10px JetBrains Mono, monospace';
            c.textAlign = 'center';
            c.fillText('1e-' + t, x(-t), H - 0 + 12 > H ? H - 2 : H - 2);
            c.globalAlpha = .4;
            c.beginPath(); c.moveTo(x(-t), 8); c.lineTo(x(-t), H - 8); c.stroke();
            c.globalAlpha = 1;
          });
          data.forEach(function (d, i) {
            var y = i * rowH + rowH * 0.3;
            var h = rowH * 0.4;
            var w = Math.max((x(d.v) - x(max)) * e, 3);
            c.globalAlpha = 0.9;
            c.fillStyle = d.col;
            c.beginPath();
            c.roundRect ? c.roundRect(x(max), y, w, h, 4) : c.rect(x(max), y, w, h);
            c.fill();
            c.globalAlpha = 1;
            c.fillStyle = P.mut;
            c.font = '11px Inter, sans-serif';
            c.textAlign = 'left'; c.textBaseline = 'middle';
            c.fillText(d.l, x(max) + 4, y - 8);
            c.fillStyle = P.txt;
            c.font = '600 11.5px JetBrains Mono, monospace';
            c.fillText('10^(' + d.v + ')', x(d.v) + 8, y + h / 2);
          });
        };
      },
      /* termination times (certificate E cross-checks) */
      flow: function (cv) {
        var data = [
          { l: 'case 1', v: 48 }, { l: 'case 2', v: 212 },
          { l: 'case 3', v: 432 }, { l: 'case 4', v: 114 }
        ];
        return function (e) {
          var s = setup(cv), c = s.ctx, W = s.W, H = s.H, P = pal();
          var pad = { l: 8, r: 8, b: 26, t: 14 };
          var bw = (W - pad.l - pad.r) / data.length;
          var maxV = 432;
          c.clearRect(0, 0, W, H);
          data.forEach(function (d, i) {
            var hFull = (H - pad.t - pad.b) * (d.v / maxV);
            var h = hFull * e;
            var x = pad.l + i * bw + bw * 0.14;
            var y = H - pad.b - h;
            var w = bw * 0.72;
            c.fillStyle = 'rgba(103,232,249,.5)';
            c.beginPath();
            c.roundRect ? c.roundRect(x, y, w, Math.max(h, 2), 5) : c.rect(x, y, w, Math.max(h, 2));
            c.fill();
            c.fillStyle = P.txt;
            c.font = '600 12px JetBrains Mono, monospace';
            c.textAlign = 'center';
            if (e > 0.95) c.fillText('t*=' + d.v, x + w / 2, y - 6);
            c.fillStyle = P.mut;
            c.font = '11px Inter, sans-serif';
            c.fillText(d.l, x + w / 2, H - 9);
          });
        };
      }
    };

    document.querySelectorAll('#dash canvas[data-chart]').forEach(function (cv) {
      var name = cv.getAttribute('data-chart');
      var fn = painters[name];
      if (!fn) return;
      var paint = fn(cv);
      var io = new IntersectionObserver(function (en) {
        if (!en[0].isIntersecting) return;
        io.disconnect();
        animIn(cv, paint);
      }, { threshold: 0.35 });
      io.observe(cv);
      var rT;
      addEventListener('resize', function () {
        clearTimeout(rT);
        rT = setTimeout(function () { paint(1); }, 180);
      });
      cv.addEventListener('mousemove', function (ev) {
        var r = cv.getBoundingClientRect();
        var mx = ev.clientX - r.left, my = ev.clientY - r.top;
        var text = null;
        if (name === 'genus' && cv._hit) {
          cv._hit.forEach(function (b) {
            if (mx >= b.x && mx <= b.x + b.w && my >= b.y - 14 && my <= b.y + b.h)
              text = '<b>' + b.d.l + '</b> · genus ' + b.d.v;
          });
        } else if (name === 'census' && cv._hit) {
          var ang = Math.atan2(my - cv._cy, mx - cv._cx);
          while (ang < -Math.PI / 2) ang += Math.PI * 2;
          cv._hit.forEach(function (seg) {
            if (ang >= seg.a0 && ang <= seg.a1) {
              var pct = Math.round(seg.p.v / 406 * 1000) / 10;
              text = '<b>' + seg.p.l + '</b> · ' + pct + '% of 406';
            }
          });
        } else if (name === 'flow') {
          var bw2 = (r.width - 16) / 4;
          var i = Math.floor((mx - 8) / bw2);
          if (i >= 0 && i < 4) text = '<b>' + data4[i].l + '</b> · t* = ' + data4[i].v + ' steps';
        }
        if (text) { tip.innerHTML = text; tip.style.opacity = 1;
          tip.style.left = Math.min(mx + 14, r.width - 160) + 'px';
          tip.style.top = (my - 34) + 'px';
        } else tip.style.opacity = 0;
      });
      cv.addEventListener('mouseleave', function () { tip.style.opacity = 0; });
    });
    var data4 = [{ l: 'case 1', v: 48 }, { l: 'case 2', v: 212 }, { l: 'case 3', v: 432 }, { l: 'case 4', v: 114 }];
  })();

  /* ── 10. Timeline progress line ───────────────────── */
  (function timeline() {
    var tl = document.querySelector('.tl');
    if (!tl) return;
    var prog = tl.querySelector('.tl-progress');
    var items = document.querySelectorAll('.tl-item');
    if (prog) {
      (function upd() {
        var r = tl.getBoundingClientRect();
        var seen = Math.min(Math.max(scrollY + innerHeight * 0.75 - r.top - scrollY, 0), 0); /* noop keeper */
        var local = Math.min(Math.max((innerHeight * 0.8 - r.top), 0), r.height);
        prog.style.height = local + 'px';
        requestAnimationFrame(upd);
      })();
    }
    var io = new IntersectionObserver(function (en) {
      en.forEach(function (e) { if (e.isIntersecting) e.target.classList.add('in'); });
    }, { threshold: 0.25 });
    items.forEach(function (i) { io.observe(i); });
  })();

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

  /* ── 12. Service worker (https only) ──────────────── */
  (function sw() {
    if (!('serviceWorker' in navigator)) return;
    if (location.protocol !== 'https:') return;
    if (/localhost|127\.0\.0\.1/.test(location.hostname)) return;
    addEventListener('load', function () {
      navigator.serviceWorker.register('sw.js').catch(function () {});
    });
  })();

})();
