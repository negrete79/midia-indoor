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

1. No Supabase → **SQL Editor** → cole o conteúdo de `supabase-neonplay.sql` → **Run**.
   Se você já tinha o NeonPlay instalado, **rode de novo** depois de atualizar os
   arquivos: o comando adiciona o que faltou (o sentido do giro, as cenas gravadas
   e as favoritas) sem apagar nada do que já está salvo.
2. Em **Settings → API keys** copie a **URL do projeto** e a chave **`sb_publishable_…`**.
3. No Painel, clique em **☁️ Conectar**, cole os dois campos → **Testar e conectar**.
4. Ainda no mesmo modal, clique em **🖥 Abrir Indoor** (prévia) ou
   **🔗 Copiar link da TV (Indoor)** e abra o link no navegador da TV —
   ele conecta sozinho, sem digitar chave, e atualiza a cada 6 segundos.

A partir daí: mudou no painel → a TV muda sozinha.

## 3.1. Várias TVs / multi-loja (Telas & Players)

Para gerenciar várias telas, em uma ou várias unidades/lojas:

1. Rode o `supabase-neonplay.sql` **de novo** no SQL Editor — ele cria a
   tabela `neon_tvs` (pareamento e monitoramento) e a coluna `agenda`
   das camadas. Pode rodar por cima: nada é apagado.
2. No painel, clique em **🖥️ Telas**. O campo de cima é o **endereço deste
   servidor — é o que o player pede**. Abra esse endereço no aparelho da TV
   (navegador, Android TV, Windows, Raspberry Pi, BrightSign — ver
   **📺 Players** no painel).
3. O player mostra um **código de 6 dígitos**. No painel, digite o código,
   dê o **nome da TV**, a **unidade/loja** e escolha a **programação**
   (uma cena gravada, ou "Ao vivo" para seguir o editor) → **Parear**.
4. A lista mostra cada TV com o status em tempo real: 🟢 conectada /
   🔴 desconectada, a última resposta e a versão do player. Troque a
   programação de uma loja pelo seletor ao lado da TV — atualiza na hora,
   sem pendrive e sem deslocamento. Cada loja mostra só a própria
   programação (conteúdo por unidade).

**Playlists e agendamentos:** em qualquer camada (editor), no grupo
**⏰ Agenda**, marque "Programar exibição por horário", escolha os dias e
o horário (ex.: promoção de almoço 11:00–14:00). Na TV a camada entra e
sai do ar sozinha — de 22:00 até 02:00 atravessa a madrugada.

## 4. O que há de novo na edição

- **Prévia presa no cabeçalho**: no celular, ao rolar para baixo para editar, o
  palco vira uma **faixa fixa presa ao cabeçalho, só ele sozinho** — a lista de
  camadas e as propriedades rolam por baixo dela, nada passa por cima. Botões
  **⛶ expandir** (volta ao palco grande) e **✕ fechar** (recolhe a faixa; ao rolar
  de volta ao topo ela volta sozinha).
- **Horizontal | Vertical lado a lado**: a barra acima do palco (e também
  **Ajustes da tela**, quando nenhuma camada está selecionada) tem os dois
  formatos um do lado do outro. Trocar o formato não desarruma as camadas.
- **Vertical vira TUDO na TV**: numa cena vertical exibida numa TV deitada, o
  **palco inteiro gira 90°** — vídeos, letreiros, relógio, clima e textos juntos —
  e ocupa a tela de ponta a ponta. O sentido é escolhido no painel (**↻ Horário**,
  **↺ Anti-horário** ou **⊘ Não gira**, que deixa a cena em faixa no meio) e
  também no botão **↻ Giro** da TV. No celular em pé com cena horizontal continua
  aparecendo o aviso **“🔄 Vire o celular”**.
- **🎬 Cenas (gravar e criar outras no editor)**: **💾 Gravar** guarda a tela
  montada com um nome; **＋ Nova** abre uma cena em branco; **🎬 Cenas** lista as
  gravadas — abra, **duplique**, **pôr na TV** ou apague cada uma. A barra mostra
  a cena aberta e avisa **“alterações sem gravar”**. Na TV, as cenas aparecem
  como botões no topo para trocar com 1 clique (tabela `neon_tel`).
- **Vários vídeos na mesma aba**: dentro da camada de vídeo, o botão
  **＋ Adicionar vídeo** aceita um link (MP4 ou YouTube) ou **vários de uma vez**
  (um por linha). Ordene arrastando pelo ⠿ ou com ⬆⬇, apague com 🗑. Na TV eles
  tocam **em sequência, em loop, sem tela preta** entre um e outro.
- **✨ Modelos prontos em um só lugar** (botão **✨ Modelos prontos**, com abas):
  - **🖥️ Telas prontas**: 7 montagens completas.
  - **📢 Letreiros**: modelos de **ônibus, estação de ônibus, metrô, aeroporto,
    shopping, lanchonete, cinema, senha, posto, farmácia e mercado** em painel de
    LED, mais os clássicos e os de canto. Os textos (preços, horários, voos) são
    exemplos — troque pelos seus.
  - **✨ Letras animadas**: 11 modelos de texto prontos com **neon, piscar, brilho,
    cores, batida, glitch, ondinha, pulinhos, girando, elástico** e **máquina de
    escrever** (digita e apaga sem parar). O mesmo efeito pode ser escolhido nas
    propriedades de qualquer texto ou letreiro.
  - **🔤 Fontes**: **29 fontes** (Montserrat, Oswald, Anton, Bebas Neue, Bangers,
    Orbitron, Press Start 2P, Dancing Script, Pacifico, Lobster…).
  - **🕒 Relógios**: **digital, flip, analógico, neon e compacto**, com 24 h/AM-PM,
    data e segundos.
  - **🌤️ Clima**: **4 modelos** (hoje, grande, vários dias e barra), com sensação
    térmica opcional.
- **Letreiro nos cantos**: em **Posição rápida**, **⬅ Lado esquerdo** e
  **Lado direito ➡** põem o letreiro em pé, ocupando a altura toda da tela, e a
  direção pode ser **⬆ sobe** ou **⬇ desce**. Há também rodapé e topo.
- **Letreiro com selo e estilo LED**: um **selo** (ex.: “ATENÇÃO”, nome da linha de
  ônibus) na frente do texto, estilo **painel de LED** (letras pontilhadas) e
  velocidade em um toque (**⚡ Rápido / 🚶 Médio / 🐢 Lento**).
- **⭐ Favoritas**: salve qualquer camada como favorita (botão ⭐ na lista ou
  “Salvar como Favorita” nas propriedades). Na aba **⭐ Favoritas** você **aplica**
  na tela atual, **duplica** para criar variações e **exclui**. Com o Supabase
  conectado, as favoritas sincronizam com todos os aparelhos (tabela `neon_favoritas`).
- **Mais cores e fontes**: paleta de 14 cores de um toque.
- **Mais pontos de encaixe**: as guias vermelhas pegam bordas, **terços, oitavos e
  meio** do palco, além das bordas e centros das outras camadas.
- **Faixa transparente**: marque “Faixa transparente” para o texto rolar por cima de
  fotos/vídeos, sem faixa colorida atrás.
- **Sem menu “copiar imagem”**: segurar o dedo numa imagem do palco durante a edição
  não abre mais o menu do Android.
- **8 alças de redimensionamento**, **alinhamento rápido**, **ordem por passos**
  (Ctrl + [ ]) e **Enquadramento de vídeo** (cobrir / inteiro / esticar).

### Novidades desta versão (2026-12-05b)

- **Código de parear sempre visível**: o player mostra os 6 dígitos na TV
  assim que abre, mesmo antes de conectar (a linha de baixo mostra o estado
  da conexão). **Nuvem automática**: preencha `neonplay-nuvem.json` (url e
  key do seu Supabase) e o player conecta sozinho só pelo endereço do
  servidor — sem link do painel e sem digitar chave.
- **Tema claro e escuro** no painel (botão 🌙/☀️ no topo; fica salvo). A TV
  continua sempre escura, como manda o bom senso em telão de loja.
- **Editor 1 (Horizontal) e Editor 2 (Vertical)**: dois espaços de edição
  independentes — o que você faz em um não mexe no outro (troca pelo
  seletor 1 ▭ / 2 ▯ no topo).
- **📤 Postar**: escolhe **o que** postar (o que está no editor, gravado
  como cena, ou uma cena pronta) e **onde** — telas agrupadas por
  unidade/loja, com código da tela e status. Ex.: “Loja da Irani · tela
  0001 · Postar”.
- **Mover as linhas de edição para onde quiser**: arraste e solte as
  camadas na lista para reordenar (a primeira da lista fica na frente do
  palco). Nos vídeos da playlist o arrasto já existia.
- **Girar ±90°** em um clique (texto, letreiro, imagem, vídeo…), além do
  campo de rotação fina; letreiro já tem direção esquerda/direita/sobe/desce.
- **Áudio nos vídeos do YouTube**: na camada de vídeo, desmarque “Iniciar
  sem som” — o YouTube (e o MP4) toca com áudio. O navegador só libera o
  som depois de um toque: na TV, o primeiro toque (ou ⛶ tela cheia)
  destrava o volume automaticamente.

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
neonplay-nuvem.json       → nuvem automática do player (url e key do seu Supabase)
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
