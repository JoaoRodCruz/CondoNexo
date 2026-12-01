-- =========================================================================
-- Condo NEXO · Cadastro de Novo Cliente (Modelo Reutilizável)
-- Ex.: Ferreira Rodrigues, CETED e próximos clientes.
-- Rodar no SQL Editor do Supabase (NÃO precisa rodar schema.sql de novo).
-- =========================================================================

-- 1. Cadastrar o cliente (troque TODOS os valores de exemplo pelos dados reais)
insert into clientes (
  slug, nome, segmento, dono_nome, dono_whatsapp,
  inicio_campanha, verba, link_painel,
  meta_conta_anuncios, google_ads_cliente,
  crm_empresa_id, crm_equipe_id, conecta_slug
)
values (
  'ferreira-rodrigues',              -- slug único (minúsculas, sem acento/espaço) — mesmo valor do eventos-lp.js
  'Ferreira Rodrigues',              -- nome completo da empresa
  'Serviços para condomínios',       -- segmento do cliente (aparece em Insights e IA)
  'Nome do Dono',                    -- primeiro nome de quem recebe o resumo no WhatsApp
  '(21) 99999-9999',                 -- WhatsApp do dono
  '2026-11-29',                      -- data de início da campanha (YYYY-MM-DD)
  1200,                              -- verba mensal da Meta (R$)
  'nexo.condoperformance.com.br',
  'act_0000000000000000',            -- ID da conta de anúncios na Meta (act_...) — deixe null se ainda não tiver
  null,                              -- ID do Google Ads (000-000-0000) ou null se desligado
  null,                              -- ID da empresa no CRM (Odoo)
  null,                              -- ID da equipe de vendas (funil) no CRM (Odoo)
  null                               -- slug no Condo Conecta (fase 2)
)
on conflict (slug) do update set
  nome = excluded.nome,
  segmento = excluded.segmento,
  dono_nome = excluded.dono_nome,
  dono_whatsapp = excluded.dono_whatsapp,
  inicio_campanha = excluded.inicio_campanha,
  verba = excluded.verba,
  meta_conta_anuncios = excluded.meta_conta_anuncios,
  google_ads_cliente = excluded.google_ads_cliente,
  crm_empresa_id = excluded.crm_empresa_id,
  crm_equipe_id = excluded.crm_equipe_id,
  conecta_slug = excluded.conecta_slug;

-- 2. Configuração inicial isolada do cliente
--    (canais, métricas, mapa de etapas do CRM -> funil padrão, resumo WhatsApp e regras da IA)
insert into config_cliente (cliente_id, canais, metricas, mapa_etapas, resumo, regras_ia)
select id,
  '{"meta":{"ativo":true,"captacao":"lp"},"google":{"ativo":false,"captacao":"lp"}}'::jsonb,
  '{"impressoes":true,"alcance":true,"frequencia":false,"investimento":true,"usado":true,"cliques":true,"ctr":false,"cpc":false,"cpm":false,"cpl":true}'::jsonb,
  '{"Lead Entrou":"lead-entrou","Qualificação":"qualificacao","Reunião":"reuniao","Proposta":"proposta","Ganhou":"fechado","Perda recuperável":"perdaRecuperavel","Perda definitiva":"perdaDefinitiva","Lead desqualificado":"desqualificado"}'::jsonb,
  '{"ativo":true,"whatsapp":"(21) 99999-9999","nome":"Nome do Dono","frequencia":"1","dia":"Segunda","dia2":"Quinta","hora":"09:00"}'::jsonb,
  'Use "condômino", nunca "morador", e "condomínio", nunca "prédio".'
from clientes where slug = 'ferreira-rodrigues'
on conflict (cliente_id) do nothing;

-- 3. Registro inicial zerado em painel_dados (até a primeira execução dos fluxos do n8n)
insert into painel_dados (cliente_id, dados)
select id,
jsonb_build_object(
  'cliente', jsonb_build_object('nome', nome, 'dono', dono_nome, 'segmento', segmento),
  'atualizado_em', now(),
  'plataformas', jsonb_build_object(
    'meta', jsonb_build_object('ativo', true, 'inicio', inicio_campanha, 'verba', coalesce(verba, 0), 'valor_usado', 0, 'captacao', 'lp', 'impressoes', 0, 'alcance', 0, 'cliques', 0, 'formulario_nativo', 0, 'lp', jsonb_build_object('visitas', 0, 'cliques_botao', 0, 'formularios', 0)),
    'google', jsonb_build_object('ativo', false, 'inicio', inicio_campanha, 'verba', 0, 'valor_usado', 0, 'captacao', 'lp', 'impressoes', 0, 'cliques', 0, 'formulario_nativo', 0, 'lp', jsonb_build_object('visitas', 0, 'cliques_botao', 0, 'formularios', 0))
  ),
  'vendas_por_plataforma', jsonb_build_object(
    'meta', jsonb_build_object('abordagem', 0, 'qualificacao', 0, 'desqualificado', 0, 'reuniao', 0, 'proposta', 0, 'valor_propostas', 0, 'fechado', 0, 'perda_recuperavel', 0, 'perda_definitiva', 0),
    'google', jsonb_build_object('abordagem', 0, 'qualificacao', 0, 'desqualificado', 0, 'reuniao', 0, 'proposta', 0, 'valor_propostas', 0, 'fechado', 0, 'perda_recuperavel', 0, 'perda_definitiva', 0)
  ),
  'crm', jsonb_build_object('etapas', '[]'::jsonb, 'leads', '[]'::jsonb),
  'origens', '[
    {"id":"formulario","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"conecta","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"instagram","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"google","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"whatsapp","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"facebook","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"site","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0},
    {"id":"email","conectado":false,"leads":0,"reunioes":0,"propostas":0,"valor_propostas":0,"contratos":0,"receita":0}
  ]'::jsonb
)
from clientes where slug = 'ferreira-rodrigues'
on conflict (cliente_id) do nothing;

-- =========================================================================
-- Depois de rodar este SQL:
-- 1. O novo cliente já aparece no seletor "Cliente ativo" para Master e Dev.
-- 2. Master ou Desenvolvedor cria o login do dono/equipe na aba Equipe do painel
--    (definindo login, senha, troca no 1º acesso e quais ambientes pode ver).
-- 3. Os fluxos 01 (Meta), 03 (LP) e 04 (CRM) do n8n já passam a atualizar
--    automaticamente os dados dele sem interferir na Aliança Pisos!
-- =========================================================================

