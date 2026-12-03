import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../core/session/member_role.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../domain/entities/team.dart';
import '../bloc/team_bloc.dart';

/// Equipo: invitar vendedores, cambiar roles, sacar personas.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamBloc, TeamState>(
      listenWhen: (a, b) => b is TeamLoaded && b.notice != null && (a is! TeamLoaded || a.notice != b.notice),
      listener: (context, state) {
        final n = (state as TeamLoaded).notice!;
        showNotice(context, n.text, error: n.isError);
      },
      builder: (context, state) => state.map(
        loading: (_) => const Center(child: CircularProgressIndicator()),
        failure: (s) => Center(child: Text('No se pudo cargar el equipo: ${s.message}')),
        loaded: (s) => _TeamView(state: s),
      ),
    );
  }
}

class _TeamView extends StatelessWidget {
  const _TeamView({required this.state});
  final TeamLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final me = context.select<SessionBloc, String>(
      (b) => b.state.maybeMap(ready: (s) => s.user.uid, orElse: () => ''),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      children: [
        Text('Equipo', style: t.headlineMedium),
        const SizedBox(height: 6),
        Text('Todos comparten los mismos pipelines. Cada vendedor ve solo sus leads; '
            'administradores y propietario ven todos y los asignan.',
            style: t.bodyMedium?.copyWith(color: Tx.inkSoft)),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InviteCard(busy: state.busy),
              const SizedBox(height: 28),
              Text('MIEMBROS · ${state.members.length}',
                  style: t.labelSmall?.copyWith(color: Tx.inkSoft, letterSpacing: 1.2)),
              const SizedBox(height: 10),
              _Card(
                children: [
                  for (final m in state.members) _MemberRow(member: m, isMe: m.userId == me, busy: state.busy),
                ],
              ),
              if (state.invitations.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text('INVITACIONES PENDIENTES · ${state.invitations.length}',
                    style: t.labelSmall?.copyWith(color: Tx.inkSoft, letterSpacing: 1.2)),
                const SizedBox(height: 10),
                _Card(
                  children: [
                    for (final i in state.invitations) _InvitationRow(invitation: i, busy: state.busy),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Tx.line),
          borderRadius: BorderRadius.circular(Tx.r2),
        ),
        child: Column(
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Tx.fog),
              c,
            ],
          ],
        ),
      );
}

class _InviteCard extends StatefulWidget {
  const _InviteCard({required this.busy});
  final bool busy;

  @override
  State<_InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<_InviteCard> {
  final _email = TextEditingController();
  MemberRole _role = MemberRole.sales;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_email.text.trim().isEmpty) return;
    context.read<TeamBloc>().add(TeamInviteRequested(email: _email.text, role: _role));
    _email.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Tx.petrolTint, borderRadius: BorderRadius.circular(Tx.r2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Invitar a alguien', style: t.titleMedium),
          const SizedBox(height: 4),
          Text('La persona crea su cuenta con este correo, lo verifica y pulsa "Unirme".',
              style: t.bodySmall),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  onSubmitted: (_) => widget.busy ? null : _submit(),
                  decoration: const InputDecoration(
                    hintText: 'correo@empresa.com',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              SegmentedButton<MemberRole>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: Tx.petrol,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Tx.line),
                ),
                segments: [
                  for (final r in [MemberRole.sales, MemberRole.admin])
                    ButtonSegment(value: r, label: Text(r.label), tooltip: r.description),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              FilledButton.icon(
                onPressed: widget.busy ? null : _submit,
                icon: const Icon(Icons.person_add_alt, size: 18),
                label: const Text('Invitar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge(this.role);
  final MemberRole role;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (role) {
      MemberRole.owner => (Tx.brassTint, Tx.brass),
      MemberRole.admin => (Tx.petrolTint, Tx.petrol),
      MemberRole.sales => (Tx.fog, Tx.inkSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(role.label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.isMe, required this.busy});
  final Member member;
  final bool isMe;
  final bool busy;

  Future<void> _confirmRemove(BuildContext context) async {
    final bloc = context.read<TeamBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Sacar a ${member.label}?'),
        content: const Text('Pierde el acceso al workspace. Sus leads se quedan y puedes reasignarlos.'),
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Tx.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sacar'),
          ),
        ],
      ),
    );
    if (ok == true) bloc.add(TeamMemberRemoved(member));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final editable = member.role != MemberRole.owner && !isMe;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: Tx.fog,
            child: Text(initials(member.label), style: t.labelMedium?.copyWith(color: Tx.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isMe ? '${member.label} (tú)' : member.label, style: t.titleSmall),
                Text(member.email, style: t.bodySmall),
              ],
            ),
          ),
          if (!editable)
            _RoleBadge(member.role)
          else ...[
            PopupMenuButton<MemberRole>(
              enabled: !busy,
              tooltip: 'Cambiar rol',
              initialValue: member.role,
              onSelected: (r) {
                if (r != member.role) context.read<TeamBloc>().add(TeamRoleChanged(member, r));
              },
              itemBuilder: (_) => [
                for (final r in [MemberRole.sales, MemberRole.admin])
                  PopupMenuItem(
                    value: r,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.label),
                      subtitle: Text(r.description),
                    ),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [_RoleBadge(member.role), const Icon(Icons.arrow_drop_down, size: 18)],
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Sacar del equipo',
              onPressed: busy ? null : () => _confirmRemove(context),
              icon: const Icon(Icons.person_remove_outlined, size: 19, color: Tx.inkSoft),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({required this.invitation, required this.busy});
  final Invitation invitation;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.mail_outline, size: 18, color: Tx.inkSoft),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(invitation.email, style: t.titleSmall),
                Text('Invitado ${formatDay(invitation.createdAt)}', style: t.bodySmall),
              ],
            ),
          ),
          _RoleBadge(invitation.role),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Cancelar invitación',
            onPressed: busy ? null : () => context.read<TeamBloc>().add(TeamInvitationRevoked(invitation.email)),
            icon: const Icon(Icons.close, size: 18, color: Tx.inkSoft),
          ),
        ],
      ),
    );
  }
}
