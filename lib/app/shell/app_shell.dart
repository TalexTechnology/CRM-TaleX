import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/bloc/session_bloc.dart';
import '../../features/automation/presentation/bloc/automations_bloc.dart';
import '../../features/automation/presentation/pages/automations_page.dart';
import '../../features/pipeline/presentation/pages/board_page.dart';
import '../../features/pipeline/presentation/pages/pipelines_page.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';

enum Section {
  board('Oportunidades', 'oportunidades', Icons.view_kanban_outlined),
  pipelines('Pipelines', 'pipelines', Icons.account_tree_outlined),
  automations('Automatizaciones', 'automatizaciones', Icons.bolt_outlined);

  const Section(this.label, this.slug, this.icon);
  final String label;
  final String slug;
  final IconData icon;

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
    return Scaffold(
      body: Row(
        children: [
          _Sidebar(
            compact: compact,
            current: _section,
            onSelect: (s) => setState(() => _section = s),
          ),
          Expanded(
            child: IndexedStack(
              index: _section.index,
              children: [
                const BoardPage(),
                PipelinesPage(onOpenBoard: () => setState(() => _section = Section.board)),
                const AutomationsPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.compact, required this.current, required this.onSelect});
  final bool compact;
  final Section current;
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
            child: Text(
              compact ? 'Tx' : 'TaleX',
              textAlign: compact ? TextAlign.center : TextAlign.start,
              style: GoogleFonts.getFont(Tx.display,
                  fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -1.2, color: Colors.white),
            ),
          ),
          const SizedBox(height: 36),
          for (final s in Section.values)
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
      ready: (s) => (s.workspace.name, s.user.email),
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
