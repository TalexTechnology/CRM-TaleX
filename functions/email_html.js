const logoCid = 'talex-logo@crm';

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
  const title = '<h1 style="margin:0 0 24px;font:700 28px/1.2 Arial,sans-serif;color:#16202b;overflow-wrap:anywhere">'
    + escapeHtml(subject) + '</h1>';
  const content = paragraphs.map((paragraph) => {
    const date = /^Reunión prevista: ([^\r\n]+)$/.exec(paragraph);
    const signature = /^Gracias,\r?\n([^\r\n]+)$/.exec(paragraph);
    if (date) {
      return '<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="margin-top:20px">'
        + '<tr><td bgcolor="#eef6ff" style="padding:14px 16px;border-left:4px solid #438df5;border-radius:0 8px 8px 0;color:#16202b">'
        + '<span style="font-size:13px;font-weight:700;color:#24558c">Reunión prevista</span><br><strong>' + escapeHtml(date[1])
        + '</strong></td></tr></table>';
    }
    if (signature) {
      return '<p style="margin:28px 0 0;padding-top:18px;border-top:1px solid #dce5ef;color:#16202b">Gracias,<br><strong>'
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
<body style="margin:0;background:#eef2f7">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" bgcolor="#eef2f7">
    <tr><td align="center" style="padding:32px 12px">
      <table role="presentation" width="100%" cellspacing="0" cellpadding="0" bgcolor="#ffffff"
             style="max-width:560px;border:1px solid #dce5ef;border-radius:16px">
        <tr><td align="left" bgcolor="#16202b" style="padding:24px;border-radius:15px 15px 0 0">
          <img src="cid:${logoCid}" alt="TaleX" width="168" height="53"
               style="display:block;width:168px;height:53px;border:0;color:#ffffff;font:bold 20px Arial,sans-serif">
        </td></tr>
        <tr><td>
          <table role="presentation" width="100%" cellspacing="0" cellpadding="0">
            <tr>
              <td width="76%" height="4" bgcolor="#438df5" style="font-size:0;line-height:4px">&nbsp;</td>
              <td width="24%" height="4" bgcolor="#d0f78c" style="font-size:0;line-height:4px">&nbsp;</td>
            </tr>
          </table>
        </td></tr>
        <tr><td align="left" style="padding:28px 24px 32px;font:16px/1.6 Arial,sans-serif;color:#394b5d;overflow-wrap:anywhere">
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

module.exports = { logoCid, renderEmailHtml };
