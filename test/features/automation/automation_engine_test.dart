import 'package:crm_talex/core/events/domain_event.dart';
import 'package:crm_talex/features/automation/data/datasources/automation_local_datasource.dart';
import 'package:crm_talex/features/automation/data/repositories/automation_repository_impl.dart';
import 'package:crm_talex/features/automation/domain/entities/automation_run.dart';
import 'package:crm_talex/features/automation/domain/repositories/automation_repository.dart';
import 'package:crm_talex/features/automation/domain/services/automation_engine.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/opportunity_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../fixtures/seed_data.dart';

class _SpyGateway implements MessagingGateway {
  final whatsapps = <(String, String)>[];

  @override
  Future<void> sendWhatsApp({required String phone, required String text}) async =>
      whatsapps.add((phone, text));

  @override
  Future<void> sendEmail({required String to, required String subject, required String body}) async {}
}

void main() {
  late DomainEventBus bus;
  late OpportunityRepositoryImpl opps;
  late AutomationRunRepositoryImpl runs;
  late MoveOpportunity move;
  late _SpyGateway gateway;
  late AutomationEngine engine;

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
    move = MoveOpportunity(opps, pipelines, bus);
    gateway = _SpyGateway();
    engine = AutomationEngine(
      bus: bus,
      automations: AutomationRepositoryImpl(ads),
      runs: runs,
      opportunities: opps,
      pipelines: pipelines,
      moveOpportunity: move,
      logActivity: LogActivity(opps),
      messaging: gateway,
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

  test('No asistió: espera, envía WhatsApp y mueve a Seguimiento', () async {
    // op_8 = Tomás Valencia en "Llamada agendada".
    await move(const MoveOpportunityParams(opportunityId: 'op_8', toStageId: 'st_no_asistio'));

    final done = await settle();
    final noShow = done.firstWhere((r) => r.automationId == 'au_no_show');
    expect(noShow.status, RunStatus.completed);
    expect(gateway.whatsapps.single.$2, startsWith('Hola Tomás, noté'));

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
    expect(gateway.whatsapps, isEmpty);
    expect((await opps.getById('op_8')).stageId, 'st_asistio');
  }, timeout: const Timeout(Duration(seconds: 30)));
}
