import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/board/board_bloc.dart';
import '../widgets/new_opportunity_dialog.dart';
import '../widgets/opportunity_panel.dart';
import '../widgets/stage_column.dart';

class BoardPage extends StatelessWidget {
  const BoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BoardBloc, BoardState>(
      listenWhen: (a, b) =>
          b is BoardLoaded && b.notice != null && (a is! BoardLoaded || a.notice != b.notice),
      listener: (context, state) {
        final n = (state as BoardLoaded).notice!;
        showNotice(context, n.text, error: n.isError);
      },
      builder: (context, state) => state.map(
        loading: (_) => const Center(child: CircularProgressIndicator()),
        empty: (_) => const _EmptyBoard(),
        failure: (s) => Center(child: Text('No se pudo cargar el tablero: ${s.message}')),
        loaded: (s) => _LoadedBoard(state: s),
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Crea tu primer pipeline', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Ve a Pipelines y define las etapas de tu venta.',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
}

class _LoadedBoard extends StatelessWidget {
  const _LoadedBoard({required this.state});
  final BoardLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final columns = state.columns;
    final maxTotal = columns.fold(0.0, (m, c) => c.total > m ? c.total : m);
    final selected = state.selected;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                runSpacing: 16,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Oportunidades', style: t.headlineMedium),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Figure(label: 'En juego', value: formatMoney(state.openValue), color: Tx.petrol),
                          const SizedBox(width: 28),
                          _Figure(label: 'Ganado', value: formatMoney(state.wonValue), color: Tx.brass),
                        ],
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => showNewOpportunityDialog(context, state.pipeline),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nueva oportunidad'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 22, 32, 18),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _PipelinePicker(state: state),
                  SizedBox(
                    width: 320,
                    child: TextField(
                      onChanged: (q) => context.read<BoardBloc>().add(BoardSearchChanged(q)),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search, size: 20),
                        hintText: 'Buscar por nombre, empresa o correo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                child: ListView.separated(
                  primary: true,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                  itemCount: columns.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => StageColumnView(
                    column: columns[i],
                    maxTotal: maxTotal,
                    selectedId: state.selectedId,
                  ),
                ),
              ),
            ),
          ],
        ),
        // Panel lateral de detalle.
        if (selected != null) ...[
          Positioned.fill(
            child: GestureDetector(
              onTap: () => context.read<BoardBloc>().add(const BoardOpportunitySelected(null)),
              child: ColoredBox(color: Tx.ink.withValues(alpha: .18)),
            ),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: OpportunityPanel(
              key: ValueKey(selected.id),
              opportunity: selected,
              pipeline: state.pipeline,
            ),
          ),
        ],
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(label, style: t.bodySmall),
        const SizedBox(width: 8),
        Text(value,
            style: t.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700, fontFeatures: Tx.tabular)),
      ],
    );
  }
}

class _PipelinePicker extends StatelessWidget {
  const _PipelinePicker({required this.state});
  final BoardLoaded state;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: DropdownButtonFormField<String>(
        initialValue: state.pipelineId,
        isExpanded: true,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.account_tree_outlined, size: 19)),
        borderRadius: BorderRadius.circular(Tx.r2),
        items: [
          for (final p in state.pipelines)
            DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (id) {
          if (id != null) context.read<BoardBloc>().add(BoardPipelineSelected(id));
        },
      ),
    );
  }
}
