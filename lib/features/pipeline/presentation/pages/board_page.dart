import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../app/widgets/role_scope.dart';
import '../../../team/domain/entities/team.dart';
import '../../../team/presentation/bloc/team_bloc.dart';
import '../../../../core/utils/formatters.dart';
import '../../../currency/domain/entities/money.dart';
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
                          _Figure(label: 'En juego', value: state.format(state.openValue), color: Tx.petrol),
                          const SizedBox(width: 28),
                          _Figure(label: 'Ganado', value: state.format(state.wonValue), color: Tx.brass),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CurrencySwitch(state: state),
                      const SizedBox(width: 16),
                      FilledButton.icon(
                    onPressed: () => showNewOpportunityDialog(context, state.pipeline, state.displayCurrency),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nueva oportunidad'),
                  ),
                    ],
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
                  if (RoleScope.isAdmin(context)) _OwnerFilterPicker(state: state),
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
                    format: state.format,
                    priceOf: state.priceOf,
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

/// Moneda en la que se ven los valores + tasa editable.
class _CurrencySwitch extends StatelessWidget {
  const _CurrencySwitch({required this.state});
  final BoardLoaded state;

  Future<void> _editRate(BuildContext context) async {
    final bloc = context.read<BoardBloc>();
    final current = state.rate?.copPerUsd ?? 0;
    final controller = TextEditingController(text: current == 0 ? '' : current.toStringAsFixed(0));
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) {
        void submit() => Navigator.pop(ctx, double.tryParse(controller.text.replaceAll(RegExp(r'[^0-9.]'), '')));
        return AlertDialog(
          title: const Text('Tasa de cambio'),
          content: SizedBox(
            width: 380,
            child: FieldLabel(
              'Cuántos pesos colombianos vale 1 dólar',
              child: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => submit(),
                decoration: const InputDecoration(prefixText: '1 USD = ', suffixText: 'COP'),
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          actions: [
            OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(onPressed: submit, child: const Text('Guardar tasa')),
          ],
        );
      },
    );
    controller.dispose();
    if (value == null) return;
    bloc.add(BoardExchangeRateSubmitted(value));
  }

  @override
  Widget build(BuildContext context) {
    final rate = state.rate;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rate != null)
          Tooltip(
            message: RoleScope.isAdmin(context) ? 'Cambiar la tasa de cambio' : 'Tasa del workspace',
            child: TextButton(
              onPressed: RoleScope.isAdmin(context) ? () => _editRate(context) : null,
              style: TextButton.styleFrom(foregroundColor: Tx.inkSoft),
              child: Text('1 USD = ${formatMoney(rate.copPerUsd, 'COP')}',
                  style: const TextStyle(fontFeatures: Tx.tabular)),
            ),
          ),
        const SizedBox(width: 6),
        SegmentedButton<Currency>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: Tx.petrol,
            selectedForegroundColor: Colors.white,
            side: const BorderSide(color: Tx.line),
            visualDensity: VisualDensity.compact,
          ),
          segments: [
            for (final c in Currency.values)
              ButtonSegment(value: c, label: Text(c.code), tooltip: 'Ver valores en ${c.label.toLowerCase()}'),
          ],
          selected: {state.displayCurrency},
          onSelectionChanged: (s) => context.read<BoardBloc>().add(BoardCurrencyChanged(s.first)),
        ),
      ],
    );
  }
}

/// Administrador: filtra el tablero por vendedor.
class _OwnerFilterPicker extends StatelessWidget {
  const _OwnerFilterPicker({required this.state});
  final BoardLoaded state;

  @override
  Widget build(BuildContext context) {
    final members = context.select<TeamBloc, List<Member>>(
      (b) => b.state.maybeMap(loaded: (s) => s.members, orElse: () => const []),
    );
    final f = state.ownerFilter;
    final current = f.isAll ? '*' : (f.unassigned ? '-' : f.ownerId!);
    final unassigned = state.opportunities.where((o) => o.ownerId == null).length;
    return SizedBox(
      width: 240,
      child: DropdownButtonFormField<String>(
        key: ValueKey('filter-$current-${members.length}'),
        initialValue: current == '*' || current == '-' || members.any((m) => m.userId == current) ? current : '*',
        isExpanded: true,
        borderRadius: BorderRadius.circular(Tx.r2),
        decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline, size: 20)),
        items: [
          const DropdownMenuItem(value: '*', child: Text('Todo el equipo')),
          DropdownMenuItem(value: '-', child: Text('Sin asignar ($unassigned)')),
          for (final m in members)
            DropdownMenuItem(
              value: m.userId,
              child: Text(
                '${m.label} (${state.opportunities.where((o) => o.ownerId == m.userId).length})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) => context.read<BoardBloc>().add(BoardOwnerFilterChanged(switch (v) {
              '-' => const OwnerFilter.unassigned(),
              null || '*' => const OwnerFilter.all(),
              final id => OwnerFilter.of(id),
            })),
      ),
    );
  }
}
