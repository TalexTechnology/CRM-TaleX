import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/role_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/stage.dart';
import '../bloc/board/board_bloc.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.kind,
    required this.price,
    this.selected = false,
  });

  final Opportunity opportunity;
  final StageKind kind;
  final bool selected;

  /// Valor ya convertido a la moneda elegida.
  final String price;

  @override
  Widget build(BuildContext context) {
    final card = _CardBody(
      opportunity: opportunity,
      kind: kind,
      price: price,
      selected: selected,
    );
    return Draggable<Opportunity>(
      data: opportunity,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 236,
          child: Transform.rotate(
            angle: -0.025,
            child: _CardBody(
              opportunity: opportunity,
              kind: kind,
              price: price,
              lifted: true,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: .35, child: card),
      child: card,
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.opportunity,
    required this.kind,
    required this.price,
    this.selected = false,
    this.lifted = false,
  });
  final Opportunity opportunity;
  final String price;
  final StageKind kind;
  final bool selected;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = stageColors(kind);
    final o = opportunity;
    final touchedByRule =
        o.activity.isNotEmpty && o.activity.first.byAutomation != null;

    return Material(
      color: Colors.white,
      elevation: lifted ? 8 : 0,
      shadowColor: Tx.ink.withValues(alpha: .25),
      borderRadius: BorderRadius.circular(Tx.r1 + 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tx.r1 + 2),
        onTap: () =>
            context.read<BoardBloc>().add(BoardOpportunitySelected(o.id)),
        // Borde uniforme + franja de color aparte: Flutter no permite
        // esquinas redondeadas con bordes de distinto color.
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tx.r1 + 2),
            border: Border.all(
              color: selected ? c.strong : Tx.line.withValues(alpha: .7),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: c.strong),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 12, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            shortName(o.contact.name),
                            style: t.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (touchedByRule)
                          Tooltip(
                            message:
                                'Última acción: ${o.activity.first.byAutomation}',
                            child: const Icon(
                              Icons.bolt,
                              size: 15,
                              color: Tx.pulse,
                            ),
                          ),
                      ],
                    ),
                    if (o.contact.company.isNotEmpty)
                      Text(
                        o.contact.company,
                        style: t.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              // Valores largos en COP se achican en vez de desbordar.
                              final text = FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  price,
                                  style: t.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: Tx.tabular,
                                  ),
                                ),
                              );
                              // Si se ve convertido, el valor original queda a un hover.
                              return price.startsWith(o.currency)
                                  ? text
                                  : Tooltip(
                                      message:
                                          'Valor original: ${formatMoney(o.value, o.currency)}',
                                      child: text,
                                    );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (RoleScope.isAdmin(context)) ...[
                          _OwnerDot(name: o.ownerName, assigned: o.ownerId != null),
                          const SizedBox(width: 6),
                        ],
                        if (o.scheduledAt != null) ...[
                          const Icon(
                            Icons.event_outlined,
                            size: 14,
                            color: Tx.inkSoft,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            formatDay(o.scheduledAt!)
                                .split(' ')
                                .skip(1)
                                .join(' '),
                            style: t.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Iniciales del vendedor responsable (solo lo ven administradores).
class _OwnerDot extends StatelessWidget {
  const _OwnerDot({required this.name, required this.assigned});
  final String name;
  final bool assigned;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: assigned ? 'Responsable: $name' : 'Sin asignar',
        child: CircleAvatar(
          radius: 10,
          backgroundColor: assigned ? Tx.petrolTint : Tx.crimsonTint,
          child: assigned
              ? Text(initials(name), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Tx.petrol))
              : const Icon(Icons.person_off_outlined, size: 11, color: Tx.crimson),
        ),
      );
}
