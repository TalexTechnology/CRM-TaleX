import 'package:crm_talex/core/events/domain_event.dart';
import 'package:crm_talex/features/automation/data/datasources/automation_local_datasource.dart';
import 'package:crm_talex/features/automation/data/repositories/automation_repository_impl.dart';
import 'package:crm_talex/features/automation/domain/entities/automation.dart';
import 'package:crm_talex/features/automation/domain/entities/automation_run.dart';
import 'package:crm_talex/features/automation/domain/entities/whatsapp_draft.dart';
import 'package:crm_talex/features/automation/domain/repositories/automation_repository.dart';
import 'package:crm_talex/features/automation/domain/services/automation_engine.dart';
import 'package:crm_talex/features/automation/domain/services/template_renderer.dart';
import 'package:crm_talex/features/automation/domain/usecases/automation_usecases.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/entities/contact.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/opportunity_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../fixtures/seed_data.dart';

class _SpyGateway implements MessagingGateway {
  final emails = <(String, String, String, String)>[];

  @override
  Future<void> sendEmail({
    required String opportunityId,
    required String from,
    required String to,
    required String subject,
    required String body,
  }) async => emails.add((from, to, subject, body));
}

void main() {
  late DomainEventBus bus;
  late OpportunityRepositoryImpl opps;
  late AutomationRunRepositoryImpl runs;
  late AutomationRepositoryImpl automations;
  late MoveOpportunity move;
  late _SpyGateway gateway;
  late AutomationEngine engine;
  late ({String email, String name})? signedInSeller;
  late Future<void> Function() refreshEmailSender;

  setUpAll(() => initializeDateFormatting('es'));

  setUp(() {
    bus = DomainEventBus();
    final pds = PipelineLocalDataSource(
      pipelines: SeedData.pipelines(),
      opportunities: SeedData.opportunities(),
    );
    final ads = AutomationLocalDataSource(automations: SeedData.automations());
    final pipelines = PipelineRepositoryImpl(pds);
    opps = OpportunityRepositoryImpl(pds);
    runs = AutomationRunRepositoryImpl(ads);
    automations = AutomationRepositoryImpl(ads);
    move = MoveOpportunity(opps, pipelines, bus);
    gateway = _SpyGateway();
    signedInSeller = (email: 'asesora@example.com', name: 'Ana Pruebas');
    refreshEmailSender = () async {};
    engine = AutomationEngine(
      bus: bus,
      automations: automations,
      runs: runs,
      opportunities: opps,
      pipelines: pipelines,
      moveOpportunity: move,
      logActivity: LogActivity(opps),
      messaging: gateway,
      emailSender: () => signedInSeller,
      refreshEmailSender: () => refreshEmailSender(),
    )
      ..fastWaits = true
      ..start();
  });

  tearDown(() => engine.stop());

  Future<List<AutomationRun>> settle() async {
    // 10 min acelerados = 10 s. Espera a que no queden ejecuciones vivas.
    for (var i = 0; i < 200; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final list = await runs.watchRecent().first;
      if (list.isNotEmpty && list.every((r) => !r.status.isLive)) return list;
    }
    fail('Las ejecuciones no terminaron');
  }

  Future<void> triggerEmail(List<AutomationStep> beforeEmail, {SendEmailStep? email}) async {
    await automations.save(Automation(
      id: 'test_email',
      name: 'Correo de prueba',
      trigger: const StageEnteredTrigger(
        pipelineId: SeedData.salesPipelineId,
        stageId: 'st_contactado',
      ),
      steps: [
        ...beforeEmail,
        email ?? const SendEmailStep(
          id: 'email',
          subject: 'Seguimiento con {{nombre}}',
          body: defaultEmailBody,
        ),
      ],
    ));
    await move(const MoveOpportunityParams(
      opportunityId: 'op_8',
      toStageId: 'st_contactado',
    ));
  }

  test('Autoriza con la sesión y deja el nombre de firma para el servidor', () async {
    await triggerEmail([]);

    final run = (await settle()).firstWhere((r) => r.automationId == 'test_email');
    expect(run.status, RunStatus.completed);
    final (from, to, subject, body) = gateway.emails.single;
    expect(from, 'asesora@example.com');
    expect(to, 'tomas@innovalabs.co');
    expect(subject, 'Seguimiento con Tomás');
    expect(body, startsWith('Hola Tomás Valencia,'));
    expect(body, endsWith('{{remitente}}'));
    expect(body, isNot(contains('{{nombre')));
  });

  test('Rechaza un destinatario inválido antes de llamar al servicio', () async {
    final opportunity = await opps.getById('op_8');
    await opps.save(opportunity.copyWith(
      contact: opportunity.contact.copyWith(email: 'no-es-un-correo'),
    ));
    await triggerEmail([]);

    final run = (await settle()).firstWhere((r) => r.automationId == 'test_email');
    expect(run.status, RunStatus.failed);
    expect(run.log.last.text, contains('correo válido'));
    expect(gateway.emails, isEmpty);
  });

  test('Consulta de nuevo la sesión antes de rechazar una verificación desactualizada', () async {
    signedInSeller = null;
    refreshEmailSender = () async {
      signedInSeller = (email: 'vendedor@talex.com.co', name: 'Vendedor Pruebas');
    };
    await triggerEmail([]);
    expect((await settle()).single.status, RunStatus.completed);
    expect(gateway.emails.single.$1, 'vendedor@talex.com.co');
  });

  test('Si Firebase sigue sin verificar al remitente, no envía el correo', () async {
    signedInSeller = null;
    await triggerEmail([]);
    final run = (await settle()).single;
    expect(run.status, RunStatus.failed);
    expect(run.log.last.text, contains('correo verificado'));
    expect(gateway.emails, isEmpty);
  });

  test('Reagendar espera y usa la fecha y empresa de la oportunidad', () async {
    await triggerEmail(
      [const WaitStep(id: 'wait', amount: 1)],
      email: const SendEmailStep(
        id: 'email', subject: rescheduleEmailSubject, body: rescheduleEmailBody,
      ),
    );
    await runs.watchRecent().expand((items) => items).firstWhere(
      (run) => run.status == RunStatus.waiting,
    );
    expect(gateway.emails, isEmpty);
    expect((await settle()).single.status, RunStatus.completed);
    expect(gateway.emails.single.$3, rescheduleEmailSubject);
    final body = gateway.emails.single.$4;
    expect(body, contains('Empresa: Innova Labs'));
    expect(body, contains(RegExp(r'Reunión prevista: .+ a las .+')));
    expect(body, isNot(contains('por definir')));
  });

  test('Volver a contactar usa el cuerpo personalizado y la sesión del segundo vendedor', () async {
    signedInSeller = (email: 'otro@talex.com.co', name: 'Luis Pruebas');
    await triggerEmail([], email: SendEmailStep(
      id: 'email',
      subject: EmailPreset.recontact.subject,
      body: EmailPreset.recontact.bodyWith('¿Retomamos el proyecto, {{nombre}}?'),
    ));
    expect((await settle()).single.status, RunStatus.completed);
    final (from, to, subject, body) = gateway.emails.single;
    expect(from, 'otro@talex.com.co');
    expect(to, 'tomas@innovalabs.co');
    expect(subject, defaultEmailSubject);
    expect(body, contains('¿Retomamos el proyecto, Tomás?'));
    expect(body, endsWith('{{remitente}}'));
  });

  test('Respeta la espera antes del correo y vuelve a comprobar la etapa', () async {
    await triggerEmail([
      const WaitStep(id: 'wait', amount: 1),
      const ContinueIfInStageStep(id: 'check', stageId: 'st_contactado'),
    ]);

    final waiting = await runs.watchRecent().expand((items) => items).firstWhere(
      (r) => r.automationId == 'test_email' && r.status == RunStatus.waiting,
    );
    expect(gateway.emails, isEmpty);
    expect(waiting.resumeAt!.difference(waiting.log.last.at).inMilliseconds,
        inInclusiveRange(900, 1000));
    await move(const MoveOpportunityParams(opportunityId: 'op_8', toStageId: 'st_calificado'));

    final run = (await settle()).firstWhere((r) => r.automationId == 'test_email');
    expect(run.status, RunStatus.stopped);
    expect(gateway.emails, isEmpty);
  });

  test('La espera real de un minuto conserva el plazo de 60 segundos', () async {
    engine.fastWaits = false;
    await triggerEmail([const WaitStep(id: 'wait', amount: 1)]);

    final waiting = await runs.watchRecent().expand((items) => items).firstWhere(
      (r) => r.automationId == 'test_email' && r.status == RunStatus.waiting,
    );
    expect(waiting.resumeAt!.difference(waiting.log.last.at).inMilliseconds,
        inInclusiveRange(59900, 60000));
    expect(gateway.emails, isEmpty);
  });

  test('Crear oportunidad dispara bienvenida y encadena la regla de Contactado', () async {
    await automations.save(const Automation(
      id: 'test_chain',
      name: 'Correo al entrar en Contactado',
      trigger: StageEnteredTrigger(
        pipelineId: SeedData.salesPipelineId,
        stageId: 'st_contactado',
      ),
      steps: [SendEmailStep(id: 'email', subject: 'Bienvenida', body: defaultEmailBody)],
    ));
    await CreateOpportunity(opps, bus)(const CreateOpportunityParams(
      pipelineId: SeedData.salesPipelineId,
      stageId: 'st_nuevo',
      contact: Contact(name: 'Laura Pruebas', phone: '+573001234567', email: 'laura@example.com'),
      value: 0,
    ));

    final runsForContact = await runs.watchRecent().firstWhere((items) =>
      items.any((r) => r.automationId == 'test_chain' && r.status == RunStatus.completed),
    );
    final first = runsForContact.firstWhere((r) => r.automationId == 'au_welcome');
    final second = runsForContact.firstWhere((r) => r.automationId == 'test_chain');
    expect(first.opportunityId, second.opportunityId);
    expect(second.depth, 1);
    expect((await opps.getById(first.opportunityId)).stageId, 'st_contactado');
    expect(first.log.map((entry) => WhatsAppDraft.fromLog(entry.text)).whereType<WhatsAppDraft>().single.number,
        '573001234567');
    expect(gateway.emails.single.$2, 'laura@example.com');
  });

  test('Cancelar una espera impide que el correo se ejecute después del plazo', () async {
    await triggerEmail([const WaitStep(id: 'wait', amount: 1)]);
    final waiting = await runs.watchRecent().expand((items) => items).firstWhere(
      (r) => r.automationId == 'test_email' && r.status == RunStatus.waiting,
    );
    await CancelAutomationRun(runs)(waiting.id);
    await Future<void>.delayed(
      waiting.resumeAt!.difference(DateTime.now()) + const Duration(milliseconds: 100),
    );
    expect((await runs.getById(waiting.id)).status, RunStatus.cancelled);
    expect(gateway.emails, isEmpty);
  });

  test('Ignora reglas apagadas y reglas de otro pipeline', () async {
    for (final (id, pipelineId, active) in [
      ('off', SeedData.salesPipelineId, false),
      ('other', SeedData.highTicketPipelineId, true),
    ]) {
      await automations.save(Automation(
        id: id,
        name: id,
        active: active,
        trigger: StageEnteredTrigger(pipelineId: pipelineId, stageId: 'st_contactado'),
        steps: const [SendEmailStep(id: 'ignored', subject: 'Prueba', body: 'Hola')],
      ));
    }
    await triggerEmail([]);
    final finished = await settle();
    expect(finished.map((run) => run.automationId), ['test_email']);
    expect(gateway.emails, hasLength(1));
  });

  test('WhatsApp falla con un contacto sin teléfono y no ejecuta el paso siguiente', () async {
    final opportunity = await opps.getById('op_8');
    await opps.save(opportunity.copyWith(contact: opportunity.contact.copyWith(phone: '')));
    await triggerEmail([const SendWhatsAppStep(id: 'whatsapp', template: 'Hola')]);
    final run = (await settle()).single;
    expect(run.status, RunStatus.failed);
    expect(run.log.last.text, contains('teléfono válido'));
    expect(run.log.map((entry) => WhatsAppDraft.fromLog(entry.text)).whereType<WhatsAppDraft>(), isEmpty);
    expect(gateway.emails, isEmpty);
  });

  test('WhatsApp reconoce un celular colombiano y conserva los caracteres del mensaje', () {
    const message = 'Hola María & José\n¿Reagendamos? +60 min';
    final draft = WhatsAppDraft.prepare('300 123 4567', message)!;
    expect(draft.number, '573001234567');
    expect(WhatsAppDraft.fromLog(draft.logText)!.uri.queryParameters['text'], message);
    expect(WhatsAppDraft.prepare('123123123123', message), isNull);
    expect(WhatsAppDraft.prepare('+57 300', message), isNull);
    expect(WhatsAppDraft.prepare('+1 (202) 555-0142', message)!.number, '12025550142');
  });

  test('Convierte minutos, horas y días a la duración configurada', () {
    expect(WaitUnit.minutes.of(2), const Duration(minutes: 2));
    expect(WaitUnit.hours.of(2), const Duration(hours: 2));
    expect(WaitUnit.days.of(2), const Duration(days: 2));
  });

  test('No asistió: espera, prepara WhatsApp y mueve a Seguimiento', () async {
    // op_8 = Tomás Valencia en "Llamada agendada".
    await move(const MoveOpportunityParams(opportunityId: 'op_8', toStageId: 'st_no_asistio'));

    final done = await settle();
    final noShow = done.firstWhere((r) => r.automationId == 'au_no_show');
    expect(noShow.status, RunStatus.completed);
    final draft = noShow.log.map((entry) => WhatsAppDraft.fromLog(entry.text)).whereType<WhatsAppDraft>().single;
    expect(draft.message, startsWith('Hola Tomás, noté'));
    expect(draft.uri.host, 'wa.me');
    expect(draft.uri.path, '/${draft.number}');
    expect(draft.uri.queryParameters['text'], draft.message);

    final o = await opps.getById('op_8');
    expect(o.stageId, 'st_seguimiento');
    expect(o.activity.first.byAutomation, 'Rescate de no asistencia');
  }, timeout: const Timeout(Duration(seconds: 30)));

  test('Se detiene si alguien mueve la oportunidad durante la espera', () async {
    await move(const MoveOpportunityParams(opportunityId: 'op_8', toStageId: 'st_no_asistio'));
    await Future<void>.delayed(const Duration(seconds: 1));
    await move(const MoveOpportunityParams(opportunityId: 'op_8', toStageId: 'st_asistio'));

    final done = await settle();
    final noShow = done.firstWhere((r) => r.automationId == 'au_no_show');
    expect(noShow.status, RunStatus.stopped);
    expect(noShow.log.map((entry) => WhatsAppDraft.fromLog(entry.text)).whereType<WhatsAppDraft>(), isEmpty);
    expect((await opps.getById('op_8')).stageId, 'st_asistio');
  }, timeout: const Timeout(Duration(seconds: 30)));
}
