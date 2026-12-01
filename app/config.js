/* ============================================================
   Condo NEXO · Configuração de Produção
   Preencha com as URLs do seu projeto Supabase e dos webhooks do n8n.
   IMPORTANTE: use SOMENTE a chave "anon" (pública) do Supabase aqui.
   A chave "service_role" e os tokens de Meta/CRM/IA/WhatsApp ficam SÓ no n8n.

   Enquanto SUPABASE_URL e SUPABASE_ANON_KEY ficarem vazios, o painel abre
   em Modo Prévia Local (sem exigir login) para testes rápidos no navegador.
   ============================================================ */
window.NEXO_CONFIG = {
  SUPABASE_URL: 'https://daxebgbgzmimtiwidvaj.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_khNQpZNUqYxmgpok9DAawg_cDxKxqCG',  // cole aqui a "Publishable key" (sb_publishable_...) de Settings > API Keys

  // Webhooks do n8n (todos devem validar o header Authorization: Bearer <jwt_supabase>)
  N8N_WEBHOOK_IA: '',     // POST { tipo, cliente_id, etapa, pergunta } -> JSON ou { text }
  N8N_WEBHOOK_RESUMO: '', // POST { cliente_id, whatsapp } -> { ok: true }
  N8N_WEBHOOK_EQUIPE: 'https://n8n.condoperformance.com.br/webhook/nexo-equipe'  // POST { acao: 'criar'|'resetar'|'remover', cliente_id, ... } -> { ok, senha_provisoria?, acesso? }
};

