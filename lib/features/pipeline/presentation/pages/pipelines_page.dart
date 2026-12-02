import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../domain/entities/pipeline.dart';
import '../bloc/board/board_bloc.dart';
import '../bloc/pipelines/pipelines_bloc.dart';
import '../widgets/pipeline_editor_dialog.dart';

class PipelinesPage extends StatelessWidget {
  const PipelinesPage({super.key, required this.onOpenBoard});
  final VoidCallback onOpenBoard;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return BlocConsumer<PipelinesBloc, PipelinesState>(
      listenWhen: (a, b) =>
          b is PipelinesLoaded && b.error != null && (a is! PipelinesLoaded || a.errorSeq != b.errorSeq),
      listener: (context, s) => showNotice(context, (s as PipelinesLoaded).error!, error: true),
      builder: (context, state) => ListView(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pipelines', style: t.headlineMedium),
                    const SizedBox(height: 6),
                    Text('Cada pipeline es un camino de venta con sus etapas.', style: t.bodyMedium),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => showPipelineEditor(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Crear pipeline'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...state.map(
            loading: (_) => [const Center(child: CircularProgressIndicator())],
            failure: (s) => [Text(s.message)],
            loaded: (s) => s.pipelines.isEmpty
                ? [Text('Aún no hay pipelines. Crea el primero.', style: t.bodyMedium)]
                : [
                    for (final p in s.pipelines)
                      _PipelineRow(
                        pipeline: p,
                        count: s.counts[p.id] ?? 0,
                        onOpen: () {
                          context.read<BoardBloc>().add(BoardPipelineSelected(p.id));
                          onOpenBoard();
                        },
                      ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _PipelineRow extends StatelessWidget {
  const _PipelineRow({required this.pipeline, required this.count, required this.onOpen});
  final Pipeline pipeline;
  final int count;
  final VoidCallback onOpen;

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar ${pipeline.name}?'),
        content: const Text('Solo se puede eliminar un pipeline sin oportunidades.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Tx.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<PipelinesBloc>().add(PipelinesDeleteRequested(pipeline.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        color: Tx.paper,
        borderRadius: BorderRadius.circular(Tx.r2),
        border: Border.all(color: Tx.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pipeline.name, style: t.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${pipeline.stages.length} etapas, $count ${count == 1 ? 'oportunidad' : 'oportunidades'}',
                  style: t.bodySmall,
                ),
                const SizedBox(height: 14),
                // El camino: etapas en orden, color por significado.
                Wrap(
                  spacing: 4,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final (i, s) in pipeline.stages.indexed) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: stageColors(s.kind).tint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(s.name,
                            style: t.labelMedium?.copyWith(color: stageColors(s.kind).strong)),
                      ),
                      if (i < pipeline.stages.length - 1)
                        const Icon(Icons.chevron_right, size: 16, color: Tx.line),
                    ],
                  ],
                ),
              ],
            ),
          ),
          TextButton(onPressed: onOpen, child: const Text('Ver tablero')),
          IconButton(
            tooltip: 'Editar etapas',
            onPressed: () => showPipelineEditor(context, pipeline: pipeline),
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Eliminar',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}
