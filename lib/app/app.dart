import 'package:country_picker/country_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/bloc/session_bloc.dart';
import '../features/auth/presentation/pages/session_pages.dart';
import '../features/automation/presentation/bloc/automations_bloc.dart';
import '../features/pipeline/presentation/bloc/board/board_bloc.dart';
import '../features/pipeline/presentation/bloc/pipelines/pipelines_bloc.dart';
import '../features/team/presentation/bloc/team_bloc.dart';
import 'di/injector.dart';
import 'shell/app_shell.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'widgets/brand.dart';
import 'widgets/role_scope.dart';

class TalexApp extends StatelessWidget {
  const TalexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SessionBloc>()..add(const SessionStarted()),
      child: MaterialApp(
        title: 'TaleX CRM',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: const [
          CountryLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: BlocBuilder<SessionBloc, SessionState>(
          builder: (context, state) => state.map(
            loading: (_) => Scaffold(
              backgroundColor: Tx.paper,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Brand.mark(size: 72),
                    const SizedBox(height: 24),
                    const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4)),
                  ],
                ),
              ),
            ),
            signedOut: (s) => SignInPage(state: s),
            needsWorkspace: (s) => CreateWorkspacePage(state: s),
            failure: (s) => SessionErrorPage(state: s),
            ready: (s) => RoleScope(
              role: s.role,
              userId: s.user.uid,
              child: _Workspace(key: ValueKey(s.workspace.id)),
            ),
          ),
        ),
      ),
    );
  }
}

/// BLoCs del workspace: nacen al entrar y mueren al salir, así nunca
/// leen datos de otra cuenta.
class _Workspace extends StatelessWidget {
  const _Workspace({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<BoardBloc>()..add(const BoardStarted())),
        BlocProvider(create: (_) => sl<PipelinesBloc>()..add(const PipelinesStarted())),
        BlocProvider(create: (_) => sl<AutomationsBloc>()..add(const AutomationsStarted())),
        BlocProvider(create: (_) => sl<TeamBloc>()..add(const TeamStarted())),
      ],
      child: const AppShell(),
    );
  }
}
