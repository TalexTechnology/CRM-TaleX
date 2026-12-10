const assert = require('node:assert/strict');
const { test } = require('node:test');
const nodemailer = require('nodemailer');
const { sendAutomationEmail } = require('./index');

test('Usa la credencial del dominio y envía desde el correo verificado de cada usuario', async (t) => {
  process.env.AUTOMATION_SERVICE_SMTP = JSON.stringify({
    user: 'service',
    senderDomain: 'example.com',
    password: 'test-only',
    host: 'smtp.example.com',
  });
  process.env.AUTOMATION_CRM_CONNECTOR = 'projects/test/locations/us-east4/services/test/connectors/crm';
  process.env.AUTOMATION_CRM_APP_ID = 'test-app';
  const to = 'contact@example.com';
  const workspaceId = '00000000-0000-0000-0000-000000000001';
  const opportunityId = '00000000000000000000000000000002';
  const delivered = [];
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    assert.equal(options.headers['X-Firebase-Auth-Token'], 'test-token');
    assert.deepEqual(JSON.parse(options.body).variables, { workspaceId, id: opportunityId });
    return new Response(JSON.stringify({
      data: { opportunities: [{ contact: { email: to } }] },
    }));
  });
  t.mock.method(nodemailer, 'createTransport', (options) => {
    assert.deepEqual(options.auth, { user: 'service', pass: 'test-only' });
    return {
      async sendMail(message) {
        delivered.push(message);
        return { accepted: [message.to] };
      },
    };
  });
  const request = {
    auth: { token: { email: 'seller@example.com', email_verified: true, name: 'Ana' } },
    rawRequest: { get: () => 'Bearer test-token' },
    data: { workspaceId, opportunityId, to, subject: 'Seguimiento', body: 'Hola', replyTo: 'other@example.com' },
  };
  await assert.rejects(sendAutomationEmail.run({
    ...request,
    data: { ...request.data, to: 'other@example.com' },
  }), { code: 'permission-denied' });
  await assert.rejects(sendAutomationEmail.run({
    ...request,
    auth: { token: { email: 'seller@other.example', email_verified: true } },
  }), { code: 'permission-denied' });
  assert.equal(delivered.length, 0);
  assert.deepEqual(await sendAutomationEmail.run(request), { accepted: true });
  assert.deepEqual(delivered[0].from, { name: 'Ana · TaleX', address: 'seller@example.com' });
  assert.equal(delivered[0].replyTo, 'seller@example.com');
  assert.equal(delivered[0].to, to);
  assert.deepEqual(await sendAutomationEmail.run({
    ...request,
    auth: { token: { email: 'other-seller@example.com', email_verified: true } },
  }), { accepted: true });
  assert.equal(delivered[1].from.address, 'other-seller@example.com');
});
