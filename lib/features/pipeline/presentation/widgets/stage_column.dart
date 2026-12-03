import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/stage.dart';
import '../bloc/board/board_bloc.dart';
import 'opportunity_card.dart';

/// Columna del kanban. Recibe tarjetas arrastradas.
class StageColumnView extends StatelessWidget {
  const StageColumnView({
    super.key,
    required this.column,
    required this.maxTotal,
    required this.selectedId,
    required this.format,
    required this.priceOf,
  });

  final StageColumn column;
  final double maxTotal;
  final String? selectedId;
  final String Function(double amount) format;
  final String Function(Opportunity o) priceOf;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = stageColors(column.stage.kind);
    final share = maxTotal == 0 ? 0.0 : column.total / maxTotal;

    return DragTarget<Opportunity>(
      onWillAcceptWithDetails: (d) => d.data.stageId != column.stage.id,
      onAcceptWithDetails: (d) => context.read<BoardBloc>().add(
            BoardOpportunityMoved(opportunityId: d.data.id, toStageId: column.stage.id),
          ),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 252,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: hovering ? c.tint : Tx.paper.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(Tx.r2),
            border: Border.all(color: hovering ? c.strong : Colors.transparent, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Franja superior con el color de la etapa.
              Container(height: 3, color: c.strong),
              // Cabecera: nombre, conteo, total y barra de peso relativo.
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                color: column.stage.kind == StageKind.open ? Tx.paper : c.tint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(column.stage.name,
                              style: t.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                        CountPill(column.items.length, color: c.strong),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(format(column.total),
                        style: t.bodySmall?.copyWith(fontFeatures: Tx.tabular, color: Tx.ink)),
                    const SizedBox(height: 8),
                    Semantics(
                      label: '${(share * 100).round()}% del valor de la etapa más grande',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: share,
                          minHeight: 3,
                          color: c.strong,
                          backgroundColor: Tx.line.withValues(alpha: .6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: column.items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            hovering ? 'Suelta aquí' : 'Arrastra una oportunidad aquí',
                            textAlign: TextAlign.center,
                            style: t.bodySmall,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(8),
                        itemCount: column.items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => OpportunityCard(
                          opportunity: column.items[i],
                          kind: column.stage.kind,
                          selected: column.items[i].id == selectedId,
                          price: priceOf(column.items[i]),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
