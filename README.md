# Condo NEXO · Aliança Pisos e Serviços Prediais

Versão personalizada do Condo NEXO para a Aliança Pisos, feita a partir do modelo base de 13/11/2026.
O passo a passo completo está no guia `Condo-NEXO-guia-para-colocar-no-ar.pdf` (nesta pasta). Aqui ficam só os dados e as diferenças da Aliança.

Prévia publicada: https://claude.ai/artifact/PzepBqrGLZSr9XZh6moVRu

## Pastas

| Pasta | O que tem |
|---|---|
| `app/index.html` | Painel com Supabase Auth, troca de senha no 1º acesso, seletor de clientes e persistência |
| `app/config.js` | Configuração do projeto Supabase (`URL` e `anon key`) e webhooks do n8n |
| `supabase/schema.sql` | Tabelas (`clientes`, `acessos`, `painel_dados`, `config_cliente`, `lp_eventos`, `envios`), RPC e regras RLS |
| `supabase/cliente-alianca-pisos.sql` | Cadastro da Aliança, mapa de etapas, regras da IA e registro inicial zerado (rodar depois do schema) |
| `n8n/fluxos.md` | Mesmos fluxos do modelo base |
| `lp/eventos-lp.js` | Snippet da LP já com `CLIENTE = 'alianca-pisos'` |
| `docs/contrato-de-dados.json` | JSON padronizado em `snake_case` no formato da Aliança (etapas dela, tudo zerado) |

## Dados da Aliança

| Item | Valor |
|---|---|
| Cliente | Aliança Pisos e Serviços Prediais |
| Dona | Quézia Nascimento, comercial@aliancapisosepoxi.com |
| WhatsApp para o resumo | (21) 98507-6861 (confirmar) |
| Campanha | Meta Ads, campanha 1 (3 vídeos de garagem), iniciada em 12/11/2026 (confirmar) |
| Verba | R$ 1.200 por mês, até 15/04/2027 |
| Região | Rio, Niterói e São Gonçalo |
| Captação | Landing page (sem formulário nativo da Meta) |
| Google Ads | Desligado. O seletor Meta, Google e Consolidado aparece mesmo assim, com o Google zerado |
| Conta de anúncios | Aliança Pisos \| Meta Ads, ID 3443403595840275 |
| BM | Aliança Pisos e Serviços Prediais, ID 1911592146948769 |
| Pixel | Aliança Pisos \| Pixel, ID 1507631767938393 |
| LP | lp.aliancapisosepoxi.com.br |
| Site | www.aliancapisosepoxi.com.br |
| CRM | crm.condoperformance.com.br, equipe "ALIANÇA PISOS SERVIÇOS PREDIAIS" (empresa ID 9, equipe ID 16, etapa "Lead Entrou" ID 58) |

## Etapas do CRM da Aliança e o funil padrão

O menu CRM do painel mostra as etapas exatamente como estão no CRM dela. O Funil de Vendas usa o funil padrão, com este mapa:

| Etapa no CRM | Conta no funil padrão como |
|---|---|
| Lead Entrou | Lead entrou |
| Qualificação | Qualificação |
| Orçamento Fotos | Qualificação |
| Visita técnica | Reunião |
| Proposta | Proposta |
| Ganhou | Contrato fechado |
| Perda recuperável | Perda recuperável |
| Lead desqualificado | Lead desqualificado |

O CRM da Aliança não tem as etapas "Abordagem inicial" e "Perda definitiva". No Funil de Vendas, esses dois cards ficam em zero. Sugestão: criar o motivo ou a etapa "Perda definitiva" no CRM dela.

## O que conectar (nesta ordem)

1. Meta Ads da conta 3443403595840275 (fluxo 1)
2. LP: colar `lp/eventos-lp.js` em lp.aliancapisosepoxi.com.br, com os botões de CTA marcados com `data-nexo="cta"`, e conferir `utm_source=meta` nos links dos anúncios (fluxo 3)
3. CRM: equipe da Aliança no crm.condoperformance.com.br, com plataforma e ponto de contato obrigatórios (fluxo 4)
4. Resumo semanal do Agente Condo NEXO para a Quézia (fluxo 6)
5. Fase 2: Condo Conecta, e-mail marketing (Mautic) e demais pontos de contato

## Personalizações no painel

- Linha do topo: CONDO NEXO • Aliança Pisos e Serviços Prediais, com o selo "Aguardando dados" até a primeira conexão
- Roteiro de Insights escrito para as etapas da Aliança (garagem, trincas, vagas PCD e vagas especiais, obra por setores, conselho e assembleia)
- Regra da amostra técnica nas mensagens e na IA: só com as três condições juntas (metragem acima de 1.000 m², orçamento pré-aprovado e a única dúvida ser o acabamento final)
- Linguagem: "condômino", nunca "morador"; "condomínio", nunca "prédio"
- Equipe: Tereza (master), João (desenvolvedor), Quézia (dona, aguardando o primeiro acesso)
