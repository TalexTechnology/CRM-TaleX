import 'package:get_it/get_it.dart';

import '../../core/events/domain_event.dart';
import '../../features/automation/data/datasources/automation_local_datasource.dart';
import '../../features/automation/data/gateways/console_messaging_gateway.dart';
import '../../features/automation/data/repositories/automation_repository_impl.dart';
import '../../features/automation/domain/repositories/automation_repository.dart';
import '../../features/automation/domain/services/automation_engine.dart';
import '../../features/automation/domain/usecases/automation_usecases.dart';
import '../../features/automation/presentation/bloc/automations_bloc.dart';
import '../../features/pipeline/data/datasources/pipeline_local_datasource.dart';
import '../../features/pipeline/data/repositories/pipeline_repository_impl.dart';
import '../../features/pipeline/domain/entities/pipeline.dart';
import '../../features/pipeline/domain/repositories/opportunity_repository.dart';
import '../../features/pipeline/domain/repositories/pipeline_repository.dart';
import '../../features/pipeline/domain/usecases/opportunity_usecases.dart';
import '../../features/pipeline/domain/usecases/pipeline_usecases.dart';
import '../../features/pipeline/presentation/bloc/board/board_bloc.dart';
import '../../features/pipeline/presentation/bloc/editor/pipeline_editor_bloc.dart';
import '../../features/pipeline/presentation/bloc/pipelines/pipelines_bloc.dart';

final sl = GetIt.instance;

/// Registro de dependencias. Orden: core → data → domain → presentación.
Future<void> configureDependencies() async {
  // Core
  sl.registerLazySingleton(DomainEventBus.new, dispose: (b) => b.dispose());

  // Data sources (cambiar aquí por remotos cuando exista backend)
  sl
    ..registerLazySingleton<PipelineDataSource>(PipelineLocalDataSource.new)
    ..registerLazySingleton<AutomationDataSource>(AutomationLocalDataSource.new)
    ..registerLazySingleton<MessagingGateway>(ConsoleMessagingGateway.new);

  // Repositorios
  sl
    ..registerLazySingleton<PipelineRepository>(() => PipelineRepositoryImpl(sl()))
    ..registerLazySingleton<OpportunityRepository>(() => OpportunityRepositoryImpl(sl()))
    ..registerLazySingleton<AutomationRepository>(() => AutomationRepositoryImpl(sl()))
    ..registerLazySingleton<AutomationRunRepository>(() => AutomationRunRepositoryImpl(sl()));

  // Casos de uso: pipeline
  sl
    ..registerFactory(() => WatchPipelines(sl()))
    ..registerFactory(() => GetPipelines(sl()))
    ..registerFactory(() => SavePipeline(sl(), sl()))
    ..registerFactory(() => DeletePipeline(sl(), sl()))
    ..registerFactory(() => CountOpportunitiesByPipeline(sl()))
    ..registerFactory(() => WatchOpportunities(sl()))
    ..registerFactory(() => CreateOpportunity(sl(), sl()))
    ..registerFactory(() => UpdateOpportunity(sl()))
    ..registerFactory(() => MoveOpportunity(sl(), sl(), sl()))
    ..registerFactory(() => LogActivity(sl()))
    ..registerFactory(() => DeleteOpportunity(sl()));

  // Casos de uso: automatización
  sl
    ..registerFactory(() => WatchAutomations(sl()))
    ..registerFactory(() => WatchAutomationRuns(sl()))
    ..registerFactory(() => SaveAutomation(sl(), sl()))
    ..registerFactory(() => ToggleAutomation(sl()))
    ..registerFactory(() => DeleteAutomation(sl()))
    ..registerFactory(() => CancelAutomationRun(sl()));

  // Motor de reglas: uno solo, vivo toda la app.
  sl.registerLazySingleton(
    () => AutomationEngine(
      bus: sl(),
      automations: sl(),
      runs: sl(),
      opportunities: sl(),
      pipelines: sl(),
      moveOpportunity: sl(),
      logActivity: sl(),
      messaging: sl(),
    ),
    dispose: (e) => e.stop(),
  );

  // BLoCs
  sl
    ..registerFactory(() => BoardBloc(
          watchPipelines: sl(),
          watchOpportunities: sl(),
          createOpportunity: sl(),
          updateOpportunity: sl(),
          moveOpportunity: sl(),
          deleteOpportunity: sl(),
        ))
    ..registerFactory(() => PipelinesBloc(
          watchPipelines: sl(),
          countOpportunities: sl(),
          deletePipeline: sl(),
        ))
    ..registerFactoryParam<PipelineEditorBloc, Pipeline?, void>(
      (pipeline, _) => PipelineEditorBloc(savePipeline: sl(), initial: pipeline),
    )
    ..registerFactory(() => AutomationsBloc(
          watchAutomations: sl(),
          watchRuns: sl(),
          watchPipelines: sl(),
          saveAutomation: sl(),
          toggleAutomation: sl(),
          deleteAutomation: sl(),
          cancelRun: sl(),
          engine: sl(),
        ));

  sl<AutomationEngine>().start();
}
