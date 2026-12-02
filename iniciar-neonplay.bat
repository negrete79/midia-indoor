@echo off
chcp 65001 >nul
title NeonPlay
cd /d "%~dp0"
echo Abrindo o NeonPlay...
start "" http://localhost:8080/neonplay-painel.html
where node >nul 2>nul
if %errorlevel%==0 (
  node servidor-neonplay.js
) else (
  where python >nul 2>nul
  if %errorlevel%==0 (
    python -m http.server 8080
  ) else (
    echo.
    echo Nao achei Node.js nem Python para servir os arquivos.
    echo Instale o Node.js em https://nodejs.org e rode este arquivo de novo.
    echo.
    pause
  )
)
