/* Condo NEXO: eventos da landing page
   Colar antes do </body> da LP do cliente.
   Troque CLIENTE e WEBHOOK pelos valores reais.
   Os links dos anúncios precisam ter utm_source=meta ou utm_source=google:
   é assim que o painel separa a LP da Meta e a LP do Google.
   O mesmo snippet serve nos anúncios e perfis dos clientes no Condo Conecta,
   com utm_source=condoconecta. */
(function () {
  var CLIENTE = 'alianca-pisos';
  var WEBHOOK = 'https://n8n.condoperformance.com.br/webhook/nexo-lp';

  function utm() {
    var p = new URLSearchParams(location.search), o = {};
    ['utm_source', 'utm_medium', 'utm_campaign', 'utm_content'].forEach(function (k) {
      var v = p.get(k);
      if (!v) { try { v = sessionStorage.getItem(k); } catch (e) { } }
      if (v) o[k] = v;
    });
    if (!o.utm_source) {
      var fb = p.get('fbclid'), gl = p.get('gclid');
      try { if (!fb) fb = sessionStorage.getItem('fbclid'); if (!gl) gl = sessionStorage.getItem('gclid'); } catch (e) { }
      if (fb) o.utm_source = 'meta';
      else if (gl) o.utm_source = 'google';
    }
    return o;
  }
  function enviar(evento) {
    try {
      fetch(WEBHOOK, {
        method: 'POST', keepalive: true,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ cliente: CLIENTE, evento: evento, utm: utm(), em: new Date().toISOString() })
      });
    } catch (e) { }
  }

  // 1. visita
  enviar('visita');

  // 2. clique nos botões de CTA que levam ao formulário (marque esses botões com data-nexo="cta")
  document.addEventListener('click', function (e) {
    var b = e.target.closest('[data-nexo="cta"]');
    if (b) enviar('clique_botao');
  });

  // 3. formulário enviado: chame window.nexoFormulario() no envio final do formulário
  window.nexoFormulario = function () { enviar('formulario'); };
})();
