# NeonPlay — Como instalar e usar (Painel + Indoor)

Agora são **dois apps separados**:

| App | Arquivo | Pra que serve |
|---|---|---|
| **Painel** | `neonplay-painel.html` | Editar a tela (camadas, modelos, Supabase) |
| **Indoor (TV)** | `neonplay-indoor.html` | Só exibir, em tela cheia, sem botões de edição |

## 1. Por que um servidor?

Para **instalar como aplicativo** (ícone na área de trabalho / tela inicial), o
navegador exige que os arquivos sejam abertos por um endereço `http://…` —
não por `file://`. O kit inclui um servidor minúsculo que resolve isso:

- **Windows**: dê dois cliques em `iniciar-neonplay.bat`
  (precisa ter o [Node.js](https://nodejs.org) instalado; se não tiver, ele explica na tela)
- **Mac/Linux**: rode `./iniciar-neonplay.sh` (ou `python3 -m http.server 8080` dentro da pasta)

O painel abre em `http://localhost:8080/neonplay-painel.html`.

## 2. Instalar como aplicativo

Com os arquivos servidos pelo servidor acima:

- **Chrome / Edge no computador**: com o painel aberto, procure o ícone de
  instalação na barra de endereço (um monitorzinho com seta / “Instalar”) e confirme.
  Também funciona em ⋮ → *Salvar e compartilhar → Instalar página como app*.
- **Android**: no Chrome, ⋮ → *Adicionar à tela inicial* → **Instalar**.
  Faça isso para o Painel e depois para o Indoor (`/neonplay-indoor.html`).
- **TV**: use o navegador da TV (ou um navegador como o TV Bro), abra o link
  da TV e depois “Adicionar à tela inicial”. Ative a **tela cheia** no botão ⛶.

Enquanto o servidor estiver rodando, os apps instalados funcionam — inclusive
com a tela em cache se a internet cair.

## 3. Conectar ao Supabase (sincronizar com as TVs)

1. No Supabase → **SQL Editor** → cole o conteúdo de `supabase-neonplay.sql` → **Run** (uma vez só).
2. Em **Settings → API keys** copie a **URL do projeto** e a chave **`sb_publishable_…`**.
3. No Painel, clique em **☁️ Conectar**, cole os dois campos → **Testar e conectar**.
4. Ainda no mesmo modal, clique em **🖥 Abrir Indoor** (prévia) ou
   **🔗 Copiar link da TV (Indoor)** e abra o link no navegador da TV —
   ele conecta sozinho, sem digitar chave, e atualiza a cada 6 segundos.

A partir daí: mudou no painel → a TV muda sozinha.

## 4. O que há de novo na edição

- **Palco fixo ao rolar (celular/tablet)**: quando você desce a página para
  editar, a visualização fica grudada no topo da tela, sempre visível.
- **Mais cores e fontes**: cada campo de cor tem uma paleta de 14 cores de
  um toque, e são **13 fontes** (Montserrat, Oswald, Archivo Black, Roboto
  Condensed, Merriweather, Dancing Script, Pacifico, Lobster…).
- **Mais pontos de encaixe**: as guias vermelhas agora pegam bordas, **terços,
  oitavos e meio** do palco, além das bordas e centros das outras camadas.
- **Letreiro**: animações nas letras (**neon, piscar, brilho deslizante, cores
  dançando**) e **8 modelos prontos** (botão “🎨 Modelos de letreiro”).
- **Letreiro com faixa transparente**: marque “Faixa transparente” para o texto
  rolar por cima de fotos/vídeos, sem faixa colorida atrás.
- **Sem menu “copiar imagem”**: segurar o dedo numa imagem do palco durante a
  edição não abre mais o menu do Android.
- **8 alças de redimensionamento** na camada selecionada (bordas e cantos).
- **Alinhamento rápido**: esquerda/centro/direita, topo/meio/baixo e “ocupar a tela toda” — num clique.
- **Ordem por passos**: ⬆ Subir / ⬇ Descer / ⏫ Frente máx / ⏬ Fundo máx, e atalhos **Ctrl + [ ]**.
- **Vídeo sempre uniforme**: campo **Enquadramento** — “Cobrir tela” (padrão),
  “Vídeo inteiro” (com barras) e “Esticar”. MP4 e YouTube.

## 5. Como atualizar o app no celular / TV (importante!)

Os apps agora usam uma estratégia **rede primeiro**: ao abrir, buscam a versão
nova no servidor e só usam o cache se a internet cair. Mesmo assim, se algum
aparelho ainda estiver numa versão velha do cache:

1. Copie os arquivos novos para a pasta do servidor (substituindo os antigos).
2. No aparelho, **feche e abra o app** (ou puxe para atualizar a página no
   Chrome). Ele sozinho troca o service worker antigo pelo novo.
3. Se ainda aparecer velho: ⋮ → *Configurações* → *Histórico* → *Limpar dados*
   (ou desinstale e instale de novo) — isso zera o cache antigo de vez.

## 6. Arquivos do kit

```
neonplay-painel.html      → app do painel (editor)
neonplay-indoor.html      → app da TV (exibição)
supabase-neonplay.sql     → comando do Supabase (SQL Editor → Run)
neonplay-painel.manifest  → instalação do painel (PWA)
neonplay-indoor.manifest  → instalação do indoor (PWA)
neonplay-sw.js            → cache offline dos apps
icone-neonplay-192.png / 512.png → ícones do app
servidor-neonplay.js      → servidor local (node)
iniciar-neonplay.bat      → inicia tudo no Windows
iniciar-neonplay.sh       → inicia tudo no Mac/Linux
```

**Importante**: mantenha todos os arquivos juntos na mesma pasta — os apps
procuram os vizinhos (ícones, manifest, service worker, o Indoor).
