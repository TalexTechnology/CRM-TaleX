import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/automation_run.dart';
import '../../domain/entities/whatsapp_draft.dart';
import '../bloc/automations_bloc.dart';

/// Ejecuciones de la regla seleccionada, en vivo.
class RunsPanel extends StatelessWidget {
  const RunsPanel({super.key, required this.runs, required this.stepCount});
  final List<AutomationRun> runs;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text('Ejecuciones', style: t.titleLarge),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text('Cada vez que la regla corre sobre una oportunidad.', style: t.bodySmall),
        ),
        const Divider(),
        if (runs.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Todavía no corre. Mueve una oportunidad a la etapa del disparador en el tablero y mírala avanzar aquí.',
              style: t.bodyMedium?.copyWith(color: Tx.inkSoft),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: runs.length,
              separatorBuilder: (_, _) => const Divider(indent: 20, endIndent: 20),
              itemBuilder: (_, i) => _RunTile(run: runs[i], stepCount: stepCount),
            ),
          ),
      ],
    );
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({required this.run, required this.stepCount});
  final AutomationRun run;
  final int stepCount;

  Color get _color => switch (run.status) {
        RunStatus.running || RunStatus.waiting => Tx.pulse,
        RunStatus.completed => Tx.petrol,
        RunStatus.stopped || RunStatus.cancelled => Tx.inkSoft,
        RunStatus.failed => Tx.crimson,
      };

  void _showDetails(BuildContext context) {
    final bloc = context.read<AutomationsBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => BlocSelector<AutomationsBloc, AutomationsState, AutomationRun>(
        bloc: bloc,
        selector: (state) => state is AutomationsLoaded
            ? state.runs.where((item) => item.id == run.id).firstOrNull ?? run
            : run,
        builder: (context, current) => AlertDialog(
          title: Text('Ejecución de ${current.contactName}'),
          scrollable: true,
          content: SizedBox(
            width: 540,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(current.status.label, style: Theme.of(context).textTheme.titleSmall),
                if (current.status == RunStatus.waiting && current.resumeAt != null)
                  _Countdown(until: current.resumeAt!),
                const Divider(height: 24),
                for (final entry in current.log)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RunLogItem(entry: entry),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final last = run.log.isEmpty ? null : run.log.last;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (run.status.isLive) const PulseDot(size: 7) else Icon(Icons.circle, size: 8, color: _color),
              const SizedBox(width: 6),
              Expanded(child: Text(run.contactName, style: t.titleSmall, overflow: TextOverflow.ellipsis)),
              Text(run.status.label, style: t.labelMedium?.copyWith(color: _color)),
              if (run.status.isLive)
                IconButton(
                  tooltip: 'Cancelar ejecución',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.read<AutomationsBloc>().add(AutomationRunCancelled(run.id)),
                  icon: const Icon(Icons.stop_circle_outlined, size: 18),
                )
              else
                const SizedBox(width: 12),
            ],
          ),
          const SizedBox(height: 8),
          // Progreso por pasos.
          Row(
            children: [
              for (var i = 0; i < stepCount; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i == stepCount - 1 ? 0 : 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: i < run.currentStep || run.status == RunStatus.completed
                          ? _color
                          : i == run.currentStep && run.status.isLive
                              ? _color.withValues(alpha: .45)
                              : Tx.line,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (run.status == RunStatus.waiting && run.resumeAt != null)
            _Countdown(until: run.resumeAt!)
          else if (last != null)
            Text(last.text, style: t.bodySmall),
          if (run.log.isNotEmpty)
            TextButton(
              onPressed: () => _showDetails(context),
              child: const Text('Ver detalle'),
            ),
          Text(formatStamp(run.startedAt.toLocal()), style: t.bodySmall?.copyWith(fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _RunLogItem extends StatelessWidget {
  const _RunLogItem({required this.entry});

  final RunLogEntry entry;

  Future<void> _openWhatsApp(BuildContext context, WhatsAppDraft draft) async {
    try {
      if (await launchUrl(draft.uri, webOnlyWindowName: '_blank')) return;
    } on Exception {
      // El borrador sigue disponible para copiarlo desde el detalle.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir WhatsApp. Puedes copiar el mensaje.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stamp = formatStamp(entry.at.toLocal());
    final draft = WhatsAppDraft.fromLog(entry.text);
    if (draft == null) return SelectableText('$stamp · ${entry.text}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$stamp · Mensaje de WhatsApp preparado'),
        SelectableText('+${draft.number}\n${draft.message}'),
        TextButton.icon(
          onPressed: () => _openWhatsApp(context, draft),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: const Text('Abrir en WhatsApp'),
        ),
      ],
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.until});
  final DateTime until;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(DateTime.now());
    final s = left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
    final text = s >= 3600
        ? '${s ~/ 3600} h ${(s % 3600) ~/ 60} min'
        : s >= 60
            ? '${s ~/ 60} min ${s % 60} s'
            : '$s s';
    return Text('Sigue en $text',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Tx.ink, fontFeatures: Tx.tabular));
  }
}
