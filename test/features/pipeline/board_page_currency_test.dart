import 'package:crm_talex/core/events/domain_event.dart';
import 'package:crm_talex/features/currency/data/repositories/exchange_rate_repository_impl.dart';
import 'package:crm_talex/features/currency/domain/usecases/exchange_rate_usecases.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/opportunity_usecases.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/pipeline_usecases.dart';
import 'package:crm_talex/features/pipeline/presentation/bloc/board/board_bloc.dart';
import 'package:crm_talex/features/pipeline/presentation/pages/board_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../fixtures/seed_data.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  for (final width in [1400.0, 1000.0]) {
    testWidgets('botón USD/COP cambia los valores (ancho $width)', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final ds = PipelineLocalDataSource(
        pipelines: SeedData.pipelines(),
        opportunities: SeedData.opportunities(),
      );
      final pipelines = PipelineRepositoryImpl(ds);
      final opps = OpportunityRepositoryImpl(ds);
      final bus = DomainEventBus();
      final rates = ExchangeRateRepositoryImpl(initialCopPerUsd: 4000);
      final bloc = BoardBloc(
        watchPipelines: WatchPipelines(pipelines),
        watchOpportunities: WatchOpportunities(opps),
        createOpportunity: CreateOpportunity(opps, bus),
        updateOpportunity: UpdateOpportunity(opps),
        moveOpportunity: MoveOpportunity(opps, pipelines, bus),
        deleteOpportunity: DeleteOpportunity(opps),
        watchExchangeRate: WatchExchangeRate(rates),
        setExchangeRate: SetExchangeRate(rates),
        assignOpportunity: AssignOpportunity(opps),
      )..add(const BoardStarted());

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: BlocProvider.value(value: bloc, child: const BoardPage())),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('USD 4.400'), findsOneWidget); // total Nuevo lead

      await tester.tap(find.text('COP'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('COP 17.600.000'), findsOneWidget);
      expect(find.text('1 USD = COP 4.000'), findsOneWidget);

      // Cerrar fuera del reloj falso del test; si no, el await no termina.
      await tester.runAsync(bloc.close);
    });
  }
}
