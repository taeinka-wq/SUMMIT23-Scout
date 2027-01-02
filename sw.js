/* SUMMIT 23 — 앱 설치용 서비스 워커.
   화면(HTML)은 항상 인터넷에서 새로 받아 오고, 인터넷이 안 될 때만 마지막으로 본 화면을 보여 줍니다.
   선수·계약 같은 데이터 요청(다른 주소)은 건드리지 않고 저장하지도 않습니다. */
const CACHE = 'summit23-shell-v2';
self.addEventListener('install', e => { self.skipWaiting(); });
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;            // Supabase, Google 등은 그대로 통과
  if (req.mode === 'navigate') {                               // 화면: 네트워크 우선
    e.respondWith(fetch(req, { cache: 'no-store' }).then(res => { if (res && res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put('./', copy)); } return res; })
      .catch(() => caches.match('./').then(r => r || new Response('<meta charset="utf-8"><body style="font-family:sans-serif;padding:40px;text-align:center"><h2>SUMMIT 23</h2><p>인터넷에 연결되어 있지 않습니다.<br>연결한 뒤 다시 열어 주세요.</p></body>', { headers: { 'Content-Type': 'text/html; charset=utf-8' } }))));
    return;
  }
  if (/\.(png|jpg|jpeg|svg|webp|webmanifest)$/i.test(url.pathname)) {   // 로고·아이콘: 저장해 두고 뒤에서 갱신
    e.respondWith(caches.open(CACHE).then(c => c.match(req).then(hit => { const net = fetch(req).then(res => { if (res && res.ok) c.put(req, res.clone()); return res; }).catch(() => hit); return hit || net; })));
  }
});
