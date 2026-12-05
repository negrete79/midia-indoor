-- =====================================================================
--  NeonPlay – COMANDO COMPLETO DO SUPABASE
--  Prepara o projeto para o app NeonPlay (mídia indoor) funcionar
--  sincronizado entre o painel e as TVs. Pode rodar num projeto novo
--  (do zero) ou por cima de um projeto que já tinha outras tabelas:
--
--    1. Tabela "neon_config" (uma linha só, id = 1: formato, fundo,
--       sentido do giro e a cena que está no ar)
--    2. Tabela "neon_camadas" (cada bloco da tela, com posição, ordem
--       e conteúdo em JSON)
--    3. A linha 1 da configuração
--    4. Acesso do painel e da TV (RLS: ler, salvar, inserir, apagar)
--    5. Buckets do Storage "neonplay-imagens" (fotos do painel) e
--       "neonplay-videos" (MP4), com leitura pública e upload liberado
--    6. Tabelas das favoritas ("neon_favoritas") e das cenas gravadas
--       no editor ("neon_tel")
--
--  Como usar: Supabase → SQL Editor → New query → cole tudo → Run.
--  Pode rodar de novo sem medo: nada é recriado nem apagado se já
--  existir, e os seus dados atuais continuam lá.
--
--  Depois de rodar: no Supabase vá em Settings → API e copie a
--  "Project URL" e a chave "anon public". Cole as duas no app
--  NeonPlay, botão ☁️ Conectar.
-- =====================================================================

-- ---------- 1. TABELA DE CONFIGURAÇÃO ----------
-- A configuração é uma única linha (id = 1): formato da tela
-- (horizontal 16:9 ou vertical 9:16), cor de fundo, sentido em que a
-- cena vertical vira numa TV deitada e a cena que está no ar.
create table if not exists public.neon_config (
  id integer primary key
);

alter table public.neon_config add column if not exists orientacao text default 'horizontal'; -- horizontal | vertical
alter table public.neon_config add column if not exists giro text default 'horario'; -- horario | antihorario | nenhum
alter table public.neon_config add column if not exists fundo text default '#05070f';
alter table public.neon_config add column if not exists atualizado_em timestamptz default now();
alter table public.neon_config add column if not exists reboot_ped timestamptz; -- pedido do botão "Reiniciar TV" do painel (pode ficar nulo)

-- ---------- 2. TABELA DE CAMADAS ----------
-- Cada camada é um bloco posicionado na tela (carrossel, vídeo, texto,
-- letreiro, clima, relógio, QR Code ou site). x/y/w/h são porcentagem
-- da tela; "ordem" define quem fica na frente (maior = frente).
-- O campo "conteudo" guarda o que muda por tipo (links, cores, texto…).
create table if not exists public.neon_camadas (
  id text primary key,
  nome text default 'Camada',
  tipo text default 'texto',        -- carrossel | video | imagem | texto | letreiro | clima | relogio | qr | site
  visivel boolean default true,
  travada boolean default false,    -- trava individual anti-erro do painel
  rot real default 0,
  opac integer default 100,
  fundo text default 'transparente',
  raio integer default 0,
  x real default 0,
  y real default 0,
  w real default 40,
  h real default 20,
  ordem integer default 0,
  conteudo jsonb default '{}'::jsonb,
  atualizado_em timestamptz default now()
);

create index if not exists neon_camadas_ordem_idx on public.neon_camadas (ordem);

-- agenda da camada (opcional): {ativo, dias, ini, fim} — exibir só em
-- dias e horários programados (promoção de almoço, recado da noite…).
-- Camadas sem agenda (ou com ativo=false) aparecem sempre.
alter table public.neon_camadas add column if not exists agenda jsonb;

-- ---------- 3. LINHA 1 DA CONFIGURAÇÃO ----------
insert into public.neon_config (id) values (1) on conflict (id) do nothing;

-- ---------- 4. ACESSO DO PAINEL E DA TV (RLS) ----------
-- O painel não tem login: quem tem o endereço do app lê a configuração
-- e as camadas, e o painel salva, insere e apaga — igual ao
-- comportamento dos buckets. Se um dia quiser exigir login, troque
-- estas políticas por versões com auth.role() = 'authenticated'.
alter table public.neon_config enable row level security;
alter table public.neon_camadas enable row level security;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_config' and policyname = 'neon config - leitura publica'
  ) then
    create policy "neon config - leitura publica" on public.neon_config
      for select using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_config' and policyname = 'neon config - salvar'
  ) then
    create policy "neon config - salvar" on public.neon_config
      for update using (true) with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_config' and policyname = 'neon config - inserir'
  ) then
    create policy "neon config - inserir" on public.neon_config
      for insert with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_camadas' and policyname = 'neon camadas - leitura publica'
  ) then
    create policy "neon camadas - leitura publica" on public.neon_camadas
      for select using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_camadas' and policyname = 'neon camadas - inserir'
  ) then
    create policy "neon camadas - inserir" on public.neon_camadas
      for insert with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_camadas' and policyname = 'neon camadas - editar'
  ) then
    create policy "neon camadas - editar" on public.neon_camadas
      for update using (true) with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_camadas' and policyname = 'neon camadas - apagar'
  ) then
    create policy "neon camadas - apagar" on public.neon_camadas
      for delete using (true);
  end if;
end $$;

-- ---------- 5. STORAGE: BUCKETS E REGRAS DE UPLOAD ----------
-- Bucket público das imagens do painel: quem tem o link vê a imagem.
insert into storage.buckets (id, name, public)
values ('neonplay-imagens', 'neonplay-imagens', true)
on conflict (id) do nothing;

-- Bucket público dos vídeos (MP4) para usar no tipo de camada "Vídeo".
insert into storage.buckets (id, name, public)
values ('neonplay-videos', 'neonplay-videos', true)
on conflict (id) do nothing;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay imagens - leitura publica'
  ) then
    create policy "neonplay imagens - leitura publica" on storage.objects
      for select using (bucket_id = 'neonplay-imagens');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay imagens - upload'
  ) then
    create policy "neonplay imagens - upload" on storage.objects
      for insert with check (bucket_id = 'neonplay-imagens');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay imagens - apagar'
  ) then
    create policy "neonplay imagens - apagar" on storage.objects
      for delete using (bucket_id = 'neonplay-imagens');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay videos - leitura publica'
  ) then
    create policy "neonplay videos - leitura publica" on storage.objects
      for select using (bucket_id = 'neonplay-videos');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay videos - upload'
  ) then
    create policy "neonplay videos - upload" on storage.objects
      for insert with check (bucket_id = 'neonplay-videos');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'neonplay videos - apagar'
  ) then
    create policy "neonplay videos - apagar" on storage.objects
      for delete using (bucket_id = 'neonplay-videos');
  end if;
end $$;

-- ---------- 6. TABELA DE CAMADAS FAVORITAS ----------
-- Cada linha é uma camada guardada pelo botão “⭐ Salvar como Favorita”
-- no painel, para reutilizar em qualquer tela ou dispositivo.
create table if not exists public.neon_favoritas (
  id text primary key,
  nome text default 'Favorita',
  tipo text default 'texto',
  conteudo jsonb default '{}'::jsonb,
  imagem_url text default '',
  video_urls jsonb default '[]'::jsonb,
  config_json jsonb default '{}'::jsonb,
  atualizado_em timestamptz default now()
);

-- ---------- 7. TABELA DE TELAS PRONTAS (PRESETS) ----------
-- Montagens completas salvas (“Inauguração”, “Promoção”, “Normal”…).
-- O campo "tela_ativa" na configuração diz qual tela está no ar nas TVs.
create table if not exists public.neon_tel (
  nome text primary key,
  dados jsonb default '{}'::jsonb,
  atualizado_em timestamptz default now()
);

alter table public.neon_config add column if not exists tela_ativa text;

-- ---------- 8. ACESSO DAS NOVAS TABELAS (RLS) ----------
alter table public.neon_favoritas enable row level security;
alter table public.neon_tel enable row level security;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_favoritas' and policyname = 'neon favoritas - leitura publica'
  ) then
    create policy "neon favoritas - leitura publica" on public.neon_favoritas
      for select using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_favoritas' and policyname = 'neon favoritas - inserir'
  ) then
    create policy "neon favoritas - inserir" on public.neon_favoritas
      for insert with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_favoritas' and policyname = 'neon favoritas - editar'
  ) then
    create policy "neon favoritas - editar" on public.neon_favoritas
      for update using (true) with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_favoritas' and policyname = 'neon favoritas - apagar'
  ) then
    create policy "neon favoritas - apagar" on public.neon_favoritas
      for delete using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tel' and policyname = 'neon telas - leitura publica'
  ) then
    create policy "neon telas - leitura publica" on public.neon_tel
      for select using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tel' and policyname = 'neon telas - inserir'
  ) then
    create policy "neon telas - inserir" on public.neon_tel
      for insert with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tel' and policyname = 'neon telas - editar'
  ) then
    create policy "neon telas - editar" on public.neon_tel
      for update using (true) with check (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tel' and policyname = 'neon telas - apagar'
  ) then
    create policy "neon telas - apagar" on public.neon_tel
      for delete using (true);
  end if;
end $$;

-- ---------- 7. TABELA DAS TVs (PLAYERS): PAREAMENTO E MONITORAMENTO ----------
-- Cada aparelho rodando o Player web (ou qualquer player compatível) tem
-- uma linha aqui. Enquanto não está pareado, guarda o "codigo" de 6
-- dígitos que aparece na tela dele; o painel (botão 🖥️ Telas) casa esse
-- código com nome, unidade (loja) e a cena que a TV deve mostrar.
-- Depois de pareado (codigo = ''), o aparelho atualiza "online_em" — é o
-- heartbeat que o painel usa para mostrar conectada/desconectada.
create table if not exists public.neon_tvs (
  id text primary key,               -- identificador do aparelho (gerado no player)
  nome text default '',              -- nome dado no painel (ex.: TV Caixa 1)
  unidade text default '',           -- unidade/loja (ex.: Centro — Shopping)
  cena text default '',              -- cena/playlist que esta TV mostra ('' = ao vivo)
  codigo text default '',            -- código de pareamento atual ('' = pareado)
  online_em timestamptz,             -- última resposta do player (heartbeat)
  ver text default '',               -- versão do arquivo do player
  atualizado_em timestamptz default now()
);

create index if not exists neon_tvs_codigo_idx on public.neon_tvs (codigo);

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tvs' and policyname = 'neon tvs - leitura publica'
  ) then
    create policy "neon tvs - leitura publica" on public.neon_tvs
      for select using (true);
  end if;
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tvs' and policyname = 'neon tvs - inserir'
  ) then
    create policy "neon tvs - inserir" on public.neon_tvs
      for insert with check (true);
  end if;
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tvs' and policyname = 'neon tvs - editar'
  ) then
    create policy "neon tvs - editar" on public.neon_tvs
      for update using (true) with check (true);
  end if;
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'neon_tvs' and policyname = 'neon tvs - apagar'
  ) then
    create policy "neon tvs - apagar" on public.neon_tvs
      for delete using (true);
  end if;
end $$;

-- ---------- PRONTO ----------
-- Agora é só abrir o NeonPlay, clicar em ☁️ Conectar e colar a
-- "Project URL" e a chave "anon public". A primeira conexão sobe as
-- camadas locais para o Supabase; depois, qualquer alteração no painel
-- sincroniza sozinha — e a TV carrega tudo automaticamente.
-- Para várias TVs: rode este SQL (uma vez a mais cria a tabela neon_tvs),
-- abra o Player web na TV, e pareie pelo código no painel → 🖥️ Telas.
