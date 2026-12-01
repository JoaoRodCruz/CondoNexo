# Contexto de Continuação · Condo NEXO

> Arquivo de passagem de bastão gerado em 01/12/2026 para continuar o trabalho em outro computador sem perder contexto.
> **Nota de segurança:** este arquivo não contém chaves secretas nem tokens.

---

## 1. Situação atual do projeto
- **Painel em produção:** `https://nexo.condoperformance.com.br`
- **Supabase:** `https://daxebgbgzmimtiwidvaj.supabase.co`
- **n8n:** `https://n8n.condoperformance.com.br` (webhooks `/webhook/nexo-equipe` e `/webhook/nexo-lp` ativos)
- **CRM (Odoo):** `https://crm.condoperformance.com.br` (banco `condo-odoo`, `uid = 2`)
- **Clientes atuais:**
  1. **Aliança Pisos e Serviços Prediais** (`slug: alianca-pisos`) — praticamente 100% funcional.
  2. **Ferreira Rodrigues** (`slug: ferreira-rodrigues`) — **em configuração agora** (foco atual).

---

## 2. Alterações já aplicadas localmente (aguardando deploy em produção)

### A) Perfil "Desenvolvedor" (`dev`) com acesso full igual ao "Master" (`master`)
- **`supabase/schema.sql`**: `eh_master()` e a política RLS `"condo edita acessos"` agora liberam igualmente `'master'` e `'dev'`.
- **`n8n/08-equipe-supabase-auth.json`**: validação de permissão aceita `['master', 'dev']`.
- **`app/index.html`**: removida regra `body.role-dev .only-master`, liberados todos os botões da aba Equipe para `dev`, matriz `AREAS` atualizada, `Master` incluído no select de perfis e botão "Voltar para Master/Desenvolvedor" dinâmico.
- **`supabase/cliente-modelo.sql`**: comentários atualizados.

### B) Criação e edição de usuários multi-ambiente direto na aba Equipe
- **`supabase/schema.sql`**:
  - Novas colunas em `acessos`: `login` (índice único case-insensitive), `ver_todos_clientes` (`boolean`), `clientes_ids` (`uuid[]`), com migração idempotente dos registros existentes.
  - Função RLS `pode_ver_cliente(cid uuid)` aplicada em `clientes`, `painel_dados`, `config_cliente`, `lp_eventos` e `envios`.
  - RPC `resolver_login_email(p_login text)` (`anon, authenticated`) para permitir login por **login (usuário)** ou **e-mail**.
- **`n8n/08-equipe-supabase-auth.json`**:
  - Suporta ações `criar`, `editar`, `resetar`, `remover`.
  - Aceita `login`, `nome`, `email`, `cargo`, `perfil`, `senha` customizada (ou gera automática), `trocar_senha` (checkbox), `ver_todos_clientes`, `clientes_ids`.
  - Inclui bloqueio de autorremoção, tratamento amigável de erros e rollback no Supabase Auth se falhar o insert em `acessos`.
- **`app/index.html`**:
  - Formulário completo de criação (Nome, Login, E-mail, Cargo, Perfil, Senha inicial com botão Gerar, checkbox "Forçar troca de senha após o primeiro acesso" e seletor de ambientes: *Todos os ambientes (Tudo)* ou seleção múltipla por cliente).
  - Lista de usuários com filtro (*Todos os usuários* / *Apenas cliente ativo*), tags de ambientes, modal **Ambientes / Editar**, botão **Nova senha** para qualquer usuário e **Remover** (oculto na própria linha).
  - Tela de login aceita **Login ou e-mail**; seletor de clientes aparece para qualquer usuário (mesmo `dono`/`equipe`) com 2+ ambientes liberados.
  - Correção em `sincronizarOrigem()` / Dashboard / Resumo para manter `DADOS.leads` sincronizado.

### C) Blindagem do Fluxo `01` (Meta Ads) para múltiplos clientes
- **`n8n/01-meta-ads-para-painel.json`**:
  - Ativado `fullResponse: true` e `neverError: true` em `Buscar Meta Ads Insights`.
  - `Montar JSON atualizado` convertido para `runOnceForAllItems` com isolamento de falha por cliente (se o token de um cliente falhar, pula só ele sem zerar o painel e continua salvando os outros).
  - Corrigido fallback quando `meta_tokens_por_slug` tiver placeholder `COLE_` e ignorado `act_0000000000000000`.

### Checklist de publicação pendente (quando quiser subir as alterações acima)
1. Rodar `supabase/schema.sql` no SQL Editor do Supabase (idempotente).
2. Reimportar `n8n/08-equipe-supabase-auth.json` no n8n e recolocar a `supabase_secret_key` no nó de configurações.
3. Publicar `app/index.html` em `nexo.condoperformance.com.br`.
4. (Opcional) Reimportar `n8n/01-meta-ads-para-painel.json` no n8n com `supabase_secret_key` e `meta_tokens_por_slug`.

---

## 3. Onde paramos exatamente — Onboarding da Ferreira Rodrigues

Estamos fazendo **por partes**: primeiro **Fluxo 01**, depois **Fluxo 03 (LP)** e **Fluxo 04 (CRM)**.

### Etapa atual: Fluxo `01` (Meta Ads)
- **Cenário confirmado pelo usuário:** cada cliente tem **token próprio** e **`act_...` próprio**.
- **O que já funcionou no teste:**
  - Chave do Supabase (`sb_secret_...`) corrigida e validada.
  - `Filtrar clientes com Meta ativa` retornou os **2 itens** (`item 0` = `alianca-pisos`, `item 1` = `ferreira-rodrigues`).
  - `item 0` (**Aliança Pisos**) passou com sucesso na Meta.
- **Bloqueio atual no `item 1` (Ferreira Rodrigues):**
  - Erro retornado pela Graph API: `(#200) Ad account owner has NOT grant ads_management or ads_read permission` (mesmo com `ads_read` e `ads_management` confirmados no Depurador de Token da Meta).
  - **Próximo passo imediato:**
    1. No Business Manager da Ferreira Rodrigues → **Configurações do Negócio → Usuários → Usuários do sistema → selecionar o System User → Atribuir ativos → Contas de anúncios** → vincular a conta `act_...` dela com permissão de **Ver desempenho** ou **Gerenciar conta de anúncios**.
    2. Conferir se o `act_id` da Ferreira Rodrigues no Supabase (`clientes.meta_conta_anuncios`) é realmente o ID da Conta de Anúncios (e não ID do BM/Pixel), testando:
       `https://graph.facebook.com/v21.0/me/adaccounts?fields=id,name,account_status&access_token=TOKEN_DA_FERREIRA`
    3. Rodar **Testar agora** no Fluxo `01` e confirmar que ambos os clientes gravam em `painel_dados`.

### Próxima etapa 1: Fluxo `03` (Landing Page da Ferreira Rodrigues)
- **n8n:** já 100% multi-cliente por `slug`; não precisa mexer no fluxo `03` nem adicionar chaves.
- **Landing page (`index.html` da Ferreira Rodrigues):**
  - Colar o snippet de `lp/eventos-lp.js` antes do `</body>` com `var CLIENTE = 'ferreira-rodrigues';` e `var WEBHOOK = 'https://n8n.condoperformance.com.br/webhook/nexo-lp';` (adicionando salvamento dos UTMs/`fbclid`/`gclid` em `sessionStorage` na entrada da página).
  - Marcar botões de CTA com `data-nexo="cta"`.
  - Chamar `if (window.nexoFormulario) window.nexoFormulario();` no envio com sucesso do formulário.
  - Garantir Pixel ID próprio da Ferreira Rodrigues e `?utm_source=meta` nos anúncios.

### Próxima etapa 2: Fluxo `04` (CRM Odoo da Ferreira Rodrigues)
- **n8n:** já 100% multi-cliente usando o mesmo Odoo (`crm.condoperformance.com.br`); não precisa de chave nova.
- **Supabase (`clientes` e `config_cliente`):** preencher `crm_empresa_id`, `crm_equipe_id`, `inicio_campanha` e `mapa_etapas` com os nomes exatos das etapas da equipe dela no Odoo.
- **Odoo:** confirmar que o usuário de API (`uid = 2`) tem a empresa da Ferreira Rodrigues liberada em multiempresa e que os leads registram `source_id` (Origem) e `medium_id` (Meio).

---

## 4. Pontos soltos guardados para tratar depois
1. **Segurança:** `odoo_api_key` está hardcoded em `n8n/04-crm-para-painel.json` (linha 72) — trocar por placeholder e rotacionar se versionar em Git.
2. **Limite de 1.000 eventos no Fluxo `03`:** `Range: 0-99999` esbarra no `max-rows` padrão (1.000) do PostgREST no Supabase; migrar agregação de `lp_eventos` para RPC SQL (`GROUP BY`) e checar `slug` inexistente no webhook.
3. **Webhooks e fluxos faltantes:** `N8N_WEBHOOK_IA` e `N8N_WEBHOOK_RESUMO` ainda vazios em `app/config.js`; faltam JSONs dos fluxos `02` (Google Ads), `05` (Alerta lead parado), `06` (Resumo WhatsApp), `07` (IA), `08-conecta` (Condo Conecta) e `09` (Mautic).
4. **Dashboard com Google Ads:** `renderDashboard()` no `app/index.html` ainda soma apenas Meta Ads.
5. **Concorrência em `painel_dados`:** fluxos `01`, `03` e `04` fazem read-modify-write do JSON completo (ideal usar merge parcial via RPC `jsonb` no futuro).
6. **UI sem ação:** busca no topo do Funil (`Buscar campanha, lead...`) e sino `.bell` sem eventos JS; resquício de fallback `window.claude` na IA.
7. **Reativação de usuário removido:** fluxo `08` bane no Auth e marca `ativo = false`; futuramente criar ação para reativar um e-mail já existente.
8. **Pendências Aliança Pisos:** confirmar WhatsApp da Quézia `(21) 98507-6861`, data de início (`12/11` vs `06/11`) e etapa/motivo `Perda definitiva` no CRM dela.

---

## 5. Como retomar em casa
Abra a pasta `CondoNexos` no Antigravity e envie:
> *"Leia `docs/CONTEXTO-CONTINUACAO.md` e vamos continuar de onde paramos no Fluxo 01 da Ferreira Rodrigues."*
