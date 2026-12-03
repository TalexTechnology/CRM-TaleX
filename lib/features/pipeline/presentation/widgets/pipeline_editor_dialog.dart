import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../domain/entities/pipeline.dart';
import '../../domain/entities/stage.dart';
import '../bloc/editor/pipeline_editor_bloc.dart';

Future<void> showPipelineEditor(BuildContext context, {Pipeline? pipeline}) => showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => sl<PipelineEditorBloc>(param1: pipeline),
        child: const _PipelineEditorDialog(),
      ),
    );

class _PipelineEditorDialog extends StatelessWidget {
  const _PipelineEditorDialog();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PipelineEditorBloc, PipelineEditorState>(
      listenWhen: (_, s) => s is EditorSaved,
      listener: (context, state) {
        final saved = state as EditorSaved;
        Navigator.pop(context);
        showNotice(context, saved.wasNew ? 'Pipeline creado' : 'Pipeline guardado');
      },
      builder: (context, state) => state.map(
        saved: (_) => const SizedBox.shrink(),
        editing: (s) => _EditorBody(state: s),
      ),
    );
  }
}

class _EditorBody extends StatelessWidget {
  const _EditorBody({required this.state});
  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bloc = context.read<PipelineEditorBloc>();
    final stages = state.draft.stages;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(state.isNew ? 'Crear pipeline' : 'Editar pipeline')),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(
              'Nombre del pipeline',
              child: TextFormField(
                initialValue: state.draft.name,
                autofocus: state.isNew,
                decoration: const InputDecoration(hintText: 'Por ejemplo: Ventas high ticket'),
                onChanged: (v) => bloc.add(EditorNameChanged(v)),
              ),
            ),
            const SizedBox(height: 20),
            Text('Etapas', style: t.titleSmall),
            const SizedBox(height: 2),
            Text('Arrastra para ordenar. El tipo define el color y si cuenta como ganado.',
                style: t.bodySmall),
            const SizedBox(height: 10),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Tx.line),
                  borderRadius: BorderRadius.circular(Tx.r2),
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  buildDefaultDragHandles: false,
                  itemCount: stages.length,
                  onReorderItem: (a, b) => bloc.add(EditorStagesReordered(a, b)),
                  itemBuilder: (_, i) => _StageRow(
                    key: ValueKey(stages[i].id),
                    // Se pasa directo: la fila que se arrastra se dibuja en la
                    // capa superior de la app, fuera del BlocProvider del diálogo.
                    bloc: bloc,
                    index: i,
                    stage: stages[i],
                    isLast: i == stages.length - 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => bloc.add(const EditorStageAdded()),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Agregar etapa'),
              ),
            ),
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Tx.crimsonTint,
                  borderRadius: BorderRadius.circular(Tx.r1),
                ),
                child: Text(state.error!, style: t.bodyMedium?.copyWith(color: Tx.crimson)),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: state.saving ? null : () => bloc.add(const EditorSubmitted()),
          child: Text(state.isNew ? 'Crear pipeline' : 'Guardar cambios'),
        ),
      ],
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    super.key,
    required this.bloc,
    required this.index,
    required this.stage,
    required this.isLast,
  });
  final PipelineEditorBloc bloc;
  final int index;
  final Stage stage;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = stageColors(stage.kind);
    return Material(
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          border: isLast ? null : const Border(bottom: BorderSide(color: Tx.line)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: const MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.drag_indicator, size: 18, color: Tx.inkSoft),
                ),
              ),
            ),
            Expanded(
              child: TextFormField(
                initialValue: stage.name,
                decoration: const InputDecoration(
                  hintText: 'Nombre de la etapa',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: (v) => bloc.add(EditorStageRenamed(stage.id, v)),
              ),
            ),
            PopupMenuButton<StageKind>(
              tooltip: 'Tipo de etapa',
              initialValue: stage.kind,
              onSelected: (k) => bloc.add(EditorStageKindChanged(stage.id, k)),
              itemBuilder: (_) => [
                for (final k in StageKind.values)
                  PopupMenuItem(
                    value: k,
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: stageColors(k).strong),
                        const SizedBox(width: 10),
                        Text(k.label),
                      ],
                    ),
                  ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: c.tint, borderRadius: BorderRadius.circular(20)),
                child: Text(stage.kind.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.strong)),
              ),
            ),
            IconButton(
              tooltip: 'Quitar etapa',
              onPressed: () => bloc.add(EditorStageRemoved(stage.id)),
              icon: const Icon(Icons.delete_outline, size: 19),
            ),
          ],
        ),
      ),
    );
  }
}
