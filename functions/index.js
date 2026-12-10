const { defineJsonSecret } = require('firebase-functions/params');
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const nodemailer = require('nodemailer');
const { renderEmailHtml } = require('./email_html');

const smtp = defineJsonSecret('AUTOMATION_SERVICE_SMTP');
const uuid = /^(?:[0-9a-f]{32}|[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12})$/i;
const emailAddress = /^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$/;

function isEmail(value) {
  return typeof value === 'string' &&
    value.length <= 254 &&
    value === value.trim() &&
    emailAddress.test(value);
}

async function verifyOpportunityRecipient(request, workspaceId, opportunityId, to) {
  const connector = process.env.AUTOMATION_CRM_CONNECTOR;
  const appId = process.env.AUTOMATION_CRM_APP_ID;
  const authorization = request.rawRequest?.get('authorization');
  const token = /^Bearer (\S+)$/i.exec(authorization ?? '')?.[1];
  if (!token) {
    throw new HttpsError('permission-denied', 'Inicia sesión con un correo verificado.');
  }
  if (!connector || !appId) {
    throw new HttpsError('failed-precondition', 'La conexión con el CRM está incompleta.');
  }

  let data;
  try {
    const response = await fetch(`https://firebasedataconnect.googleapis.com/v1/${connector}:executeQuery`, {
      method: 'POST',
      redirect: 'error',
      signal: AbortSignal.timeout(5000),
      headers: {
        'Content-Type': 'application/json',
        'X-Firebase-Auth-Token': token,
        'X-Firebase-GMPID': appId,
      },
      body: JSON.stringify({
        name: connector,
        operationName: 'GetOpportunity',
        variables: { workspaceId, id: opportunityId },
      }),
    });
    if (response.ok) data = await response.json();
  } catch {
    throw new HttpsError('unavailable', 'El CRM no pudo comprobar el destinatario.');
  }
  const email = data?.data?.opportunities?.[0]?.contact?.email?.trim();
  if (!email || email !== to) {
    throw new HttpsError('permission-denied', 'El correo no coincide con una oportunidad a la que tienes acceso.');
  }
}

exports.sendAutomationEmail = onCall(
  { region: 'us-central1', secrets: [smtp], timeoutSeconds: 30, maxInstances: 2 },
  async (request) => {
    const identity = request.auth?.token;
    if (!identity?.email_verified || !isEmail(identity.email)) {
      throw new HttpsError('permission-denied', 'Inicia sesión con un correo verificado.');
    }

    const from = identity.email;
    const { workspaceId, opportunityId, to, subject, body } = request.data ?? {};
    if (typeof workspaceId !== 'string' || !uuid.test(workspaceId) ||
        typeof opportunityId !== 'string' || !uuid.test(opportunityId)) {
      throw new HttpsError('invalid-argument', 'El identificador de la oportunidad o del espacio de trabajo no es válido.');
    }
    if (
      !isEmail(to) ||
      typeof subject !== 'string' || !subject.trim() ||
      subject.length > 200 || /[\r\n]/.test(subject) ||
      typeof body !== 'string' || !body.trim() || body.length > 10000
    ) {
      throw new HttpsError('invalid-argument', 'Revisa el destinatario, el asunto y el mensaje.');
    }

    const config = smtp.value();
    const host = config?.host ?? process.env.AUTOMATION_SMTP_HOST;
    const port = Number(config?.port ?? process.env.AUTOMATION_SMTP_PORT ?? 465);
    const smtpUser = config?.user;
    const password = config?.password;
    const senderDomain = config?.senderDomain;
    if (typeof smtpUser !== 'string' || !smtpUser || typeof password !== 'string' || !password ||
        typeof senderDomain !== 'string' || !senderDomain) {
      throw new HttpsError('failed-precondition', 'El servicio de envío del dominio todavía no está configurado.');
    }
    if (from.split('@')[1].toLowerCase() !== senderDomain.toLowerCase()) {
      throw new HttpsError('permission-denied', 'El dominio de tu correo aún no está autorizado para enviar.');
    }
    await verifyOpportunityRecipient(request, workspaceId, opportunityId, to);
    const name = typeof identity.name === 'string' ? identity.name.trim() : '';
    if (typeof host !== 'string' || !host || ![465, 587].includes(port)) {
      throw new HttpsError('failed-precondition', 'La configuración SMTP del CRM está incompleta.');
    }

    const transport = nodemailer.createTransport({
      host,
      port,
      secure: port === 465,
      requireTLS: true,
      auth: { user: smtpUser, pass: password },
      connectionTimeout: 8000,
      greetingTimeout: 8000,
      socketTimeout: 15000,
    });

    let result;
    try {
      result = await transport.sendMail({
        from: { name: name ? `${name} · TaleX` : 'TaleX', address: from },
        replyTo: from,
        to,
        subject,
        text: body,
        html: renderEmailHtml(subject, body),
      });
    } catch {
      throw new HttpsError('unavailable', 'El servidor SMTP no confirmó el envío.');
    }
    if (result.accepted.length !== 1) {
      throw new HttpsError('unavailable', 'El servidor SMTP no aceptó el destinatario.');
    }
    return { accepted: true };
  },
);
