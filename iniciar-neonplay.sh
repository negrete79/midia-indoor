#!/bin/bash
# Inicia o servidor local do NeonPlay e abre o painel no navegador.
cd "$(dirname "$0")"
( sleep 1; xdg-open "http://localhost:8080/neonplay-painel.html" 2>/dev/null || open "http://localhost:8080/neonplay-painel.html" 2>/dev/null ) &
if command -v node >/dev/null 2>&1; then
  node servidor-neonplay.js
else
  python3 -m http.server 8080
fi
