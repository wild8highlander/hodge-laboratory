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


})();

  /* chained part loader: async=false guarantees execution order */
  (function () {
    var s = document.createElement('script');
    s.src = 'assets/js/site2.p3.js';
    s.async = false;
    document.head.appendChild(s);
  })();
