import 'package:crm_talex/core/events/domain_event.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/opportunity_usecases.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/pipeline_usecases.dart';
import 'package:crm_talex/features/pipeline/presentation/bloc/board/board_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BoardBloc bloc;
  late DomainEventBus bus;

  setUp(() {
    final ds = PipelineLocalDataSource();
    final pipelines = PipelineRepositoryImpl(ds);
    final opps = OpportunityRepositoryImpl(ds);
    bus = DomainEventBus();
    bloc = BoardBloc(
      watchPipelines: WatchPipelines(pipelines),
      watchOpportunities: WatchOpportunities(opps),
      createOpportunity: CreateOpportunity(opps, bus),
      updateOpportunity: UpdateOpportunity(opps),
      moveOpportunity: MoveOpportunity(opps, pipelines, bus),
      deleteOpportunity: DeleteOpportunity(opps),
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

  test('búsqueda filtra por empresa', () async {
    bloc.add(const BoardStarted());
    await loaded();
    bloc.add(const BoardSearchChanged('innova'));
    final s = await bloc.stream.firstWhere((s) => s is BoardLoaded && s.query == 'innova');
    final all = (s as BoardLoaded).columns.expand((c) => c.items).toList();
    expect(all.single.contact.name, 'Tomás Valencia');
  });
}
