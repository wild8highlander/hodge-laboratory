/* HODGE LABORATORY — service worker (v2)
   Strategy: HTML → network-first (fresh content), static assets →
   cache-first with versioned cache. Offline fallback → 404.html. */
const CACHE = 'hl-v2';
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
  'manifest.webmanifest'
];

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE).then((c) => c.addAll(PRECACHE)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (url.origin !== location.origin) return;           // let CDN/FontRequests pass through
  if (e.request.method !== 'GET') return;

  const isHTML = e.request.headers.get('accept')?.includes('text/html');

  if (isHTML) {
    // network-first for pages
    e.respondWith(
      fetch(e.request)
        .then((res) => {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(e.request, copy));
          return res;
        })
        .catch(() =>
          caches.match(e.request).then((hit) => hit || caches.match('404.html'))
        )
    );
    return;
  }

  // cache-first for static assets
  e.respondWith(
    caches.match(e.request).then(
      (hit) =>
        hit ||
        fetch(e.request).then((res) => {
          const copy = res.clone();
          caches.open(CACHE).then((c) => c.put(e.request, copy));
          return res;
        })
    )
  );
});
