const assert = require('node:assert/strict');
const { test } = require('node:test');
const { renderEmailHtml } = require('./email_html');

test('Muestra el saludo, la reunión y la firma sin interpretar HTML del contenido', () => {
  const html = renderEmailHtml(
    'Reunión no asistida: ¿reagendamos?',
    'Hola María & Luis,\n\nVi que no pudiste asistir.\n\n'
      + 'Reunión prevista: Jue 3 de dic a las 18:00\n\n'
      + 'Responde a este correo.\n\nGracias,\nGabriel <TaleX>',
  );
  assert.match(html, /Hola María &amp; Luis,/);
  assert.match(html, /<h1[^>]*>Reunión no asistida: ¿reagendamos\?<\/h1>/);
  assert.match(html, /Reunión prevista<\/span><br><strong>Jue 3 de dic a las 18:00<\/strong>/);
  assert.match(html, /Gracias,<br><strong>Gabriel &lt;TaleX&gt;<\/strong>/);
  assert.doesNotMatch(html, /<TaleX>/);
});

test('Conserva los saltos del cuerpo personalizado y omite el bloque de fecha sin una reunión', () => {
  const html = renderEmailHtml(
    '¿Retomamos la conversación?',
    'Hola María,\n\n¿Te queda bien el jueves?\nYo puedo por la tarde.\n\nGracias,\nGabriel',
  );
  assert.match(html, /¿Te queda bien el jueves\?<br>Yo puedo por la tarde\./);
  assert.doesNotMatch(html, /Reunión prevista/);
});
