const CACHE_VERSION = 'mkt-pwa-v1.4.4+15-r4';

// Critical shell, SQLite WASM worker, bundled assets, and core fonts required
// for offline boot (must all fetch cleanly or install fails without wiping
// the previous working cache).
const CORE_PRECACHE_URLS = [
  './',
  './index.html',
  './manifest.json',
  './flutter_bootstrap.js',
  './flutter.js',
  './main.dart.js',
  './version.json',
  './sqlite3.wasm',
  './sqflite_sw.js',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './icons/Icon-maskable-192.png',
  './icons/Icon-maskable-512.png',
  './canvaskit/canvaskit.js',
  './canvaskit/canvaskit.wasm',
  './assets/AssetManifest.bin',
  './assets/AssetManifest.bin.json',
  './assets/FontManifest.json',
  './assets/fonts/MaterialIcons-Regular.otf',
  './assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
  './assets/packages/material_ui/shaders/ink_sparkle.frag',
  './assets/shaders/ink_sparkle.frag',
  './assets/shaders/stretch_effect.frag',
  './assets/assets/data/cities.json',
  './assets/assets/data/wisdom_quotes.json',
  './assets/assets/fonts/Poppins-Bold.ttf',
  './assets/assets/fonts/Poppins-Light.ttf',
  './assets/assets/fonts/Poppins-Medium.ttf',
  './assets/assets/fonts/Poppins-Regular.ttf',
  './assets/assets/fonts/Poppins-SemiBold.ttf',
  './assets/assets/images/gulajavas-scaled.png',
  './assets/assets/images/mktv_icon_large_transparent.png',
  './assets/assets/images/mktv_icon_large.png',
  './assets/assets/images/mosque_silhouette.png',
  './assets/assets/images/saweria_gulajava.png',
  './assets/assets/images/saweria_png_yellow.png',
  './assets/assets/sound/alarm_before_adhan_and_iqamah.mp3',
];

// Browser-specific CanvasKit chunks cached best-effort alongside core assets.
const OPTIONAL_PRECACHE_URLS = [
  './canvaskit/chromium/canvaskit.js',
  './canvaskit/chromium/canvaskit.wasm',
];

self.addEventListener('install', (event) => {
  // Silent background update (D-005 / G1): never invoke self.skipWaiting() so
  // live mosque displays are never hijacked mid-countdown.
  event.waitUntil(
    caches.open(CACHE_VERSION).then(async (cache) => {
      for (const relativeUrl of CORE_PRECACHE_URLS) {
        const resolvedUrl = new URL(relativeUrl, self.registration.scope);
        const response = await fetch(resolvedUrl, { cache: 'reload' });
        if (!response.ok) {
          throw new Error(`Precache failed (${response.status}): ${relativeUrl}`);
        }
        await cache.put(resolvedUrl, response);
      }

      for (const relativeUrl of OPTIONAL_PRECACHE_URLS) {
        const resolvedUrl = new URL(relativeUrl, self.registration.scope);
        try {
          const response = await fetch(resolvedUrl, { cache: 'reload' });
          if (response.ok) {
            await cache.put(resolvedUrl, response);
          }
        } catch (_) {
          // Optional browser-variant chunk failure must not block offline install.
        }
      }
    }),
  );
});

self.addEventListener('activate', (event) => {
  // Activate on next natural navigation/restart (zero self.clients.claim()).
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((key) => key !== CACHE_VERSION)
          .map((obsoleteKey) => caches.delete(obsoleteKey)),
      ),
    ),
  );
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') {
    return;
  }

  const requestUrl = new URL(event.request.url);
  if (requestUrl.origin !== self.location.origin) {
    return;
  }

  const scopeUrl = new URL(self.registration.scope);
  if (!requestUrl.pathname.startsWith(scopeUrl.pathname)) {
    return;
  }

  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE_VERSION);
      const cached =
        (await cache.match(event.request)) ||
        (await cache.match(event.request, { ignoreSearch: true }));
      if (cached) {
        return cached;
      }

      try {
        const networkResponse = await fetch(event.request);
        if (
          networkResponse &&
          networkResponse.status === 200 &&
          networkResponse.type === 'basic'
        ) {
          event.waitUntil(
            cache.put(event.request, networkResponse.clone()).catch(() => {}),
          );
        }
        return networkResponse;
      } catch (err) {
        if (event.request.mode === 'navigate') {
          const indexUrl = new URL('./index.html', self.registration.scope);
          const fallback = await cache.match(indexUrl);
          if (fallback) {
            return fallback;
          }
        }
        throw err;
      }
    })(),
  );
});
