const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { defineJsonSecret } = require('firebase-functions/params');
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const nodemailer = require('nodemailer');
const { join } = require('node:path');
const { logoCid, renderEmailHtml } = require('./email_html');

const app = initializeApp();
const smtp = defineJsonSecret('AUTOMATION_SERVICE_SMTP');
const uuid = /^(?:[0-9a-f]{32}|[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12})$/i;
const emailAddress = /^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$/;

function isEmail(value) {
  return typeof value === 'string' &&
    value.length <= 254 &&
    value === value.trim() &&
    emailAddress.test(value);
}

async function getOpportunityCreator(request, workspaceId, opportunityId, to) {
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
  const opportunity = data?.data?.opportunities?.[0];
  const email = opportunity?.contact?.email?.trim();
  if (!email || email !== to) {
    throw new HttpsError('permission-denied', 'El correo no coincide con una oportunidad a la que tienes acceso.');
  }
  const creation = opportunity.creation?.[0];
  if (!creation?.author?.id || creation.at !== opportunity.createdAt) {
    throw new HttpsError('failed-precondition', 'No se pudo identificar a quien creó la oportunidad.');
  }
  return creation.author.id;
}

exports.sendOpportunityCreatorEmail = onCall(
  { region: 'us-central1', secrets: [smtp], timeoutSeconds: 30, maxInstances: 2 },
  async (request) => {
    const identity = request.auth?.token;
    if (!identity?.email_verified || !isEmail(identity.email)) {
      throw new HttpsError('permission-denied', 'Inicia sesión con un correo verificado.');
    }

    const { workspaceId, opportunityId, to, subject, body, senderTemplateVersion } = request.data ?? {};
    if (senderTemplateVersion !== 1) {
      throw new HttpsError('failed-precondition', 'Actualiza el CRM para usar el remitente de la oportunidad.');
    }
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
    if (identity.email.split('@')[1].toLowerCase() !== senderDomain.toLowerCase()) {
      throw new HttpsError('permission-denied', 'El dominio de tu correo aún no está autorizado para ejecutar este envío.');
    }
    const creatorId = await getOpportunityCreator(request, workspaceId, opportunityId, to);
    let creator;
    try {
      creator = await getAuth(app).getUser(creatorId);
    } catch (error) {
      if (error.code !== 'auth/user-not-found') {
        throw new HttpsError('unavailable', 'El CRM no pudo comprobar la cuenta de quien creó la oportunidad.');
      }
    }
    if (!creator || creator.disabled || !creator.emailVerified || !isEmail(creator.email) ||
        creator.email.split('@')[1].toLowerCase() !== senderDomain.toLowerCase()) {
      throw new HttpsError('failed-precondition', 'Quien creó la oportunidad debe tener un correo corporativo verificado.');
    }
    const from = creator.email;
    const name = creator.displayName?.replace(/[\r\n]+/g, ' ').trim() || from;
    const resolvedSubject = subject.replace(/\{\{\s*remitente\s*\}\}/g, () => name);
    const resolvedBody = body.replace(/\{\{\s*remitente\s*\}\}/g, () => name);
    if (resolvedSubject.length > 200 || resolvedBody.length > 10000) {
      throw new HttpsError('invalid-argument', 'El asunto o el mensaje supera el límite después de incluir al remitente.');
    }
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
        from: { name: `${name} · TaleX`, address: from },
        replyTo: from,
        to,
        subject: resolvedSubject,
        text: resolvedBody,
        html: renderEmailHtml(resolvedSubject, resolvedBody),
        attachments: [{
          filename: 'talex-logo.png',
          path: join(__dirname, 'assets', 'talex-email-logo.png'),
          cid: logoCid,
        }],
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
