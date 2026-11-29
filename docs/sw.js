/* HODGE LABORATORY — service worker (v3)
   Strategies:
     • HTML pages   → network-first with 4 s timeout → cache → styled 404.html fallback
     • static files → stale-while-revalidate (instant from cache, refreshed in background)
   Self-healing:
     • install tolerates individual precache failures (one bad entry no longer bricks the SW)
     • only successful (ok) responses are cached — 404/5xx pages are never persisted
     • message CLEAR_CACHES wipes every cache (footer "Reset site cache" control)
     • requests carrying ?hl-nosw bypass the SW entirely (offline connectivity probe) */
const CACHE = 'hl-v3';
const FALLBACK = '404.html';
const NET_TIMEOUT = 4000;

const PRECACHE = [
  './',
  'index.html',
  'theorems.html',
  'verification.html',
  'lab.html',
  'blueprint.html',
  'gallery.html',
  'chess.html',
  'timeline.html',
  'data.html',
  'about.html',
  '404.html',
  'assets/css/site.css',
  'assets/css/site2.css',
  'assets/js/data.js',
  'assets/js/site.js',
  'assets/js/site2.js',
  'assets/js/site2.p2.js',
  'assets/js/site2.p3.js',
  'assets/js/site2.p4.js',
  'manifest.webmanifest'
];

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE)
      .then((c) => Promise.allSettled(
        PRECACHE.map((u) => c.add(new Request(u, { cache: 'reload' })))
      ))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('message', (e) => {
  if (!e.data) return;
  if (e.data.type === 'SKIP_WAITING') self.skipWaiting();
  if (e.data.type === 'CLEAR_CACHES') {
    e.waitUntil(
      caches.keys().then((keys) => Promise.all(keys.map((k) => caches.delete(k))))
    );
  }
});

function fetchWithTimeout(req, ms) {
  return new Promise((resolve, reject) => {
    const ctrl = new AbortController();
    const timer = setTimeout(() => { ctrl.abort(); reject(new Error('sw-timeout')); }, ms);
    fetch(req, { signal: ctrl.signal }).then(
      (res) => { clearTimeout(timer); resolve(res); },
      (err) => { clearTimeout(timer); reject(err); }
    );
  });
}

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (url.origin !== location.origin) return;            // third-party (fonts, CDNs) passes through
  if (e.request.method !== 'GET') return;
  if (url.search.indexOf('hl-nosw') !== -1) return;      // connectivity probe bypass

  const isHTML = e.request.headers.get('accept')?.includes('text/html');

  if (isHTML) {
    /* network-first: fresh page if possible, cache on failure, styled fallback last */
    e.respondWith((async () => {
      try {
        const res = await fetchWithTimeout(e.request, NET_TIMEOUT);
        if (res && res.ok) {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(e.request, copy));
        }
        return res;
      } catch (err) {
        const hit = await caches.match(e.request).then((h) => h || caches.match(e.request, { ignoreSearch: true }));
        if (hit) return hit;
        const fb = await caches.match(FALLBACK);
        if (fb) return fb;
        return new Response(
          '<meta charset="utf-8"><title>Hodge Laboratory — offline</title>' +
          '<p style="font-family:sans-serif;padding:2rem">No connection. Reconnect and reload.</p>',
          { headers: { 'Content-Type': 'text/html; charset=utf-8' }, status: 503 }
        );
      }
    })());
    return;
  }

  /* stale-while-revalidate: answer from cache instantly, refresh silently */
  e.respondWith((async () => {
    const hit = await caches.match(e.request);
    const refresh = fetch(e.request).then((res) => {
      if (res && res.ok) {
        const copy = res.clone();
        caches.open(CACHE).then((c) => c.put(e.request, copy));
      }
      return res;
    }).catch(() => null);
    if (hit) {
      e.waitUntil(refresh);
      return hit;
    }
    const res = await refresh;
    if (res) return res;
    return new Response('', { status: 504, statusText: 'offline (HL cache)' });
  })());
});
