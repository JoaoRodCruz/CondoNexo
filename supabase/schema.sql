-- Condo NEXO: estrutura do banco no Supabase
-- Rodar no SQL Editor do projeto. Login: Supabase Auth (e-mail e senha).

-- Clientes da Condo (um registro por empresa atendida)
create table if not exists clientes (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,              -- ex: alianca-pisos (usado no link alianca-pisos.nexo...)
  nome text not null,                     -- ex: Aliança Pisos e Serviços Prediais
  segmento text,
  dono_nome text,
  dono_whatsapp text,
  inicio_campanha date,
  verba numeric,
  link_painel text default 'nexo.condoperformance.com.br',
  -- onde o n8n busca os dados deste cliente
  meta_conta_anuncios text,               -- ID da conta de anúncios na Meta (act_...)
  google_ads_cliente text,                -- ID do cliente no Google Ads (000-000-0000)
  crm_empresa_id integer,                 -- empresa do cliente no CRM (crm.condoperformance.com.br)
  crm_equipe_id integer,                  -- equipe de vendas (funil) do cliente no CRM
  conecta_slug text,                      -- página do cliente no Condo Conecta (condoconecta.com)
  ativo boolean default true,
  criado_em timestamptz default now()
);

-- Garantir coluna link_painel em instalações anteriores
alter table clientes add column if not exists link_painel text default 'nexo.condoperformance.com.br';

-- Quem acessa o quê
-- perfil: master | dev | dono | equipe (master e dev têm acesso total igual)
create table if not exists acessos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  cliente_id uuid references clientes(id) on delete cascade,  -- compatibilidade: 1º cliente ou null quando vê todos
  clientes_ids uuid[] default '{}'::uuid[],                   -- ambientes (clientes) que o usuário pode enxergar
  ver_todos_clientes boolean default false,                   -- true = enxerga todos os clientes atuais e futuros
  nome text not null,
  login text,                                                 -- login curto (usuário) para entrar no painel (opcional; único case-insensitive)
  email text,                                                 -- e-mail de autenticação no Supabase Auth
  cargo text,
  perfil text not null check (perfil in ('master','dev','dono','equipe')),
  trocar_senha boolean default true,                          -- força troca no primeiro login
  ativo boolean default true,
  criado_em timestamptz default now()
);

alter table acessos add column if not exists email text;
alter table acessos add column if not exists login text;
alter table acessos add column if not exists clientes_ids uuid[] default '{}'::uuid[];
alter table acessos add column if not exists ver_todos_clientes boolean default false;

create unique index if not exists idx_acessos_login_unique
  on acessos (lower(login))
  where login is not null and login <> '';

-- Migração idempotente de registros antigos para o modelo multi-ambiente
update acessos
set ver_todos_clientes = true
where perfil in ('master','dev')
  and cliente_id is null
  and coalesce(array_length(clientes_ids, 1), 0) = 0
  and coalesce(ver_todos_clientes, false) = false;

update acessos
set clientes_ids = array[cliente_id]
where cliente_id is not null
  and coalesce(array_length(clientes_ids, 1), 0) = 0;

-- O JSON que o n8n grava e o painel lê (formato em docs/contrato-de-dados.json)
create table if not exists painel_dados (
  cliente_id uuid primary key references clientes(id) on delete cascade,
  dados jsonb not null,
  atualizado_em timestamptz default now()
);

-- O que a Condo configura por cliente: plataformas, captação, métricas, etapas, roteiro de Insights
create table if not exists config_cliente (
  cliente_id uuid primary key references clientes(id) on delete cascade,
  -- plataformas de mídia e como cada uma capta o lead: 'lp' | 'nativo' | 'ambos'
  canais jsonb default '{"meta":{"ativo":true,"captacao":"nativo"},"google":{"ativo":false,"captacao":"lp"}}'::jsonb,
  metricas jsonb default '{}'::jsonb,
  mapa_etapas jsonb default '{}'::jsonb,   -- etapa do CRM -> etapa do funil padrão
  roteiro jsonb default '[]'::jsonb,       -- etapas de Insights e mensagens prontas
  pontos_contato jsonb default '[]'::jsonb, -- blocos e portarias do plano deste cliente (fase 2)
  resumo jsonb default '{}'::jsonb,        -- whatsapp, nome, dia, dia2, hora, frequencia, ativo
  regras_ia text,                          -- regras específicas do cliente para o Gestor Comercial IA
  atualizado_em timestamptz default now()
);

alter table config_cliente add column if not exists regras_ia text;

-- Eventos individuais da Landing Page e Condo Conecta (gravados pelo webhook do n8n)
-- Evita sobrescrever painel_dados em acessos simultâneos; o n8n agrega daqui para o JSON
create table if not exists lp_eventos (
  id bigserial primary key,
  cliente_id uuid not null references clientes(id) on delete cascade,
  evento text not null check (evento in ('visita','clique_botao','formulario','whatsapp_conecta')),
  plataforma text,                         -- meta | google | condoconecta | direto
  utm jsonb default '{}'::jsonb,
  criado_em timestamptz default now()
);

create index if not exists idx_lp_eventos_cliente_data on lp_eventos (cliente_id, criado_em desc);
create index if not exists idx_lp_eventos_agregacao on lp_eventos (cliente_id, plataforma, evento);

-- Histórico dos resumos enviados, alertas e análises da IA
create table if not exists envios (
  id bigserial primary key,
  cliente_id uuid references clientes(id) on delete cascade,
  tipo text check (tipo in ('resumo_whatsapp','analise_ia','alerta_lead')),
  conteudo text,
  status text,
  criado_em timestamptz default now()
);

create index if not exists idx_envios_cliente_tipo on envios (cliente_id, tipo, criado_em desc);

-- ===== Regras de acesso (RLS) =====
alter table clientes enable row level security;
alter table acessos enable row level security;
alter table painel_dados enable row level security;
alter table config_cliente enable row level security;
alter table lp_eventos enable row level security;
alter table envios enable row level security;

create or replace function eh_condo() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from acessos where user_id = auth.uid() and ativo and perfil in ('master','dev'));
$$;

-- Desenvolvedor (dev) possui acesso total equivalente ao Master
create or replace function eh_master() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from acessos where user_id = auth.uid() and ativo and perfil in ('master','dev'));
$$;

-- Verifica se o usuário autenticado tem permissão para enxergar o ambiente (cliente) informado
create or replace function pode_ver_cliente(cid uuid) returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from acessos
    where user_id = auth.uid()
      and ativo = true
      and (
        ver_todos_clientes = true
        or (perfil in ('master','dev') and coalesce(array_length(clientes_ids, 1), 0) = 0 and cliente_id is null)
        or cid = cliente_id
        or cid = any(coalesce(clientes_ids, '{}'::uuid[]))
      )
  );
$$;

create or replace function meu_cliente() returns uuid language sql stable security definer set search_path = public as $$
  select coalesce(cliente_id, clientes_ids[1]) from acessos where user_id = auth.uid() and ativo and perfil in ('dono','equipe') limit 1;
$$;

create or replace function sou_dono() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from acessos where user_id = auth.uid() and ativo and perfil = 'dono');
$$;

-- Resolve login (usuário) ou e-mail para o e-mail autenticado no Supabase Auth
create or replace function resolver_login_email(p_login text) returns text language sql stable security definer set search_path = public as $$
  select email from acessos
  where ativo = true
    and (lower(login) = lower(trim(p_login)) or lower(email) = lower(trim(p_login)))
  limit 1;
$$;

-- Permite ao próprio usuário concluir a troca obrigatória de senha no 1º acesso
create or replace function concluir_primeiro_acesso() returns void language sql security definer set search_path = public as $$
  update acessos set trocar_senha = false where user_id = auth.uid() and ativo;
$$;

-- Permissões de schema, tabelas e funções para usuários logados (quem filtra as linhas são as políticas RLS abaixo)
grant usage on schema public to anon, authenticated, service_role;
grant select, insert, update, delete on clientes, acessos, painel_dados, config_cliente, lp_eventos, envios to authenticated;
grant all on all tables in schema public to service_role;
grant usage, select on all sequences in schema public to authenticated;
grant all on all sequences in schema public to service_role;
grant execute on function eh_condo(), eh_master(), pode_ver_cliente(uuid), meu_cliente(), sou_dono(), concluir_primeiro_acesso() to authenticated;
grant execute on function resolver_login_email(text) to anon, authenticated;
grant all on all functions in schema public to service_role;

-- Políticas de leitura
drop policy if exists "ler clientes" on clientes;
create policy "ler clientes" on clientes for select
  using (pode_ver_cliente(id));

drop policy if exists "ler painel" on painel_dados;
create policy "ler painel" on painel_dados for select
  using (pode_ver_cliente(cliente_id));

drop policy if exists "ler config" on config_cliente;
create policy "ler config" on config_cliente for select
  using (pode_ver_cliente(cliente_id));

drop policy if exists "ler acessos" on acessos;
create policy "ler acessos" on acessos for select
  using (eh_condo() or user_id = auth.uid());

drop policy if exists "ler lp_eventos" on lp_eventos;
create policy "ler lp_eventos" on lp_eventos for select
  using (eh_condo() and pode_ver_cliente(cliente_id));

drop policy if exists "ler envios" on envios;
create policy "ler envios" on envios for select
  using (
    (eh_condo() and pode_ver_cliente(cliente_id))
    or (sou_dono() and pode_ver_cliente(cliente_id) and tipo = 'resumo_whatsapp')
  );

-- Políticas de escrita (o n8n grava com a chave service_role, que ignora RLS)
drop policy if exists "condo edita clientes" on clientes;
create policy "condo edita clientes" on clientes for all
  using (eh_condo() and pode_ver_cliente(id)) with check (eh_condo());

drop policy if exists "condo edita config" on config_cliente;
create policy "condo edita config" on config_cliente for all
  using (eh_condo() and pode_ver_cliente(cliente_id)) with check (eh_condo() and pode_ver_cliente(cliente_id));

-- Gestão de acessos/equipe liberada para Master e Desenvolvedor (criar/remover no Auth via n8n)
drop policy if exists "condo edita acessos" on acessos;
drop policy if exists "master edita acessos" on acessos;
create policy "condo edita acessos" on acessos for all
  using (eh_condo()) with check (eh_condo());
