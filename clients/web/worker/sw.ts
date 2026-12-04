/// <reference lib="webworker" />
declare const self: ServiceWorkerGlobalScope;
export {};

const CACHE = 'rohy-shell-v2';
self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      const response = await fetch('/');
      if (!response.ok) throw new Error('Offline shell unavailable.');
      const html = await response.clone().text();
      await cache.put('/', response);
      const assets = [...html.matchAll(/(?:src|href)="([^"]+)"/g)]
        .map((match) => match[1])
        .filter((path) => path.startsWith('/_next/static/'));
      await cache.addAll([
        ...new Set([...assets, '/fonts/Nunito-Variable.ttf', '/fonts/Oswald-Variable.ttf']),
      ]);
      await self.skipWaiting();
    })(),
  );
});
self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const key of await caches.keys()) {
        if (key.startsWith('rohy-shell-') && key !== CACHE) await caches.delete(key);
      }
      await self.clients.claim();
    })(),
  );
});
self.addEventListener('fetch', (event) => {
  const url = new URL(event.request.url);
  if (
    url.origin !== self.location.origin ||
    event.request.method !== 'GET' ||
    url.pathname.startsWith('/api/')
  )
    return;
  if (event.request.mode === 'navigate') {
    event.respondWith(
      fetch(event.request)
        .then(async (response) => {
          if (response.ok) (await caches.open(CACHE)).put('/', response.clone());
          return response;
        })
        .catch(async () => (await caches.match('/')) || Response.error()),
    );
    return;
  }
  if (!url.pathname.startsWith('/_next/static/') && !url.pathname.startsWith('/fonts/')) return;
  event.respondWith(
    caches.match(event.request).then(
      (cached) =>
        cached ||
        fetch(event.request).then(async (response) => {
          if (response.ok) (await caches.open(CACHE)).put(event.request, response.clone());
          return response;
        }),
    ),
  );
});
