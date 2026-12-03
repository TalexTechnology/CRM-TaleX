import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../core/dataconnect/generated/crm.dart' as dc;
import '../../core/session/workspace_context.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/auth/domain/entities/session_entities.dart';
import '../../features/auth/domain/repositories/auth_repositories.dart';
import '../../features/auth/domain/usecases/session_usecases.dart';
import '../../features/auth/presentation/bloc/session_bloc.dart';
import '../../features/team/data/team_remote_repository.dart';
import '../../features/team/domain/repositories/team_repository.dart';
import '../../features/team/domain/usecases/team_usecases.dart';
import '../../features/team/presentation/bloc/team_bloc.dart';

import '../../core/events/domain_event.dart';
import '../../features/automation/data/gateways/console_messaging_gateway.dart';
import '../../features/automation/data/repositories/automation_remote_repository.dart';
import '../../features/automation/domain/repositories/automation_repository.dart';
import '../../features/automation/domain/services/automation_engine.dart';
import '../../features/automation/domain/usecases/automation_usecases.dart';
import '../../features/automation/presentation/bloc/automations_bloc.dart';
import '../../features/currency/data/repositories/exchange_rate_remote_repository.dart';
import '../../features/currency/domain/repositories/exchange_rate_repository.dart';
import '../../features/currency/domain/usecases/exchange_rate_usecases.dart';
import '../../features/pipeline/data/repositories/pipeline_remote_repository.dart';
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

  // Firebase: Auth + SQL Connect (conector `crm`).
  sl
    ..registerLazySingleton(() => FirebaseAuth.instance)
    ..registerLazySingleton(() => dc.CrmConnector.instance)
    ..registerLazySingleton(WorkspaceContext.new)
    ..registerLazySingleton<MessagingGateway>(ConsoleMessagingGateway.new);

  // Sesión
  sl
    ..registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository(sl()))
    ..registerLazySingleton<WorkspaceRepository>(() => WorkspaceRemoteRepository(sl()))
    ..registerLazySingleton<WorkspaceScope>(_WorkspaceScope.new)
    ..registerFactory(() => WatchAuthUser(sl()))
    ..registerFactory(() => SignIn(sl()))
    ..registerFactory(() => Register(sl()))
    ..registerFactory(() => SignOut(sl()))
    ..registerFactory(() => GetMyWorkspaces(sl()))
    ..registerFactory(() => CreateWorkspace(sl()))
    ..registerFactory(() => GetMyInvitations(sl()))
    ..registerFactory(() => AcceptInvitation(sl()))
    ..registerFactory(() => SendEmailVerification(sl()))
    ..registerFactory(() => ReloadUser(sl()))
    ..registerFactory(() => SessionBloc(
          watchUser: sl(),
          signIn: sl(),
          register: sl(),
          signOut: sl(),
          myWorkspaces: sl(),
          createWorkspace: sl(),
          myInvitations: sl(),
          acceptInvitation: sl(),
          sendVerification: sl(),
          reloadUser: sl(),
          scope: sl(),
        ));

  _registerWorkspaceScoped();

  // Casos de uso: divisa
  sl
    ..registerFactory(() => WatchExchangeRate(sl()))
    ..registerFactory(() => SetExchangeRate(sl()));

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
    ..registerFactory(() => DeleteOpportunity(sl()))
    ..registerFactory(() => AssignOpportunity(sl()));

  // Casos de uso: equipo
  sl
    ..registerFactory(() => WatchMembers(sl()))
    ..registerFactory(() => WatchInvitations(sl()))
    ..registerFactory(() => InviteMember(sl()))
    ..registerFactory(() => RevokeInvitation(sl()))
    ..registerFactory(() => ChangeMemberRole(sl()))
    ..registerFactory(() => RemoveMember(sl()));

  // Casos de uso: automatización
  sl
    ..registerFactory(() => WatchAutomations(sl()))
    ..registerFactory(() => WatchAutomationRuns(sl()))
    ..registerFactory(() => SaveAutomation(sl(), sl()))
    ..registerFactory(() => ToggleAutomation(sl()))
    ..registerFactory(() => DeleteAutomation(sl()))
    ..registerFactory(() => CancelAutomationRun(sl()));

  // BLoCs
  sl
    ..registerFactory(() => BoardBloc(
          watchPipelines: sl(),
          watchOpportunities: sl(),
          createOpportunity: sl(),
          updateOpportunity: sl(),
          moveOpportunity: sl(),
          deleteOpportunity: sl(),
          watchExchangeRate: sl(),
          setExchangeRate: sl(),
          assignOpportunity: sl(),
        ))
    ..registerFactory(() => TeamBloc(
          watchMembers: sl(),
          watchInvitations: sl(),
          invite: sl(),
          revoke: sl(),
          changeRole: sl(),
          remove: sl(),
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

}

/// Repositorios y motor atados al workspace activo. Se recrean al cambiar
/// de sesión para no mezclar cachés entre cuentas.
void _registerWorkspaceScoped() {
  sl
    ..registerLazySingleton<PipelineRepository>(
      () => PipelineRemoteRepository(sl(), sl()),
      dispose: (r) => (r as PipelineRemoteRepository).dispose(),
    )
    ..registerLazySingleton<OpportunityRepository>(
      () => OpportunityRemoteRepository(sl(), sl()),
      dispose: (r) => (r as OpportunityRemoteRepository).dispose(),
    )
    ..registerLazySingleton<AutomationRepository>(
      () => AutomationRemoteRepository(sl(), sl()),
      dispose: (r) => (r as AutomationRemoteRepository).dispose(),
    )
    ..registerLazySingleton<AutomationRunRepository>(
      () => AutomationRunRemoteRepository(sl(), sl()),
      dispose: (r) => (r as AutomationRunRemoteRepository).dispose(),
    )
    ..registerLazySingleton<ExchangeRateRepository>(
      () => ExchangeRateRemoteRepository(sl(), sl()),
      dispose: (r) => (r as ExchangeRateRemoteRepository).dispose(),
    )
    ..registerLazySingleton<TeamRepository>(
      () => TeamRemoteRepository(sl(), sl()),
      dispose: (r) => (r as TeamRemoteRepository).dispose(),
    );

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
}

class _WorkspaceScope implements WorkspaceScope {
  bool _open = false;

  @override
  Future<void> enter(WorkspaceInfo workspace, AuthUser user) async {
    if (_open) await leave();
    sl<WorkspaceContext>().set(id: workspace.id, name: workspace.name, userId: user.uid, role: workspace.role);
    sl<AutomationEngine>().start();
    _open = true;
  }

  @override
  Future<void> leave() async {
    if (!_open) return;
    _open = false;
    await sl.resetLazySingleton<AutomationEngine>();
    await sl.resetLazySingleton<PipelineRepository>();
    await sl.resetLazySingleton<OpportunityRepository>();
    await sl.resetLazySingleton<AutomationRepository>();
    await sl.resetLazySingleton<AutomationRunRepository>();
    await sl.resetLazySingleton<ExchangeRateRepository>();
    await sl.resetLazySingleton<TeamRepository>();
    sl<WorkspaceContext>().clear();
  }
}
