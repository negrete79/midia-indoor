/* Service Worker do NeonPlay — deixa o painel e o indoor instaláveis
   e funcionando offline (a tela fica em cache; os dados vêm do
   Supabase/localStorage por cima).

   ESTRATÉGIA NETWORK-FIRST: a rede manda. Se o arquivo mudou no
   servidor, o usuário recebe a versão nova imediatamente; o cache é
   só fallback para quando a internet cair. Assim atualizações nunca
   ficam presas numa versão velha. */
const CACHE='neonplay-v3';
const ARQUIVOS=[
  './neonplay-painel.html',
  './neonplay-indoor.html',
  './icone-neonplay-192.png',
  './icone-neonplay-512.png'
];

self.addEventListener('install',ev=>{
  ev.waitUntil(caches.open(CACHE).then(c=>c.addAll(ARQUIVOS)).then(()=>self.skipWaiting()));
});

self.addEventListener('activate',ev=>{
  ev.waitUntil(
    caches.keys().then(chaves=>Promise.all(chaves.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())
  );
});

self.addEventListener('fetch',ev=>{
  const req=ev.request;
  if(req.method!=='GET') return;
  const url=new URL(req.url);
  if(url.origin!==location.origin) return;   /* Supabase, fontes, clima etc: rede direto */
  ev.respondWith(
    fetch(req).then(resp=>{
      /* resposta boa da rede: guarda no cache e devolve */
      if(resp.ok && (url.pathname.endsWith('.html')||url.pathname.endsWith('.png')||url.pathname.endsWith('.manifest')||url.pathname.endsWith('.js'))){
        const copia=resp.clone();
        caches.open(CACHE).then(c=>c.put(req,copia));
      }
      return resp;
    }).catch(()=>{
      /* sem rede: tenta o cache */
      return caches.match(req,{ignoreSearch:false}).then(achou=>{
        if(achou) return achou;
        if(req.mode==='navigate') return caches.match(url.pathname.endsWith('neonplay-indoor.html')?'./neonplay-indoor.html':'./neonplay-painel.html');
        return Response.error();
      });
    })
  );
});
