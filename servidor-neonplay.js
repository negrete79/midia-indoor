/* Servidor local simples para o NeonPlay (sem dependências).
   Uso: node servidor-neonplay.js  (porta padrão 8080, ou PORT=xxxx)
   Serve esta pasta em http://localhost:8080 — necessário para
   instalar o app (PWA) no navegador. */
'use strict';
const http=require('http');
const fs=require('fs');
const path=require('path');

const PORT=parseInt(process.env.PORT||'8080',10);
const RAIZ=__dirname;
const MIME={'.html':'text/html; charset=utf-8','.js':'text/javascript','.css':'text/css',
  '.json':'application/json','.png':'image/png','.jpg':'image/jpeg','.svg':'image/svg+xml',
  '.webmanifest':'application/manifest+json','.manifest':'application/manifest+json','.ico':'image/x-icon'};

http.createServer((req,res)=>{
  let caminho=decodeURIComponent((req.url||'/').split('?')[0]);
  if(caminho.endsWith('/')) caminho+='neonplay-painel.html';
  const arquivo=path.join(RAIZ,caminho);
  if(!arquivo.startsWith(RAIZ)){ res.writeHead(403); res.end(); return; }
  fs.readFile(arquivo,(erro,dados)=>{
    if(erro){ res.writeHead(404,{'Content-Type':'text/plain'}); res.end('não encontrado: '+caminho); return; }
    res.writeHead(200,{'Content-Type':MIME[path.extname(arquivo).toLowerCase()]||'application/octet-stream',
      'Cache-Control':'no-cache'});
    res.end(dados);
  });
}).listen(PORT,'0.0.0.0',()=>{
  console.log('');
  console.log('  NeonPlay no ar em http://localhost:'+PORT);
  console.log('  Painel : http://localhost:'+PORT+'/neonplay-painel.html');
  console.log('  Indoor : http://localhost:'+PORT+'/neonplay-indoor.html');
  console.log('  (deixe esta janela aberta; Ctrl+C para parar)');
  console.log('');
});
