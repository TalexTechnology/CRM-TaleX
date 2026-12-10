import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/bloc/session_bloc.dart';
import '../../features/automation/presentation/bloc/automations_bloc.dart';
import '../../features/automation/presentation/pages/automations_page.dart';
import '../../features/pipeline/presentation/pages/board_page.dart';
import '../../features/pipeline/presentation/pages/pipelines_page.dart';
import '../../features/pipeline/presentation/widgets/call_actions.dart';
import '../../core/session/member_role.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../theme/tokens.dart';
import '../widgets/role_scope.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

enum Section {
  board('Oportunidades', 'oportunidades', Icons.view_kanban_outlined),
  pipelines('Pipelines', 'pipelines', Icons.account_tree_outlined, adminOnly: true),
  automations('Automatizaciones', 'automatizaciones', Icons.bolt_outlined),
  team('Equipo', 'equipo', Icons.group_outlined, adminOnly: true);

  const Section(this.label, this.slug, this.icon, {this.adminOnly = false});
  final String label;
  final String slug;
  final IconData icon;

  /// Vendedores no la ven (el servidor igual rechaza sus cambios).
  final bool adminOnly;

  static List<Section> visibleFor(MemberRole role) =>
      [for (final s in values) if (role.isAdmin || !s.adminOnly) s];

  /// Enlace directo: `?s=automatizaciones`.
  static Section fromUrl() {
    final s = Uri.base.queryParameters['s'];
    return Section.values.where((x) => x.slug == s).firstOrNull ?? Section.board;
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  Section _section = Section.fromUrl();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 1100;
    final sections = Section.visibleFor(RoleScope.roleOf(context));
    final current = sections.contains(_section) ? _section : Section.board;
    return Scaffold(
      body: Row(
        children: [
          _Sidebar(
            compact: compact,
            current: current,
            sections: sections,
            onSelect: (s) => setState(() => _section = s),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CallReminder(),
                Expanded(
                  child: IndexedStack(
                    index: sections.indexOf(current),
                    children: [
                      for (final s in sections)
                        switch (s) {
                          Section.board => const BoardPage(),
                          Section.pipelines =>
                            PipelinesPage(onOpenBoard: () => setState(() => _section = Section.board)),
                          Section.automations => const AutomationsPage(),
                          Section.team => const TeamPage(),
                        },
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.compact, required this.current, required this.sections, required this.onSelect});
  final bool compact;
  final Section current;
  final List<Section> sections;
  final ValueChanged<Section> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: compact ? 72 : 228,
      color: Tx.ink,
      padding: const EdgeInsets.fromLTRB(12, 24, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
            child: Align(
              alignment: compact ? Alignment.center : Alignment.centerLeft,
              child: compact ? Brand.mark(size: 38, onDark: true) : Brand.wordmark(height: 34, onDark: true),
            ),
          ),
          const SizedBox(height: 36),
          for (final s in sections)
            _NavItem(section: s, selected: s == current, compact: compact, onTap: () => onSelect(s)),
          const Spacer(),
          BlocBuilder<AutomationsBloc, AutomationsState>(
            builder: (context, state) {
              final live = state.maybeMap(
                loaded: (s) => s.runs.where((r) => r.status.isLive).length,
                orElse: () => 0,
              );
              final text = live == 0
                  ? 'Reglas en espera de eventos'
                  : '$live ${live == 1 ? 'regla corriendo' : 'reglas corriendo'}';
              final dot = PulseDot(active: live > 0);
              if (compact) return Tooltip(message: text, child: Center(child: dot));
              return Row(
                children: [
                  dot,
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(text, style: t.bodySmall?.copyWith(color: Colors.white70)),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 10),
          _Account(compact: compact),
        ],
      ),
    );
  }
}

/// Workspace activo + salir.
class _Account extends StatelessWidget {
  const _Account({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final session = context.watch<SessionBloc>().state;
    final (ws, email) = session.maybeMap(
      ready: (s) => (s.workspace.name, '${s.role.label} · ${s.user.email}'),
      orElse: () => ('', ''),
    );
    final out = IconButton(
      tooltip: 'Salir',
      icon: const Icon(Icons.logout, size: 18, color: Colors.white60),
      onPressed: () => context.read<SessionBloc>().add(const SessionSignOutRequested()),
    );
    if (compact) return Center(child: out);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ws, style: t.labelLarge?.copyWith(color: Colors.white), overflow: TextOverflow.ellipsis),
              Text(email, style: t.bodySmall?.copyWith(color: Colors.white54), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        out,
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.section, required this.selected, required this.compact, required this.onTap});
  final Section section;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white60;
    final item = Material(
      color: selected ? Colors.white.withValues(alpha: .1) : Colors.transparent,
      borderRadius: BorderRadius.circular(Tx.r1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Tx.r1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12, vertical: 11),
          child: Row(
            mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(section.icon, size: 20, color: color),
              if (!compact) ...[
                const SizedBox(width: 12),
                Text(section.label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: compact ? Tooltip(message: section.label, child: item) : item,
      ),
    );
  }
}
