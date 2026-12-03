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

- **TV sempre na horizontal**: no celular em pé, o conteúdo da TV gira 90° para
  ocupar a tela toda e aparece o aviso “🔄 Vire o celular”. O botão ⛶ Tela cheia
  tenta travar a rotação em paisagem quando o aparelho permite.
- **Mini-prévia (picture-in-picture)**: ao rolar para baixo para editar, o palco
  vira uma **mini-TV fixa no topo direito**, com botões **⛶ expandir** e **✕ fechar**.
  A lista de camadas e as propriedades rolam livres — em telas a partir de 7 polegadas
  a rolagem reserva a faixa da mini-prévia, nada passa por baixo dela.
- **Vários vídeos na mesma camada**: adicione quantos vídeos quiser (link MP4 ou
  YouTube, ou envie arquivo com o Supabase conectado). Ordene arrastando pelo ⠿ ou
  com ⬆⬇, apague com 🗑. Na TV eles tocam **em sequência, em loop, sem tela preta**
  entre um e outro (o próximo já carrega em segundo plano).
- **⭐ Favoritas**: salve qualquer camada como favorita (botão ⭐ na lista ou
  “Salvar como Favorita” nas propriedades). Na aba **⭐ Favoritas** você **aplica**
  na tela atual, **duplica** para criar variações e **exclui**. Com o Supabase
  conectado, as favoritas sincronizam com todos os aparelhos (tabela `neon_favoritas`).
- **🗂 Telas prontas (presets)**: guarde montagens completas — “Inauguração”,
  “Promoção”, “Normal”… — e troque entre elas **com 1 clique na TV** (botões no topo
  do Indoor) ou no painel (botão **🗂 Telas prontas**). “📺 Definir na TV” troca o que
  está no ar sem mexer na edição. Sincroniza na tabela `neon_tel`.
- **Letreiro ainda melhor**: velocidade em um toque (**⚡ Rápido / 🚶 Médio / 🐢 Lento**),
  ajuste fino em segundos, direção e cores — e o rolamento roda igual no painel e na TV,
  sem travar (texto curto emenda a passagem sem vão).
- **Mais cores e fontes**: paleta de 14 cores de um toque e **13 fontes** (Montserrat,
  Oswald, Archivo Black, Roboto Condensed, Merriweather, Dancing Script, Pacifico, Lobster…).
- **Mais pontos de encaixe**: as guias vermelhas pegam bordas, **terços, oitavos e
  meio** do palco, além das bordas e centros das outras camadas.
- **Animações nas letras**: **neon, piscar, brilho deslizante, cores dançando** e
  **8 modelos prontos** (botão “🎨 Modelos de letreiro”).
- **Faixa transparente**: marque “Faixa transparente” para o texto rolar por cima de
  fotos/vídeos, sem faixa colorida atrás.
- **Sem menu “copiar imagem”**: segurar o dedo numa imagem do palco durante a edição
  não abre mais o menu do Android.
- **8 alças de redimensionamento**, **alinhamento rápido**, **ordem por passos**
  (Ctrl + [ ]) e **Enquadramento de vídeo** (cobrir / inteiro / esticar).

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
