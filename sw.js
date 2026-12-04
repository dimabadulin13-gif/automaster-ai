const CACHE='automaster-v1000';
const ASSETS=['./index.html','./manifest.webmanifest','./icon-180.png','./icon-192.png','./icon-512.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(async c=>{await c.add(new Request('./index.html',{cache:'reload'}));await Promise.allSettled(ASSETS.slice(1).map(a=>c.add(new Request(a,{cache:'reload'}))));await self.skipWaiting()})));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>/^automaster-v[\d.]+$/.test(k)&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
 const r=e.request,u=new URL(r.url),scope=new URL(self.registration.scope);
 if(r.method!=='GET'||u.origin!==self.location.origin||!u.pathname.startsWith(scope.pathname))return;
 if(r.mode==='navigate'&&(u.pathname===scope.pathname||u.pathname===new URL('./index.html',scope).pathname)){
  const cachePromise=caches.open(CACHE),saved=cachePromise.then(c=>c.match('./index.html')).catch(()=>undefined);
  const fresh=fetch(r,{cache:'no-store'});
  e.waitUntil(fresh.then(async res=>{if(res.ok&&res.headers.get('content-type')?.includes('text/html')){const copy=res.clone();const c=await cachePromise;await c.put('./index.html',copy)}}).catch(()=>{}));
  const guarded=fresh.then(async x=>x.ok?x:(await saved)||x).catch(async()=>await saved||new Response('Нет сети. Открой AutoMaster после подключения.',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}}));
  e.respondWith((async()=>{const hit=await saved;if(!hit)return guarded;let timer;try{return await Promise.race([guarded,new Promise(resolve=>{timer=setTimeout(()=>resolve(hit),u.searchParams.has('v')?3500:650)})])}finally{clearTimeout(timer)}})());return;
 }
 if(!ASSETS.some(x=>u.href===new URL(x,scope).href))return;
 e.respondWith(caches.open(CACHE).then(async c=>(await c.match(r))||fetch(r).then(async x=>{if(x.ok)await c.put(r,x.clone()).catch(()=>{});return x})));
});
