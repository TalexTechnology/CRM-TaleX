import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/automation/presentation/bloc/automations_bloc.dart';
import '../features/pipeline/presentation/bloc/board/board_bloc.dart';
import '../features/pipeline/presentation/bloc/pipelines/pipelines_bloc.dart';
import 'di/injector.dart';
import 'shell/app_shell.dart';
import 'theme/app_theme.dart';

class TalexApp extends StatelessWidget {
  const TalexApp({super.key});

  @override
  Widget build(BuildContext context) {
    // BLoCs de nivel app: viven mientras la app esté abierta, así el
    // tablero y las reglas no se recargan al cambiar de sección.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<BoardBloc>()..add(const BoardStarted())),
        BlocProvider(create: (_) => sl<PipelinesBloc>()..add(const PipelinesStarted())),
        BlocProvider(create: (_) => sl<AutomationsBloc>()..add(const AutomationsStarted())),
      ],
      child: MaterialApp(
        title: 'TaleX CRM',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AppShell(),
      ),
    );
  }
}
