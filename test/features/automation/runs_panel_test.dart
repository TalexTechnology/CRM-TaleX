import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:crm_talex/features/automation/domain/entities/automation_run.dart';
import 'package:crm_talex/features/automation/presentation/bloc/automations_bloc.dart';
import 'package:crm_talex/features/automation/presentation/widgets/runs_panel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _AutomationsBloc extends MockBloc<AutomationsEvent, AutomationsState>
    implements AutomationsBloc {}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('El detalle abierto muestra cuando termina la ejecución', (tester) async {
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
    final startedAt = DateTime.now();
    final waiting = AutomationRun(
      id: 'run',
      automationId: 'automation',
      automationName: 'Seguimiento',
      opportunityId: 'opportunity',
      contactName: 'María Pérez',
      startedAt: startedAt,
      status: RunStatus.waiting,
      currentStep: 0,
      resumeAt: startedAt.add(const Duration(minutes: 1)),
    ).note(0, 'Esperando 1 minuto');
    final state = AutomationsLoaded(
      automations: const [],
      runs: [waiting],
      pipelines: const [],
      fastWaits: false,
    );
    final states = StreamController<AutomationsState>();
    addTearDown(states.close);
    final bloc = _AutomationsBloc();
    whenListen(bloc, states.stream, initialState: state);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BlocProvider<AutomationsBloc>.value(
          value: bloc,
          child: RunsPanel(runs: [waiting], stepCount: 1),
        ),
      ),
    ));
    await tester.tap(find.text('Ver detalle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Ejecución de María Pérez'), findsOneWidget);

    final completed = waiting
        .copyWith(status: RunStatus.completed, currentStep: 1, resumeAt: () => null)
        .note(1, 'Simulación de correo (sin envío)')
        .note(2, 'WhatsApp preparado para +573001234567\nHola María, ¿reagendamos?');
    states.add(state.copyWith(runs: [completed]));
    await tester.pump();

    final detail = find.byType(AlertDialog);
    expect(find.descendant(of: detail, matching: find.text('Completada')), findsOneWidget);
    expect(
      find.descendant(of: detail, matching: find.textContaining('Simulación de correo')),
      findsOneWidget,
    );
    expect(find.text('Abrir en WhatsApp'), findsOneWidget);
    expect(find.textContaining('Hola María, ¿reagendamos?'), findsOneWidget);
    expect(calls, isEmpty);
    await tester.ensureVisible(find.text('Abrir en WhatsApp'));
    await tester.tap(find.text('Abrir en WhatsApp'));
    await tester.pump();
    expect(calls.single.method, 'launch');
    final uri = Uri.parse(calls.single.arguments['url'] as String);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/573001234567');
    expect(uri.queryParameters['text'], 'Hola María, ¿reagendamos?');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
