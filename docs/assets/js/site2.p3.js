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


})();

  /* chained part loader: async=false guarantees execution order */
  (function () {
    var s = document.createElement('script');
    s.src = 'assets/js/site2.p4.js';
    s.async = false;
    document.head.appendChild(s);
  })();
