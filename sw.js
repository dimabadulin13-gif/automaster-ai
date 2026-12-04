// CarHelper 11.1.1 — offline shell. Existing catalog caches and localStorage are not touched.
const CACHE='automaster-v1113';
const ASSETS=['./index.html','./manifest.webmanifest','./icon-180.png','./icon-192.png','./icon-512.png','./brand-mark.png'];
self.addEventListener('install',e=>e.waitUntil((async()=>{const c=await caches.open(CACHE);try{const requests=ASSETS.map(a=>new Request(new URL(a,self.registration.scope),{cache:'reload'}));await c.addAll(requests);await self.skipWaiting()}catch(err){await caches.delete(CACHE);throw err}})()));
self.addEventListener('activate',e=>e.waitUntil((async()=>{const keys=await caches.keys();await Promise.all(keys.filter(k=>/^automaster-v[\d.]+$/.test(k)&&k!==CACHE).map(k=>caches.delete(k)));await self.clients.claim()})()));
self.addEventListener('fetch',e=>{const r=e.request,u=new URL(r.url),scope=new URL(self.registration.scope);if(r.method!=='GET'||u.origin!==self.location.origin||!u.pathname.startsWith(scope.pathname))return;
 const index=new URL('./index.html',scope).href;
 if(r.mode==='navigate'&&(u.pathname===scope.pathname||u.pathname===new URL(index).pathname)){
  // Normal opens use the atomically installed shell immediately. Explicit refresh bypasses it.
  e.respondWith((async()=>{const c=await caches.open(CACHE);const saved=await c.match(index);if(saved&&!u.searchParams.has('v')&&!u.searchParams.has('refresh'))return saved;
   try{const response=await fetch(r,{cache:'no-store'});if(response.ok&&response.headers.get('content-type')?.includes('text/html'))return response;return saved||response}catch{return saved||new Response('Нет сети. Открой CarHelper после подключения.',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}})}
  })());return;
 }
 if(!ASSETS.some(x=>u.href===new URL(x,scope).href))return;
 e.respondWith((async()=>{const c=await caches.open(CACHE);return (await c.match(r))||fetch(r)})());
});
