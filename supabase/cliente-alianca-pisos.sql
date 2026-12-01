-- Condo NEXO · cadastro da Aliança Pisos e Serviços Prediais
-- Rodar no SQL Editor DEPOIS do schema.sql.
-- Campos marcados com "preencher" o João completa antes de rodar.

insert into clientes (slug, nome, segmento, dono_nome, dono_whatsapp, inicio_campanha, verba, link_painel,
                      meta_conta_anuncios, google_ads_cliente, crm_empresa_id, crm_equipe_id, conecta_slug)
values (
  'alianca-pisos',
  'Aliança Pisos e Serviços Prediais',
  'Pisos epóxi e PU, demarcação de vagas e recuperação de garagens para condomínios',
  'Quézia',
  '(21) 98507-6861',                 -- confirmar com a Tereza antes de ligar o resumo
  '2026-11-12',                      -- campanha 1 da Meta (confirmar com a Tereza: 12/11 ou 06/11)
  1200,                              -- verba mensal da Meta
  'nexo.condoperformance.com.br',
  'act_3443403595840275',            -- Aliança Pisos | Meta Ads
  null,                              -- sem Google Ads por enquanto
  9,                                 -- empresa no CRM (Odoo)
  16,                                -- equipe "ALIANÇA PISOS SERVIÇOS PREDIAIS" no CRM (Odoo) | etapa "Lead Entrou" = stage_id 58
  null                               -- preencher quando a Aliança entrar no Condo Conecta
)
on conflict (slug) do update set
  crm_empresa_id = excluded.crm_empresa_id,
  crm_equipe_id = excluded.crm_equipe_id;

insert into config_cliente (cliente_id, canais, metricas, mapa_etapas, resumo, regras_ia, roteiro)
select id,
  '{"meta":{"ativo":true,"captacao":"lp"},"google":{"ativo":false,"captacao":"lp"}}'::jsonb,
  '{"impressoes":true,"alcance":true,"frequencia":false,"investimento":true,"usado":true,"cliques":true,"ctr":false,"cpc":false,"cpm":false,"cpl":true}'::jsonb,
  -- etapa do CRM da Aliança -> etapa do funil padrão do NEXO
  '{"Lead Entrou":"lead-entrou","Qualificação":"qualificacao","Orçamento Fotos":"qualificacao","Visita técnica":"reuniao","Proposta":"proposta","Ganhou":"fechado","Perda recuperável":"perdaRecuperavel","Lead desqualificado":"desqualificado"}'::jsonb,
  '{"ativo":true,"whatsapp":"(21) 98507-6861","nome":"Quézia","frequencia":"1","dia":"Segunda","dia2":"Quinta","hora":"09:00"}'::jsonb,
  'Use "condômino", nunca "morador", e "condomínio", nunca "prédio". Fale em "vagas PCD e vagas especiais". Amostra técnica no local só existe quando as três condições se juntam: metragem acima de 1.000 m², orçamento pré-aprovado e a única dúvida ser o acabamento final. Nunca diga que basta ter mais de 1.000 m².',
  '[
    {"id":"pb-lead","etapa":"Lead Entrou","crm":"lead-entrou","cor":"var(--blue)","prazo":"Em até 15 minutos","quem":"Comercial","objetivo":"Falar com o síndico enquanto o interesse ainda está quente. Quem responde primeiro sai na frente.","fazer":["Responder pelo WhatsApp, não por e-mail","Se não responder em 2 horas, ligar uma vez","Conferir no CRM de onde o lead veio (plataforma e ponto de contato)"],"msgs":[["Primeira mensagem","Olá, {nome}! Aqui é {vendedor}, da Aliança Pisos. Recebi seu contato pela nossa página. Pra eu te ajudar direito: é para qual condomínio e qual área vocês querem tratar? Garagem, rampa, quadra ou outra área comum?"]]},
    {"id":"pb-qualificacao","etapa":"Qualificação","crm":"qualificacao","cor":"var(--green)","prazo":"No mesmo dia","quem":"Comercial","objetivo":"Entender a área, o problema e quem decide, para saber se vale seguir para o orçamento.","fazer":["Perguntar a área e a metragem aproximada","Entender o problema: piso gasto, trincas, demarcação apagada, vagas PCD e vagas especiais, rampa escorregadia","Descobrir se a decisão passa pelo conselho ou pela assembleia e qual o prazo","Perguntar como conheceu a Aliança e registrar no CRM","Se não tiver fit, marcar como lead desqualificado e anotar o motivo"],"msgs":[["Entender a demanda","{nome}, me conta rapidinho: qual a metragem aproximada da área, o que mais incomoda hoje no piso e pra quando vocês precisam resolver? A decisão passa pelo conselho ou vai para assembleia?"]]},
    {"id":"pb-fotos","etapa":"Orçamento Fotos","crm":"orcamento-fotos","cor":"var(--orange)","prazo":"Até 2 dias","quem":"Comercial","objetivo":"Ter uma primeira ideia do serviço pelas fotos e preparar a visita técnica.","fazer":["Pedir fotos gerais da área e de perto dos pontos com problema","Pedir a metragem, se o síndico tiver a planta","Com as fotos, já propor dia e horário para a visita técnica"],"msgs":[["Pedido de fotos","{nome}, pra eu adiantar a avaliação, consegue me mandar umas fotos da garagem? Uma geral de cada setor e algumas de perto dos pontos mais gastos ou com trinca. Se tiver a metragem ou a planta, ajuda bastante."]]},
    {"id":"pb-visita","etapa":"Visita técnica","crm":"visita-tecnica","cor":"var(--gold-500)","prazo":"Confirmar na véspera","quem":"Comercial e técnico","objetivo":"Avaliar o piso no local e sair da visita com tudo o que precisa para a proposta.","fazer":["Confirmar a visita um dia antes","Medir a área e avaliar trincas, fissuras e o estado do piso","Explicar como a obra é feita por setores, com parte da garagem funcionando","Combinar na própria visita a data de envio da proposta"],"msgs":[["Confirmação da visita","Oi, {nome}! Passando pra confirmar a visita técnica amanhã às {hora} no {condomínio}. Nosso técnico vai avaliar o piso e tirar as medidas. Combinado?"]]},
    {"id":"pb-proposta","etapa":"Proposta","crm":"proposta","cor":"var(--gold-400)","prazo":"Até 48h depois da visita","quem":"Comercial","objetivo":"Enviar uma proposta clara, fácil de levar para o conselho ou a assembleia aprovar.","fazer":["Deixar claro na proposta: sistema e espessura, tratamento de trincas e fissuras, vagas PCD e vagas especiais, setas e faixas, faixa de pedestre","Explicar a proposta num áudio curto","Oferecer um resumo de uma página para o conselho ou a assembleia","Amostra técnica no local só quando as três condições se juntam: metragem acima de 1.000 m², orçamento pré-aprovado e a única dúvida ser o acabamento final"],"msgs":[["Envio da proposta","{nome}, segue a proposta para o {condomínio}. Coloquei o sistema, a espessura, o tratamento das trincas e a sinalização que conversamos, com prazo e condições. Se precisar levar ao conselho ou à assembleia, preparo um resumo de uma página. Quer que eu te explique num áudio rápido?"]]},
    {"id":"pb-follow","etapa":"Follow-up da proposta","crm":"proposta","cor":"var(--orange)","prazo":"Dia 2, dia 5 e dia 10","quem":"Comercial","objetivo":"Não deixar a proposta esfriar. Em condomínio a decisão demora, mas some quem para de lembrar.","fazer":["Seguir a sequência abaixo, uma mensagem por vez","Se o síndico disser que depende do conselho ou da assembleia, perguntar a data da reunião","Depois do dia 10 sem resposta, ligar"],"msgs":[["Dia 2","Oi, {nome}! Conseguiu dar uma olhada na proposta? Se quiser ajustar algum item, é só falar."],["Dia 5","{nome}, sei que em condomínio a decisão às vezes passa pelo conselho ou pela assembleia. Quer que eu mande um resumo pra facilitar a aprovação?"],["Dia 10","{nome}, consigo segurar essas condições até {data}. Depois disso preciso revisar os valores. Faz sentido a gente conversar antes?"]]},
    {"id":"pb-ganhou","etapa":"Ganhou","crm":"ganhou","cor":"var(--green)","prazo":"Antes e depois da obra","quem":"Comercial e equipe técnica","objetivo":"Planejar a obra com o síndico, entregar bem e pedir indicação. Síndico conversa com outros síndicos.","fazer":["Combinar a divisão da garagem em setores e o cronograma","Preparar com o síndico o aviso aos condôminos com antecedência","Orientar sobre ventilação e cheiro durante a aplicação","Uma semana depois da entrega, pedir indicação"],"msgs":[["Pedido de indicação","{nome}, obrigado pela confiança! Ficou tudo certo com a garagem? Se conhecer outro síndico precisando cuidar do piso do condomínio, pode passar meu contato que a gente cuida do mesmo jeito."]]},
    {"id":"pb-perda-rec","etapa":"Perda recuperável","crm":"perda-recuperavel","cor":"var(--orange)","prazo":"Retomar em 60 dias","quem":"Comercial e marketing","objetivo":"O condomínio ainda tem potencial. Registrar o motivo e manter o contato até a próxima janela de decisão.","fazer":["Anotar o motivo no CRM (verba do ano, assembleia adiada, prazo, preço)","Perguntar quando será a próxima assembleia ou a previsão orçamentária","Agendar um novo contato em 60 dias","O lead entra na nutrição do marketing"],"msgs":[["Encerramento com porta aberta","{nome}, entendi. Obrigado pelo retorno! Fico à disposição quando o condomínio for retomar o assunto. Posso te chamar perto da próxima assembleia?"]]},
    {"id":"pb-desq","etapa":"Lead desqualificado","crm":"desqualificado","cor":"var(--red)","prazo":"No mesmo dia","quem":"Comercial","objetivo":"Registrar o motivo. Muitos desqualificados é sinal de que a campanha está trazendo o público errado.","fazer":["Anotar o motivo no CRM","Encerrar com educação"],"msgs":[["Encerramento","{nome}, obrigado pelo contato! Nesse caso não é um serviço que a gente atende, mas se surgir alguma necessidade de piso no condomínio, pode me chamar aqui."]]}
  ]'::jsonb
from clientes where slug = 'alianca-pisos'
on conflict (cliente_id) do update set
  roteiro = case when jsonb_array_length(coalesce(config_cliente.roteiro, '[]'::jsonb)) = 0 then excluded.roteiro else config_cliente.roteiro end;

-- Registro inicial zerado em painel_dados para exibir o painel enquanto o n8n não roda a primeira sincronização
insert into painel_dados (cliente_id, dados)
select id,
'{
  "cliente": {
    "nome": "Aliança Pisos e Serviços Prediais",
    "dono": "Quézia",
    "segmento": "Pisos epóxi e PU, demarcação de vagas e recuperação de garagens para condomínios"
  },
  "atualizado_em": "2026-11-13T20:30:00-03:00",
  "plataformas": {
    "meta": {
      "ativo": true,
      "inicio": "2026-11-12",
      "verba": 1200,
      "valor_usado": 0,
      "captacao": "lp",
      "impressoes": 0,
      "alcance": 0,
      "cliques": 0,
      "formulario_nativo": 0,
      "lp": { "visitas": 0, "cliques_botao": 0, "formularios": 0 }
    },
    "google": {
      "ativo": false,
      "inicio": "2026-11-12",
      "verba": 0,
      "valor_usado": 0,
      "captacao": "lp",
      "impressoes": 0,
      "cliques": 0,
      "formulario_nativo": 0,
      "lp": { "visitas": 0, "cliques_botao": 0, "formularios": 0 }
    }
  },
  "vendas_por_plataforma": {
    "meta": { "abordagem": 0, "qualificacao": 0, "desqualificado": 0, "reuniao": 0, "proposta": 0, "valor_propostas": 0, "fechado": 0, "perda_recuperavel": 0, "perda_definitiva": 0 },
    "google": { "abordagem": 0, "qualificacao": 0, "desqualificado": 0, "reuniao": 0, "proposta": 0, "valor_propostas": 0, "fechado": 0, "perda_recuperavel": 0, "perda_definitiva": 0 }
  },
  "crm": {
    "etapas": [
      { "id": "lead-entrou", "nome": "Lead Entrou", "etapa_do_funil": "lead-entrou", "leads": 0 },
      { "id": "qualificacao", "nome": "Qualificação", "etapa_do_funil": "qualificacao", "leads": 0 },
      { "id": "orcamento-fotos", "nome": "Orçamento Fotos", "etapa_do_funil": "qualificacao", "leads": 0 },
      { "id": "visita-tecnica", "nome": "Visita técnica", "etapa_do_funil": "reuniao", "leads": 0 },
      { "id": "proposta", "nome": "Proposta", "etapa_do_funil": "proposta", "leads": 0 },
      { "id": "ganhou", "nome": "Ganhou", "etapa_do_funil": "fechado", "leads": 0 },
      { "id": "perda-recuperavel", "nome": "Perda recuperável", "etapa_do_funil": "perdaRecuperavel", "leads": 0 },
      { "id": "desqualificado", "nome": "Lead desqualificado", "etapa_do_funil": "desqualificado", "leads": 0 }
    ],
    "leads": []
  },
  "origens": [
    { "id": "formulario", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "conecta", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "instagram", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "google", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "whatsapp", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "facebook", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "site", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 },
    { "id": "email", "conectado": false, "leads": 0, "reunioes": 0, "propostas": 0, "valor_propostas": 0, "contratos": 0, "receita": 0 }
  ]
}'::jsonb
from clientes where slug = 'alianca-pisos'
on conflict (cliente_id) do nothing;

-- =========================================================================
-- PRIMEIROS ACESSOS (rodar após criar Tereza e João em Authentication > Users)
-- Troque os UUIDs pelos user_id gerados no Supabase Auth e remova os comentários:
-- =========================================================================
-- insert into acessos (user_id, cliente_id, nome, email, cargo, perfil, trocar_senha, ativo) values
--   ('UUID-DA-TEREZA', null, 'Tereza Macedo', 'tereza@condoperformance.com.br', 'Diretora estratégica', 'master', false, true),
--   ('UUID-DO-JOAO',   null, 'João',          'joao@condoperformance.com.br',   'Desenvolvedor',        'dev',    false, true)
-- on conflict (user_id) do nothing;
