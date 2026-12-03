import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../core/session/member_role.dart';
import '../../domain/entities/team.dart';
import '../bloc/team_bloc.dart';

/// Selector de vendedor responsable (lista del equipo).
class OwnerPicker extends StatelessWidget {
  const OwnerPicker({super.key, required this.value, required this.onChanged});

  /// uid elegido; null = sin asignar.
  final String? value;
  final ValueChanged<Member> onChanged;

  @override
  Widget build(BuildContext context) {
    final members = context.select<TeamBloc, List<Member>>(
      (b) => b.state.maybeMap(loaded: (s) => s.members, orElse: () => const []),
    );
    final known = members.any((m) => m.userId == value);
    return DropdownButtonFormField<String>(
      key: ValueKey('owner-$value-${members.length}'),
      initialValue: known ? value : null,
      isExpanded: true,
      hint: const Text('Sin asignar'),
      borderRadius: BorderRadius.circular(Tx.r2),
      items: [
        for (final m in members)
          DropdownMenuItem(
            value: m.userId,
            child: Text(
              m.role == MemberRole.sales ? m.label : '${m.label} · ${m.role.label.toLowerCase()}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (id) {
        final m = members.where((x) => x.userId == id).firstOrNull;
        if (m != null) onChanged(m);
      },
    );
  }
}
