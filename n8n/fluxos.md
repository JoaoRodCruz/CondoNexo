# Fluxos do n8n para o Condo NEXO

Todos os fluxos terminam gravando em `painel_dados.dados` (JSON do cliente) ou em `envios`.
Use a chave de serviço do Supabase só aqui no n8n. Nunca no navegador.
Formato do JSON: `docs/contrato-de-dados.json`.
CRM da Condo: crm.condoperformance.com.br (um funil por cliente).

Fase 1: Meta Ads, Google Ads (quando o cliente tiver), LP e CRM.
Fase 2: Condo Conecta e os demais pontos de contato (Instagram, Facebook, Perfil no Google, site, WhatsApp direto, e-mail marketing).

## 1. Meta Ads para o painel (a cada 1 hora)
- Para cada cliente ativo em `clientes` com `config_cliente.canais.meta.ativo = true`.
- Conta de anúncios em `clientes.meta_conta_anuncios`.
- API de Marketing da Meta (Insights da campanha, nível campanha, somando todos os anúncios):
  `impressions`, `reach`, `inline_link_clicks`, `spend`, `actions` (lead do formulário nativo).
- Respeitar `config_cliente.metricas`.
- Gravar em `dados.plataformas.meta`: `inicio`, `verba`, `valor_usado`, `impressoes`, `alcance`, `cliques`, `formulario_nativo`.
- Se `captacao = 'lp'`, `formulario_nativo` fica 0.

## 2. Google Ads para o painel (a cada 1 hora)
- Só para clientes com `config_cliente.canais.google.ativo = true`. O seletor Meta, Google e Consolidado aparece sempre no painel; sem Google, a aba fica zerada.
- Cliente em `clientes.google_ads_cliente`, acessado pela MCC da Condo.
- API do Google Ads (GAQL, nível campanha): `metrics.impressions`, `metrics.clicks`, `metrics.cost_micros` (dividir por 1.000.000).
- Formulário do Google (extensão de formulário de lead), quando houver: leads do formulário.
- O Google não informa pessoas únicas: não gravar `alcance` para o Google.
- Gravar em `dados.plataformas.google`.
- Precisa de developer token aprovado pelo Google.

## 3. LP para o painel (webhook, na hora)
- A LP chama o webhook com `{cliente, evento, utm}`; evento = `visita` | `clique_botao` | `formulario`.
- `utm_source` diz de qual plataforma veio o visitante (`meta` ou `google`). Somar em `dados.plataformas.<plataforma>.lp`.
- Gravar cada evento numa tabela de eventos e somar dali (não reescrever o JSON a cada visita, para não perder contagem com acessos ao mesmo tempo).
- Snippet pronto em `lp/eventos-lp.js`.

## 4. CRM para o painel (a cada 15 minutos)
- CRM da Condo (crm.condoperformance.com.br), pela API do CRM (JSON-RPC / XML-RPC).
- Ler as oportunidades (`crm.lead`) filtrando por `clientes.crm_empresa_id` e `clientes.crm_equipe_id`.
- Incluir as oportunidades perdidas (no CRM, perder arquiva: buscar também `active = false`).
- Para cada lead: condomínio, síndico, etapa, data de entrada, plataforma, ponto de contato, valor esperado.
- Plataforma e ponto de contato vêm dos campos de UTM do lead (Origem = plataforma, Meio = ponto de contato). Regra da casa: nenhum lead sem os dois.
- Contar leads por etapa usando `config_cliente.mapa_etapas` (nome da etapa no CRM -> etapa do funil padrão).
- Funil de Vendas, separado por plataforma (`dados.vendas_por_plataforma.meta` e `.google`):
  abordagem, qualificacao, desqualificado, reuniao, proposta, valor_propostas, fechado, perda_recuperavel, perda_definitiva.
- Perdas: o motivo de perda no CRM define o tipo. Criar dois motivos: "Perda recuperável" e "Perda definitiva".
- CRM do painel (espelho, só leitura): mostra as etapas do funil do cliente como estão no CRM.
- Somar valor das propostas e dos contratos ganhos, por origem. Gravar em `dados.crm` e `dados.origens`.

## 5. Alerta de lead parado (na hora)
- Quando um lead entra no CRM, esperar 15 minutos.
- Se ainda estiver em "Lead entrou", mandar WhatsApp para o comercial do cliente.
- Respeitar o horário comercial do cliente (não mandar de madrugada).
- Registrar em `envios` (tipo `alerta_lead`).

## 6. Resumo semanal no WhatsApp (Agente Condo NEXO)
- Dia e hora de `config_cliente.resumo` (padrão: segunda, 9h).
- Montar o texto igual a `montarResumo()` do `app/index.html`. A mensagem abre com "Bom dia, {nome}! Sou o Agente Condo NEXO...".
- Enviar pela API de WhatsApp escolhida (Evolution API ou WhatsApp Cloud API). Nome e foto do remetente: Agente Condo NEXO.
- Registrar em `envios` (tipo `resumo_whatsapp`).
- Webhook extra para o botão "Enviar agora" do painel (checar se quem chamou é master/dev).

## 7. Gestor comercial com IA (segunda, 8h, e sob demanda)
- Montar o contexto no próprio n8n, a partir do JSON do cliente e de `config_cliente.roteiro` (mesmo conteúdo de `iaContexto()`).
- Chamar a API do Claude ou da OpenAI. Pedir resposta em JSON (formatos em `iaRodar()`).
- Gravar a análise em `envios` (tipo `analise_ia`) para aparecer em Insights.
- Webhook sob demanda para os botões de IA do painel (só master/dev).

## 8. Condo Conecta para o CRM e o painel (fase 2, na hora)
O Condo Conecta (condoconecta.com) é o hub de fornecedores da Condo, feito em HTML e hospedado no Cloudflare. Cada cliente tem anúncio e perfil lá. A Condo leva síndicos até o hub; o síndico chama o cliente por ali.
- Em cada anúncio e perfil de cliente no Condo Conecta, os botões e o formulário levam `utm_source=condoconecta` e o identificador do cliente (`clientes.conecta_slug`).
- Formulário do Condo Conecta: envia para um webhook do n8n com `{cliente, nome, condominio, telefone, utm}`.
- O n8n cria a oportunidade no CRM do cliente (crm.condoperformance.com.br), no funil dele, com Origem = condoconecta e Meio = anúncio, perfil, WhatsApp ou formulário.
- Clique no WhatsApp do perfil: registrar como evento (`whatsapp_conecta`) e, quando a conversa virar lead, o comercial registra a origem Condo Conecta no CRM.
- Visitas ao perfil: usar o mesmo snippet `lp/eventos-lp.js` nas páginas do cliente no hub.
- O fluxo 4 (CRM para o painel) já soma esses leads no bloco Condo Conecta de Pontos de Contato e na Dash.

## 9. E-mail marketing (fase 2)
- Campanhas no Mautic (já no ar), ligadas pelo n8n.
- Todo e-mail leva para um link com formulário curto (poucas perguntas). O envio cai no CRM do cliente e no WhatsApp, com Origem = email.
- Puxar do Mautic: e-mails enviados e cliques no link. Formulários enviados vêm do webhook do formulário.
- Gravar no bloco E-mail marketing (`dados.origens`, id `email`).

## 10. Demais pontos de contato (fase 2, a cada 1 hora)
- Instagram, Facebook, Perfil no Google, site e WhatsApp direto, conforme os blocos de `config_cliente.pontos_contato`.
- Enquanto não estiverem conectados, ficam zerados no painel com a etiqueta "A conectar".

## Cálculos (no n8n, não na tela)
- CPL = valor usado ÷ leads gerados (por plataforma; no Consolidado, soma ÷ soma)
- CAC = valor usado ÷ contratos
- ROAS = receita ÷ valor usado
- % desqualificados = desqualificados ÷ leads que entraram
- % perda definitiva = perdas definitivas ÷ leads que entraram
- Leads sem primeiro contato = leads em "Lead entrou" há mais de 15 minutos
- `atualizado_em` = hora em que o fluxo gravou o JSON (aparece no topo do Funil)
- Selo do topo: "Ao vivo" quando há pelo menos uma origem conectada; senão "Aguardando dados"

## Credenciais (guardar só no n8n)
- Meta: token de acesso do sistema do BM-Condo Performance
- Google Ads: developer token, OAuth da MCC da Condo
- CRM: URL, banco, usuário e chave de API
- Supabase: URL do projeto + service_role key
- WhatsApp: token da API escolhida + número remetente
- Mautic: URL e credenciais de API
- IA: chave da API (Claude ou OpenAI)
