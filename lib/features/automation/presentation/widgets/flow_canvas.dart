import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../core/utils/id.dart';
import '../../../pipeline/domain/entities/call_stage.dart';
import '../../../pipeline/domain/entities/pipeline.dart';
import '../../domain/entities/automation.dart';
import '../../domain/entities/automation_run.dart';
import '../../domain/services/template_renderer.dart';
import '../bloc/automations_bloc.dart';
import 'step_editor_dialog.dart';
import 'step_visuals.dart';

/// Lienzo vertical: disparador, pasos y conectores con "+".
/// Cada paso muestra cuántas ejecuciones están paradas en él ahora.
class FlowCanvas extends StatelessWidget {
  const FlowCanvas({super.key, required this.draft, required this.pipelines, required this.runs});
  final Automation draft;
  final List<Pipeline> pipelines;
  final List<AutomationRun> runs;

  Pipeline? get _pipeline =>
      pipelines.where((p) => p.id == draft.trigger.pipelineId).firstOrNull;

  void _emit(BuildContext context, Automation a) =>
      context.read<AutomationsBloc>().add(AutomationDraftChanged(a));

  Future<void> _insert(BuildContext context, int at) async {
    final type = await showStepTypePicker(context);
    if (type == null || !context.mounted) return;
    final p = _pipeline;
    final firstStage = p?.stages.first.id ?? '';
    final followsMissedCall = p != null &&
        draft.trigger is StageEnteredTrigger &&
        (draft.trigger as StageEnteredTrigger).stageId == CallStage.missed.inPipeline(p)?.id;
    final step = switch (type) {
      StepType.wait => WaitStep(id: newId(), amount: 10),
      StepType.condition => ContinueIfInStageStep(id: newId(), stageId: firstStage),
      StepType.whatsapp => SendWhatsAppStep(id: newId(), template: 'Hola {{nombre}}, '),
      StepType.email => SendEmailStep(
          id: newId(),
          subject: followsMissedCall ? rescheduleEmailSubject : defaultEmailSubject,
          body: followsMissedCall ? rescheduleEmailBody : defaultEmailBody,
        ),
      StepType.move => MoveStageStep(id: newId(), stageId: firstStage),
    };
    final edited = await showStepEditor(
      context,
      step: step,
      pipeline: p,
      senderName: context.read<AutomationsBloc>().emailSenderName,
      emailPreferences: step is SendEmailStep
          ? context.read<AutomationsBloc>().emailPreferences
          : null,
      usePersonalDefault: true,
      contacts: step is SendEmailStep && p != null
          ? context.read<AutomationsBloc>().watchEmailContacts(p.id)
          : null,
    );
    if (edited == null || !context.mounted) return;
    _emit(context, draft.copyWith(steps: [...draft.steps]..insert(at, edited)));
  }

  Future<void> _edit(BuildContext context, int i) async {
    final step = draft.steps[i];
    final pipeline = _pipeline;
    final edited = await showStepEditor(
      context,
      step: step,
      pipeline: pipeline,
      senderName: context.read<AutomationsBloc>().emailSenderName,
      emailPreferences: step is SendEmailStep
          ? context.read<AutomationsBloc>().emailPreferences
          : null,
      contacts: step is SendEmailStep && pipeline != null
          ? context.read<AutomationsBloc>().watchEmailContacts(pipeline.id)
          : null,
    );
    if (edited == null || !context.mounted) return;
    _emit(context, draft.copyWith(steps: [...draft.steps]..[i] = edited));
  }

  void _moveStep(BuildContext context, int i, int delta) {
    final list = [...draft.steps];
    final item = list.removeAt(i);
    list.insert(i + delta, item);
    _emit(context, draft.copyWith(steps: list));
  }

  Future<void> _editTrigger(BuildContext context) async {
    final t = await showTriggerEditor(context, trigger: draft.trigger, pipelines: pipelines);
    if (t == null || !context.mounted) return;
    _emit(context, draft.copyWith(trigger: t));
  }

  @override
  Widget build(BuildContext context) {
    final p = _pipeline;
    final live = runs.where((r) => r.status.isLive).toList();
    final steps = draft.steps;

    return Column(
      children: [
        _FlowNode(
          visual: triggerVisual(draft.trigger, p),
          emphasis: true,
          onTap: () => _editTrigger(context),
          trailing: runs.isEmpty
              ? null
              : Text('${runs.length} ${runs.length == 1 ? 'vez' : 'veces'}',
                  style: Theme.of(context).textTheme.bodySmall),
        ),
        for (var i = 0; i < steps.length; i++) ...[
          _Connector(onAdd: () => _insert(context, i)),
          _FlowNode(
            visual: stepVisual(steps[i], p),
            liveHere: live.where((r) => r.currentStep == i).length,
            onTap: () => _edit(context, i),
            menu: PopupMenuButton<String>(
              tooltip: 'Más acciones',
              icon: const Icon(Icons.more_horiz, size: 20),
              onSelected: (v) => switch (v) {
                'up' => _moveStep(context, i, -1),
                'down' => _moveStep(context, i, 1),
                _ => _emit(context, draft.copyWith(steps: [...steps]..removeAt(i))),
              },
              itemBuilder: (_) => [
                if (i > 0) const PopupMenuItem(value: 'up', child: Text('Subir')),
                if (i < steps.length - 1) const PopupMenuItem(value: 'down', child: Text('Bajar')),
                const PopupMenuItem(value: 'delete', child: Text('Quitar paso')),
              ],
            ),
          ),
        ],
        _Connector(onAdd: () => _insert(context, steps.length)),
        const _EndCap(),
      ],
    );
  }
}

class _FlowNode extends StatelessWidget {
  const _FlowNode({
    required this.visual,
    required this.onTap,
    this.emphasis = false,
    this.liveHere = 0,
    this.menu,
    this.trailing,
  });

  final StepVisual visual;
  final VoidCallback onTap;
  final bool emphasis;
  final int liveHere;
  final Widget? menu;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final active = liveHere > 0;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Tx.r2 + 2),
          border: Border.all(
            color: active ? Tx.pulse : (emphasis ? Tx.petrol : Tx.line),
            width: active || emphasis ? 2 : 1,
          ),
          boxShadow: [
            if (active) BoxShadow(color: Tx.pulse.withValues(alpha: .22), blurRadius: 18, spreadRadius: 1),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Tx.r2 + 2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: visual.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(Tx.r2),
                    ),
                    child: Icon(visual.icon, color: visual.color, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(visual.kind, style: t.bodySmall),
                        const SizedBox(height: 2),
                        Text(
                          visual.detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  if (active)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Tooltip(
                        message: '$liveHere ${liveHere == 1 ? 'oportunidad está' : 'oportunidades están'} en este paso ahora',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PulseDot(size: 7),
                            Text('$liveHere',
                                style: t.titleSmall?.copyWith(color: Tx.pulse, fontFeatures: Tx.tabular)),
                          ],
                        ),
                      ),
                    ),
                  ?trailing,
                  ?menu,
                  if (menu == null) const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 2, color: Tx.ink.withValues(alpha: .55)),
            Material(
              color: Colors.white,
              shape: const CircleBorder(side: BorderSide(color: Tx.line)),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onAdd,
                child: const Tooltip(
                  message: 'Agregar paso aquí',
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.add, size: 18, color: Tx.inkSoft),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _EndCap extends StatelessWidget {
  const _EndCap();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Tx.ink,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('Fin',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white)),
      );
}
