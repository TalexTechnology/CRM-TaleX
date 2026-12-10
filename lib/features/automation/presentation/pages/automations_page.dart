import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../domain/entities/automation.dart';
import '../bloc/automations_bloc.dart';
import '../widgets/flow_canvas.dart';
import '../widgets/runs_panel.dart';
import '../widgets/step_visuals.dart';

class AutomationsPage extends StatelessWidget {
  const AutomationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AutomationsBloc, AutomationsState>(
      listenWhen: (a, b) =>
          b is AutomationsLoaded && b.notice != null && (a is! AutomationsLoaded || a.notice != b.notice),
      listener: (context, s) {
        final n = (s as AutomationsLoaded).notice!;
        showNotice(context, n.text, error: n.isError);
      },
      builder: (context, state) => state.map(
        loading: (_) => const Center(child: CircularProgressIndicator()),
        failure: (s) => Center(child: Text(s.message)),
        loaded: (s) => _Loaded(state: s),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state});
  final AutomationsLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bloc = context.read<AutomationsBloc>();
    final wide = MediaQuery.sizeOf(context).width >= 1320;
    final draft = state.draft;
    final runs = draft == null ? const <Never>[] : state.runsOf(draft.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 20),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Automatizaciones', style: t.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    bloc.previewEmails
                        ? 'Simulación de correo activa. Revisa el mensaje en Ejecuciones.'
                        : 'Reglas que actúan solas cuando una oportunidad cambia.',
                    style: t.bodyMedium,
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Tooltip(
                    message: 'Para probar: cada minuto de espera dura un segundo.',
                    child: Row(
                      children: [
                        Text('Esperas aceleradas', style: t.labelLarge),
                        const SizedBox(width: 8),
                        Switch(
                          value: state.fastWaits,
                          onChanged: (_) => bloc.add(const AutomationFastWaitsToggled()),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<int>(
                    tooltip: 'Plantillas de prueba',
                    onSelected: (minutes) =>
                        bloc.add(AutomationCreated(testDelayMinutes: minutes)),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0, child: Text('Correo inmediato')),
                      PopupMenuItem(value: 1, child: Text('Correo tras un minuto')),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Plantillas de prueba'),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => bloc.add(const AutomationCreated()),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nueva automatización'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Tx.paper,
                borderRadius: BorderRadius.circular(Tx.r3),
                border: Border.all(color: Tx.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 280, child: _AutomationList(state: state)),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: draft == null
                        ? Center(child: Text('Crea una automatización para empezar.', style: t.bodyMedium))
                        : _Editor(state: state, draft: draft, showRuns: !wide),
                  ),
                  if (wide && draft != null) ...[
                    const VerticalDivider(width: 1),
                    SizedBox(width: 340, child: RunsPanel(runs: runs, stepCount: draft.steps.length)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AutomationList extends StatelessWidget {
  const _AutomationList({required this.state});
  final AutomationsLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = [
      ...state.automations,
      if (state.draftIsNew && state.draft != null) state.draft!,
    ];
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        for (final a in items)
          Builder(builder: (context) {
            final selected = a.id == state.selectedId;
            final live = state.liveRunsOf(a.id);
            final p = state.pipelineOf(a);
            final active = selected && state.draft != null ? state.draft!.active : a.active;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: selected ? Tx.petrolTint : Colors.transparent,
                borderRadius: BorderRadius.circular(Tx.r2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(Tx.r2),
                  onTap: () => context.read<AutomationsBloc>().add(AutomationSelected(a.id)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      selected && state.draft != null ? state.draft!.name : a.name,
                                      style: t.titleSmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (live > 0) ...[
                                    const SizedBox(width: 4),
                                    const PulseDot(size: 6),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                triggerVisual(a.trigger, p).detail,
                                style: t.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: active,
                          onChanged: (_) => context.read<AutomationsBloc>().add(AutomationToggled(a.id)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.state, required this.draft, required this.showRuns});
  final AutomationsLoaded state;
  final Automation draft;
  final bool showRuns;

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar ${draft.name}?'),
        content: const Text('Las ejecuciones en curso terminan su paso actual y no siguen.'),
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
      context.read<AutomationsBloc>().add(AutomationDeleteRequested(draft.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bloc = context.read<AutomationsBloc>();
    final runs = state.runsOf(draft.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('name-${draft.id}'),
                  initialValue: draft.name,
                  style: t.titleLarge,
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    hintText: 'Nombre de la automatización',
                  ),
                  onChanged: (v) => bloc.add(AutomationDraftChanged(draft.copyWith(name: v))),
                ),
              ),
              if (state.dirty) ...[
                TextButton(
                  onPressed: () => bloc.add(const AutomationDraftDiscarded()),
                  child: const Text('Descartar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => bloc.add(const AutomationSaveRequested()),
                  child: Text(state.draftIsNew ? 'Crear automatización' : 'Guardar cambios'),
                ),
              ],
              IconButton(
                tooltip: 'Eliminar automatización',
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
        ),
        const Divider(),
        if (!draft.active)
          Container(
            color: Tx.brassTint,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text('En pausa. No corre hasta que la actives.',
                style: t.bodySmall?.copyWith(color: Tx.ink)),
          ),
        Expanded(
          child: CustomPaint(
            painter: const DotGridPainter(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
              children: [
                Center(
                  child: FlowCanvas(draft: draft, pipelines: state.pipelines, runs: runs),
                ),
                if (showRuns) ...[
                  const SizedBox(height: 32),
                  Container(
                    height: 420,
                    decoration: BoxDecoration(
                      color: Tx.paper,
                      borderRadius: BorderRadius.circular(Tx.r2),
                      border: Border.all(color: Tx.line),
                    ),
                    child: RunsPanel(runs: runs, stepCount: draft.steps.length),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
