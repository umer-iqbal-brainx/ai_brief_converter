self.addEventListener('install', (event) => {
  console.log('Service Worker installed');
});

self.addEventListener('activate', (event) => {
  console.log('Service Worker activated');
});

self.addEventListener('fetch', (event) => {
  // You can add caching logic here later
  // For now, it just fetches requests normally
  event.respondWith(fetch(event.request));
});
