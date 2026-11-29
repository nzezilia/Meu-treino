// Network-first: updates arrive when online; the cache serves the app offline.
const C='mt-v1',SHELL=['./','./index.html','./manifest.json','./icon-192.png','./icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(SHELL)));self.skipWaiting()});
// 'fotos' holds the progress photos: never delete it on update.
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(n=>n!=C&&n!='fotos').map(n=>caches.delete(n)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const r=e.request,u=new URL(r.url);
 if(r.method!='GET'||(u.origin!=location.origin&&u.host!='cdn.jsdelivr.net'))return; // Supabase API calls go straight to the network
 e.respondWith(fetch(r).then(res=>{if(res.ok){const cl=res.clone();caches.open(C).then(c=>c.put(r,cl))}return res})
  .catch(()=>caches.match(r,{cacheName:C,ignoreSearch:true}).then(m=>m||(r.mode=='navigate'?caches.match('./index.html',{cacheName:C}):Response.error()))))});
// toque na notificação: volta para o app aberto ou abre um novo
self.addEventListener('notificationclick',e=>{e.notification.close();e.waitUntil(self.clients.matchAll({type:'window'}).then(l=>l.length?l[0].focus():self.clients.openWindow('./')))});
