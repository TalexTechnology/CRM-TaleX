const htmlEntities = {
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;',
};

function escapeHtml(text) {
  return text.replace(/[&<>"']/g, (character) => htmlEntities[character]);
}

function formatParagraph(text) {
  return escapeHtml(text).replace(/\r?\n/g, '<br>');
}

function renderEmailHtml(subject, body) {
  const paragraphs = body.trim().split(/\r?\n[ \t]*\r?\n(?:[ \t]*\r?\n)*/);
  const greeting = /^hola\b/i.test(paragraphs[0]) ? paragraphs.shift() : null;
  const title = '<h1 style="margin:0 0 20px;font:700 26px/1.25 Arial,sans-serif;color:#16202b;overflow-wrap:anywhere">'
    + escapeHtml(subject) + '</h1>';
  const content = paragraphs.map((paragraph) => {
    const date = /^Reunión prevista: ([^\r\n]+)$/.exec(paragraph);
    const signature = /^Gracias,\r?\n([^\r\n]+)$/.exec(paragraph);
    if (date) {
      return '<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="margin-top:18px">'
        + '<tr><td bgcolor="#dce9ec" style="padding:12px 16px;border-radius:6px;color:#0f4c5c">'
        + '<span style="font-size:13px">Reunión prevista</span><br><strong>' + escapeHtml(date[1])
        + '</strong></td></tr></table>';
    }
    if (signature) {
      return '<p style="margin:24px 0 0;padding-top:16px;border-top:1px solid #d3dae1;color:#16202b">Gracias,<br><strong>'
        + escapeHtml(signature[1]) + '</strong></p>';
    }
    return '<p style="margin:18px 0 0">' + formatParagraph(paragraph) + '</p>';
  }).join('');

  return `<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
</head>
<body style="margin:0;background:#e9edf1">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" bgcolor="#e9edf1">
    <tr><td align="center" style="padding:24px 12px">
      <table role="presentation" width="100%" cellspacing="0" cellpadding="0"
             style="max-width:560px;background:#fbfcfd;border:1px solid #d3dae1;border-radius:10px">
        <tr><td align="left" style="padding:16px 24px;border-bottom:1px solid #d3dae1;border-top:4px solid #0f4c5c;border-radius:10px 10px 0 0;font:700 20px/1 Arial,sans-serif;color:#16202b">
          Tale<span style="color:#0f4c5c">X</span>
        </td></tr>
        <tr><td align="left" style="padding:24px 24px 28px;font:16px/1.55 Arial,sans-serif;color:#16202b;overflow-wrap:anywhere">
          ${title}
          ${greeting ? '<p style="margin:0">' + formatParagraph(greeting) + '</p>' : ''}
          ${content}
        </td></tr>
      </table>
    </td></tr>
  </table>
</body>
</html>`;
}

module.exports = { renderEmailHtml };
