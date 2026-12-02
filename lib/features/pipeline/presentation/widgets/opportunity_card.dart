import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/stage.dart';
import '../bloc/board/board_bloc.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.kind,
    this.selected = false,
  });

  final Opportunity opportunity;
  final StageKind kind;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final card = _CardBody(opportunity: opportunity, kind: kind, selected: selected);
    return Draggable<Opportunity>(
      data: opportunity,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 236,
          child: Transform.rotate(angle: -0.025, child: _CardBody(opportunity: opportunity, kind: kind, lifted: true)),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: card),
      child: card,
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.opportunity, required this.kind, this.selected = false, this.lifted = false});
  final Opportunity opportunity;
  final StageKind kind;
  final bool selected;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = stageColors(kind);
    final o = opportunity;
    final touchedByRule = o.activity.isNotEmpty && o.activity.first.byAutomation != null;

    return Material(
      color: Colors.white,
      elevation: lifted ? 8 : 0,
      shadowColor: Tx.ink.withValues(alpha: .25),
      borderRadius: BorderRadius.circular(Tx.r1 + 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tx.r1 + 2),
        onTap: () => context.read<BoardBloc>().add(BoardOpportunitySelected(o.id)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tx.r1 + 2),
            border: Border(
              left: BorderSide(color: c.strong, width: 3),
              top: BorderSide(color: selected ? c.strong : Tx.line.withValues(alpha: .7)),
              right: BorderSide(color: selected ? c.strong : Tx.line.withValues(alpha: .7)),
              bottom: BorderSide(color: selected ? c.strong : Tx.line.withValues(alpha: .7)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(shortName(o.contact.name),
                        style: t.titleSmall, overflow: TextOverflow.ellipsis),
                  ),
                  if (touchedByRule)
                    Tooltip(
                      message: 'Última acción: ${o.activity.first.byAutomation}',
                      child: const Icon(Icons.bolt, size: 15, color: Tx.pulse),
                    ),
                ],
              ),
              if (o.contact.company.isNotEmpty)
                Text(o.contact.company, style: t.bodySmall, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(formatMoney(o.value, o.currency),
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontFeatures: Tx.tabular)),
                  const Spacer(),
                  if (o.scheduledAt != null) ...[
                    const Icon(Icons.event_outlined, size: 14, color: Tx.inkSoft),
                    const SizedBox(width: 3),
                    Text(formatDay(o.scheduledAt!).split(' ').skip(1).join(' '), style: t.bodySmall),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
