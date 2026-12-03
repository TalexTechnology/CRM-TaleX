import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../pipeline/domain/entities/pipeline.dart';
import '../../domain/entities/automation.dart';
import '../../domain/services/template_renderer.dart';
import 'step_visuals.dart';

Future<StepType?> showStepTypePicker(BuildContext context) => showDialog<StepType>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Agregar paso'),
        contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
        children: [
          for (final t in StepType.values)
            ListTile(
              leading: Icon(t.icon, color: Tx.inkSoft),
              title: Text(t.label),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tx.r1)),
              onTap: () => Navigator.pop(ctx, t),
            ),
        ],
      ),
    );

Future<AutomationStep?> showStepEditor(
  BuildContext context, {
  required AutomationStep step,
  required Pipeline? pipeline,
}) =>
    showDialog<AutomationStep>(
      context: context,
      builder: (_) => _StepEditor(step: step, pipeline: pipeline),
    );

Future<AutomationTrigger?> showTriggerEditor(
  BuildContext context, {
  required AutomationTrigger trigger,
  required List<Pipeline> pipelines,
}) =>
    showDialog<AutomationTrigger>(
      context: context,
      builder: (_) => _TriggerEditor(trigger: trigger, pipelines: pipelines),
    );

class _StepEditor extends StatefulWidget {
  const _StepEditor({required this.step, required this.pipeline});
  final AutomationStep step;
  final Pipeline? pipeline;

  @override
  State<_StepEditor> createState() => _StepEditorState();
}

class _StepEditorState extends State<_StepEditor> {
  late final AutomationStep s = widget.step;
  late final _amount = TextEditingController(text: s is WaitStep ? '${(s as WaitStep).amount}' : '10');
  late WaitUnit _unit = s is WaitStep ? (s as WaitStep).unit : WaitUnit.minutes;
  late String _stageId = switch (s) {
    MoveStageStep(:final stageId) || ContinueIfInStageStep(:final stageId) => stageId,
    _ => widget.pipeline?.stages.first.id ?? '',
  };
  late final _text = TextEditingController(text: switch (s) {
    SendWhatsAppStep(:final template) => template,
    SendEmailStep(:final body) => body,
    _ => '',
  });
  late final _subject = TextEditingController(text: s is SendEmailStep ? (s as SendEmailStep).subject : '');

  @override
  void dispose() {
    _amount.dispose();
    _text.dispose();
    _subject.dispose();
    super.dispose();
  }

  void _insertVar(TextEditingController c, String key) {
    final token = '{{$key}}';
    final sel = c.selection;
    final at = sel.isValid ? sel.start : c.text.length;
    final end = sel.isValid ? sel.end : c.text.length;
    c.value = TextEditingValue(
      text: c.text.replaceRange(at, end, token),
      selection: TextSelection.collapsed(offset: at + token.length),
    );
  }

  AutomationStep? _build() => switch (s) {
        WaitStep() => switch (int.tryParse(_amount.text.trim())) {
            final n? when n > 0 => WaitStep(id: s.id, amount: n, unit: _unit),
            _ => null,
          },
        ContinueIfInStageStep() => ContinueIfInStageStep(id: s.id, stageId: _stageId),
        MoveStageStep() => MoveStageStep(id: s.id, stageId: _stageId),
        SendWhatsAppStep() => _text.text.trim().isEmpty
            ? null
            : SendWhatsAppStep(id: s.id, template: _text.text.trim()),
        SendEmailStep() => _text.text.trim().isEmpty || _subject.text.trim().isEmpty
            ? null
            : SendEmailStep(id: s.id, subject: _subject.text.trim(), body: _text.text.trim()),
      };

  void _done() {
    final built = _build();
    if (built == null) {
      showNotice(context, 'Completa los campos del paso.', error: true);
      return;
    }
    Navigator.pop(context, built);
  }

  Widget _stagePicker() => DropdownButtonFormField<String>(
        initialValue: widget.pipeline?.stageById(_stageId) != null ? _stageId : null,
        isExpanded: true,
        borderRadius: BorderRadius.circular(Tx.r2),
        items: [
          for (final st in widget.pipeline?.stages ?? const [])
            DropdownMenuItem(value: st.id, child: Text(st.name)),
        ],
        onChanged: (v) => setState(() => _stageId = v ?? _stageId),
      );

  Widget _variables(TextEditingController c) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final e in templateVariables.entries)
            ActionChip(
              label: Text(e.value),
              tooltip: 'Inserta {{${e.key}}}',
              onPressed: () => _insertVar(c, e.key),
              visualDensity: VisualDensity.compact,
              side: const BorderSide(color: Tx.line),
              backgroundColor: Colors.white,
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final v = stepVisual(s, widget.pipeline);
    final body = switch (s) {
      WaitStep() => Row(
          children: [
            SizedBox(
              width: 110,
              child: TextField(
                controller: _amount,
                autofocus: true,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontFeatures: Tx.tabular),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<WaitUnit>(
                initialValue: _unit,
                borderRadius: BorderRadius.circular(Tx.r2),
                items: [
                  for (final u in WaitUnit.values) DropdownMenuItem(value: u, child: Text(u.plural)),
                ],
                onChanged: (u) => setState(() => _unit = u ?? _unit),
              ),
            ),
          ],
        ),
      ContinueIfInStageStep() => FieldLabel(
          'Si la oportunidad ya salió de esta etapa, la regla se detiene',
          child: _stagePicker(),
        ),
      MoveStageStep() => FieldLabel('Etapa destino', child: _stagePicker()),
      SendWhatsAppStep() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FieldLabel('Mensaje',
                child: TextField(controller: _text, autofocus: true, minLines: 4, maxLines: 8)),
            const SizedBox(height: 10),
            _variables(_text),
          ],
        ),
      SendEmailStep() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FieldLabel('Asunto', child: TextField(controller: _subject, autofocus: true)),
            const SizedBox(height: 14),
            FieldLabel('Cuerpo', child: TextField(controller: _text, minLines: 4, maxLines: 8)),
            const SizedBox(height: 10),
            _variables(_text),
          ],
        ),
    };

    return AlertDialog(
      title: Row(
        children: [
          Icon(v.icon, color: v.color),
          const SizedBox(width: 12),
          Text(v.kind),
        ],
      ),
      content: SizedBox(width: 480, child: body),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _done, child: const Text('Listo')),
      ],
    );
  }
}

class _TriggerEditor extends StatefulWidget {
  const _TriggerEditor({required this.trigger, required this.pipelines});
  final AutomationTrigger trigger;
  final List<Pipeline> pipelines;

  @override
  State<_TriggerEditor> createState() => _TriggerEditorState();
}

class _TriggerEditorState extends State<_TriggerEditor> {
  late String _pipelineId = widget.trigger.pipelineId;
  late bool _onStage = widget.trigger is StageEnteredTrigger;
  late String? _stageId = switch (widget.trigger) {
    StageEnteredTrigger(:final stageId) => stageId,
    _ => null,
  };

  Pipeline? get _pipeline => widget.pipelines.where((p) => p.id == _pipelineId).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final p = _pipeline;
    final stageValid = p?.stageById(_stageId ?? '') != null;
    return AlertDialog(
      title: const Text('Disparador'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(
              'Pipeline',
              child: DropdownButtonFormField<String>(
                initialValue: _pipelineId,
                isExpanded: true,
                borderRadius: BorderRadius.circular(Tx.r2),
                items: [
                  for (final p in widget.pipelines) DropdownMenuItem(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) => setState(() {
                  _pipelineId = v ?? _pipelineId;
                  _stageId = null;
                }),
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Etapa cambiada a'), icon: Icon(Icons.swap_horiz)),
                ButtonSegment(value: false, label: Text('Oportunidad creada'), icon: Icon(Icons.add)),
              ],
              selected: {_onStage},
              onSelectionChanged: (s) => setState(() => _onStage = s.first),
            ),
            if (_onStage) ...[
              const SizedBox(height: 16),
              FieldLabel(
                'Etapa',
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_pipelineId),
                  initialValue: stageValid ? _stageId : null,
                  isExpanded: true,
                  hint: const Text('Elige la etapa'),
                  borderRadius: BorderRadius.circular(Tx.r2),
                  items: [
                    for (final s in p?.stages ?? const [])
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (v) => setState(() => _stageId = v),
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: _onStage && !stageValid
              ? null
              : () => Navigator.pop(
                    context,
                    _onStage
                        ? StageEnteredTrigger(pipelineId: _pipelineId, stageId: _stageId!)
                        : OpportunityCreatedTrigger(pipelineId: _pipelineId),
                  ),
          child: const Text('Listo'),
        ),
      ],
    );
  }
}
