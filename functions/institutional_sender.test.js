const assert = require('node:assert/strict');
const { test } = require('node:test');
const nodemailer = require('nodemailer');
const { getAuth } = require('firebase-admin/auth');
const { sendOpportunityCreatorEmail } = require('./index');

test('Envía y firma como quien creó la oportunidad, aunque otra persona ejecute la regla', async (t) => {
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
  const createdAt = '2026-12-09T18:00:00Z';
  let creatorId = 'ana';
  let activityAt = createdAt;
  let creatorVerified = true;
  t.mock.method(getAuth(), 'getUser', async (uid) => ({
    uid,
    email: uid + '@example.com',
    emailVerified: creatorVerified,
    displayName: uid === 'ana' ? 'Ana' : 'Pablo',
  }));
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    assert.equal(options.headers['X-Firebase-Auth-Token'], 'test-token');
    assert.deepEqual(JSON.parse(options.body).variables, { workspaceId, id: opportunityId });
    return new Response(JSON.stringify({
      data: { opportunities: [{
        createdAt,
        contact: { email: to },
        creation: [{ at: activityAt, author: { id: creatorId } }],
      }] },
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
    auth: { token: { email: 'persona-que-mueve@example.com', email_verified: true } },
    rawRequest: { get: () => 'Bearer test-token' },
    data: {
      workspaceId, opportunityId, to, senderTemplateVersion: 1,
      subject: 'Seguimiento de {{remitente}}', body: 'Hola\n\nGracias,\n{{remitente}}',
      replyTo: 'other@example.com',
    },
  };
  await assert.rejects(sendOpportunityCreatorEmail.run({
    ...request,
    data: { ...request.data, to: 'other@example.com' },
  }), { code: 'permission-denied' });
  await assert.rejects(sendOpportunityCreatorEmail.run({
    ...request,
    auth: { token: { email: 'seller@other.example', email_verified: true } },
  }), { code: 'permission-denied' });
  assert.equal(delivered.length, 0);
  assert.deepEqual(await sendOpportunityCreatorEmail.run(request), { accepted: true });
  assert.deepEqual(delivered[0].from, { name: 'Ana · TaleX', address: 'ana@example.com' });
  assert.equal(delivered[0].replyTo, 'ana@example.com');
  assert.equal(delivered[0].to, to);
  assert.equal(delivered[0].subject, 'Seguimiento de Ana');
  assert.equal(delivered[0].text, 'Hola\n\nGracias,\nAna');
  const [logo] = delivered[0].attachments;
  assert.ok(delivered[0].html.includes(`src="cid:${logo.cid}" alt="TaleX"`));
  creatorId = 'pablo';
  assert.deepEqual(await sendOpportunityCreatorEmail.run(request), { accepted: true });
  assert.equal(delivered[1].from.address, 'pablo@example.com');
  creatorVerified = false;
  await assert.rejects(sendOpportunityCreatorEmail.run(request), { code: 'failed-precondition' });
  creatorVerified = true;
  activityAt = '2026-12-09T19:00:00Z';
  await assert.rejects(sendOpportunityCreatorEmail.run(request), { code: 'failed-precondition' });
  assert.equal(delivered.length, 2);
});
