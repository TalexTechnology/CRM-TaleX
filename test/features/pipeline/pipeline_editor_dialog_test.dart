import 'package:crm_talex/app/di/injector.dart';
import 'package:crm_talex/features/pipeline/data/datasources/pipeline_local_datasource.dart';
import 'package:crm_talex/features/pipeline/data/repositories/pipeline_repository_impl.dart';
import 'package:crm_talex/features/pipeline/domain/entities/pipeline.dart';
import 'package:crm_talex/features/pipeline/domain/usecases/pipeline_usecases.dart';
import 'package:crm_talex/features/pipeline/presentation/bloc/editor/pipeline_editor_bloc.dart';
import 'package:crm_talex/features/pipeline/presentation/widgets/pipeline_editor_dialog.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    final ds = PipelineLocalDataSource();
    final save = SavePipeline(PipelineRepositoryImpl(ds), OpportunityRepositoryImpl(ds));
    sl.registerFactoryParam<PipelineEditorBloc, Pipeline?, void>(
      (p, _) => PipelineEditorBloc(savePipeline: save, initial: p),
    );
  });

  tearDown(() => sl.reset());

  testWidgets('Crear pipeline muestra las etapas sin errores', (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showPipelineEditor(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Nuevo lead'), findsOneWidget);
    expect(find.text('Contactado'), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(8));

    // Arrastrar "Nuevo lead" debajo de "Contactado".
    final handle = find.byIcon(Icons.drag_indicator).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(kLongPressTimeout);
    await gesture.moveBy(const Offset(0, 80));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'durante el arrastre');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Agregar etapa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
