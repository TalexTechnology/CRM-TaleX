import 'package:crm_talex/core/events/domain_event.dart';
import 'package:crm_talex/features/currency/data/repositories/exchange_rate_repository_impl.dart';
import 'package:crm_talex/features/currency/domain/entities/money.dart';
import 'package:crm_talex/features/currency/domain/usecases/exchange_rate_usecases.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/entities/call_stage.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/opportunity_usecases.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/pipeline_usecases.dart';
import 'package:crm_talex/features/pipeline/presentation/bloc/board/board_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/seed_data.dart';

void main() {
  late BoardBloc bloc;
  late DomainEventBus bus;

  setUp(() {
    final ds = PipelineLocalDataSource(
      pipelines: SeedData.pipelines(),
      opportunities: SeedData.opportunities(),
    );
    final pipelines = PipelineRepositoryImpl(ds);
    final opps = OpportunityRepositoryImpl(ds);
    bus = DomainEventBus();
    final rates = ExchangeRateRepositoryImpl(initialCopPerUsd: 4000);
    bloc = BoardBloc(
      watchPipelines: WatchPipelines(pipelines),
      watchOpportunities: WatchOpportunities(opps),
      createOpportunity: CreateOpportunity(opps, bus),
      updateOpportunity: UpdateOpportunity(opps),
      moveOpportunity: MoveOpportunity(opps, pipelines, bus),
      deleteOpportunity: DeleteOpportunity(opps),
      watchExchangeRate: WatchExchangeRate(rates),
      setExchangeRate: SetExchangeRate(rates),
      assignOpportunity: AssignOpportunity(opps),
    );
  });

  tearDown(() => bloc.close());

  Future<BoardLoaded> loaded() async {
    final s = await bloc.stream.firstWhere(
      (s) => s.maybeMap(loaded: (l) => l.opportunities.isNotEmpty, orElse: () => false),
    );
    return s as BoardLoaded;
  }

  test('map generado recorre cada estado', () {
    String label(BoardState s) => s.map(
          loading: (_) => 'loading',
          empty: (_) => 'empty',
          failure: (f) => 'failure:${f.message}',
          loaded: (_) => 'loaded',
        );
    expect(label(const BoardLoading()), 'loading');
    expect(label(const BoardFailure('x')), 'failure:x');
    expect(const BoardEmpty().mapOrNull(loaded: (_) => 1), isNull);
  });

  test('carga el primer pipeline con columnas en orden', () async {
    bloc.add(const BoardStarted());
    final s = await loaded();
    expect(s.pipeline.name, 'Pipeline comercial');
    expect(s.columns.first.stage.name, 'Nuevo lead');
    expect(s.columns.first.items.length, 3);
  });

  test('mover publica el evento de dominio y cambia de columna', () async {
    final events = <DomainEvent>[];
    bus.stream.listen(events.add);
    bloc.add(const BoardStarted());
    await loaded();

    bloc.add(const BoardOpportunityMoved(opportunityId: 'op_1', toStageId: 'st_contactado'));
    final s = await bloc.stream.firstWhere((s) =>
        s is BoardLoaded && s.opportunities.firstWhere((o) => o.id == 'op_1').stageId == 'st_contactado');

    expect((s as BoardLoaded).columns[1].items.any((o) => o.id == 'op_1'), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(events.whereType<OpportunityStageChanged>().single.toStageId, 'st_contactado');
  });

  test('guardar una cita mueve a Llamada agendada y publica la nueva etapa', () async {
    final events = <DomainEvent>[];
    final subscription = bus.stream.listen(events.add);
    addTearDown(subscription.cancel);
    bloc.add(const BoardStarted());
    final initial = await loaded();
    final opportunity = initial.opportunities.firstWhere((o) => o.id == 'op_1');
    final appointment = DateTime.now().add(const Duration(hours: 1));
    final saved = bloc.stream.firstWhere((s) => s is BoardLoaded &&
        s.opportunities.any((o) => o.id == 'op_1' && o.stageId == 'st_agendada'));
    bloc.add(BoardOpportunitySaved(opportunity.copyWith(scheduledAt: () => appointment)));
    final state = await saved as BoardLoaded;
    final scheduled = state.opportunities.firstWhere((o) => o.id == 'op_1');

    expect(scheduled.scheduledAt, appointment);
    expect(CallStage.outcomePending(scheduled, state.pipeline, appointment), isTrue);
    expect(CallStage.outcomePending(scheduled, state.pipeline,
        appointment.subtract(const Duration(seconds: 1))), isFalse);
    expect(CallStage.outcomePending(
        scheduled.copyWith(stageId: 'st_asistio'), state.pipeline, appointment), isFalse);
    await Future<void>.delayed(Duration.zero);
    expect(events.whereType<OpportunityStageChanged>().single.toStageId, 'st_agendada');
  });

  test('búsqueda filtra por empresa', () async {
    bloc.add(const BoardStarted());
    await loaded();
    bloc.add(const BoardSearchChanged('innova'));
    final s = await bloc.stream.firstWhere((s) => s is BoardLoaded && s.query == 'innova');
    final all = (s as BoardLoaded).columns.expand((c) => c.items).toList();
    expect(all.single.contact.name, 'Tomás Valencia');
  });

  test('cambiar a COP convierte totales con la tasa', () async {
    bloc.add(const BoardStarted());
    final usd = await loaded();
    // Nuevo lead: 1200 + 1500 + 1700 USD.
    expect(usd.columns.first.total, 4400);

    bloc.add(const BoardCurrencyChanged(Currency.cop));
    final cop = await bloc.stream.firstWhere(
      (s) => s is BoardLoaded && s.displayCurrency == Currency.cop,
    ) as BoardLoaded;
    expect(cop.columns.first.total, 4400 * 4000);
    expect(cop.format(cop.columns.first.total), 'COP 17.600.000');

    bloc.add(const BoardExchangeRateSubmitted(4200));
    final updated = await bloc.stream.firstWhere(
      (s) => s is BoardLoaded && s.rate?.copPerUsd == 4200,
    ) as BoardLoaded;
    expect(updated.columns.first.total, 4400 * 4200);
  });

  test('tasa en cero se rechaza', () async {
    bloc.add(const BoardStarted());
    await loaded();
    bloc.add(const BoardExchangeRateSubmitted(0));
    final s = await bloc.stream.firstWhere((s) => s is BoardLoaded && s.notice != null) as BoardLoaded;
    expect(s.notice!.isError, isTrue);
    expect(s.rate!.copPerUsd, 4000);
  });

  test('asignar un lead y filtrar por vendedor', () async {
    bloc.add(const BoardStarted());
    final s = await loaded();
    final id = s.opportunities.first.id;
    bloc.add(BoardOpportunityAssigned(opportunityId: id, ownerId: 'u_ana', ownerName: 'Ana'));
    final assigned = await bloc.stream.firstWhere(
      (st) => st is BoardLoaded && st.opportunities.any((o) => o.id == id && o.ownerId == 'u_ana'),
    ) as BoardLoaded;
    expect(assigned.notice?.text, 'Asignada a Ana');

    bloc.add(const BoardOwnerFilterChanged(OwnerFilter.of('u_ana')));
    final mine = await bloc.stream.firstWhere(
      (st) => st is BoardLoaded && !st.ownerFilter.isAll,
    ) as BoardLoaded;
    expect(mine.scoped.map((o) => o.id), [id]);
    expect(mine.columns.expand((c) => c.items).map((o) => o.id), [id]);

    bloc.add(const BoardOwnerFilterChanged(OwnerFilter.unassigned()));
    final rest = await bloc.stream.firstWhere(
      (st) => st is BoardLoaded && st.ownerFilter.unassigned,
    ) as BoardLoaded;
    expect(rest.scoped.any((o) => o.id == id), isFalse);
    expect(rest.scoped.length, s.opportunities.length - 1);
  });
}
