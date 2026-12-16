import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../pipeline/domain/entities/opportunity.dart';
import '../../../pipeline/domain/entities/pipeline.dart';
import '../../domain/entities/automation.dart';
import '../../domain/repositories/email_template_preferences.dart';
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
  String? senderName,
  Stream<List<Opportunity>>? contacts,
  EmailTemplatePreferences? emailPreferences,
  bool usePersonalDefault = false,
}) =>
    showDialog<AutomationStep>(
      context: context,
      builder: (_) => _StepEditor(
        step: step,
        pipeline: pipeline,
        senderName: senderName,
        contacts: contacts,
        emailPreferences: emailPreferences,
        usePersonalDefault: usePersonalDefault,
      ),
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
  const _StepEditor({
    required this.step,
    required this.pipeline,
    this.senderName,
    this.contacts,
    this.emailPreferences,
    required this.usePersonalDefault,
  });
  final AutomationStep step;
  final Pipeline? pipeline;
  final String? senderName;
  final Stream<List<Opportunity>>? contacts;
  final EmailTemplatePreferences? emailPreferences;
  final bool usePersonalDefault;

  @override
  State<_StepEditor> createState() => _StepEditorState();
}

enum _EmailType {
  custom(),
  reschedule(EmailPreset.reschedule),
  recontact(EmailPreset.recontact);

  const _EmailType([this.preset]);
  final EmailPreset? preset;
  String get label => preset?.label ?? 'Personalizado';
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
    SendEmailStep(:final body) => readableEmailTemplate(body),
    _ => '',
  });
  late final _subject = TextEditingController(text: switch (s) {
    SendEmailStep(:final subject) => readableEmailTemplate(subject),
    _ => '',
  });
  Map<EmailPreset, String> _personalContents = {};
  bool _loadingPreferences = false;
  bool _preferencesFailed = false;
  late _EmailType _emailType = _matchingEmailType();
  String? _previewContactId;

  @override
  void initState() {
    super.initState();
    if (widget.step is SendEmailStep) _loadEmailPreferences();
  }

  _EmailType _matchingEmailType() {
    final subject = parseReadableEmailTemplate(_subject.text);
    final body = parseReadableEmailTemplate(_text.text);
    return _EmailType.values.where((type) {
      final preset = type.preset;
      return preset != null && preset.subject == subject &&
          (preset.bodyWith(null) == body || preset.bodyWith(_personalContents[preset]) == body);
    }).firstOrNull ?? _EmailType.custom;
  }

  Future<void> _loadEmailPreferences() async {
    final preferences = widget.emailPreferences;
    if (preferences == null) return;
    setState(() {
      _loadingPreferences = true;
      _preferencesFailed = false;
    });
    try {
      final contents = await preferences.read();
      if (!mounted) return;
      setState(() {
        _personalContents = Map.of(contents);
        _emailType = _matchingEmailType();
        _loadingPreferences = false;
      });
      final preset = _emailType.preset;
      if (widget.usePersonalDefault && preset != null && contents.containsKey(preset)) {
        _setEmailType(_emailType);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _preferencesFailed = true;
        _loadingPreferences = false;
      });
    }
  }

  void _setEmailType(_EmailType? type) {
    if (type == null) return;
    setState(() => _emailType = type);
    final preset = type.preset;
    if (preset == null) return;
    _subject.text = readableEmailTemplate(preset.subject);
    _text.text = readableEmailTemplate(preset.bodyWith(_personalContents[preset]));
  }

  void _markEmailAsCustom() {
    if (_emailType != _EmailType.custom) {
      setState(() => _emailType = _EmailType.custom);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _text.dispose();
    _subject.dispose();
    super.dispose();
  }

  void _insertVar(TextEditingController c, String key) {
    final token = s is SendEmailStep ? '«${emailTemplateVariables[key]}»' : '{{$key}}';
    final sel = c.selection;
    final at = sel.isValid ? sel.start : c.text.length;
    final end = sel.isValid ? sel.end : c.text.length;
    c.value = TextEditingValue(
      text: c.text.replaceRange(at, end, token),
      selection: TextSelection.collapsed(offset: at + token.length),
    );
    if (s is SendEmailStep) _markEmailAsCustom();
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
        SendEmailStep() => _buildEmail(),
      };

  SendEmailStep? _buildEmail() {
    final subject = parseReadableEmailTemplate(_subject.text.trim());
    final body = parseReadableEmailTemplate(_text.text.trim());
    if (!isEmailTemplateValid(subject, body)) return null;
    return SendEmailStep(id: s.id, subject: subject, body: body);
  }

  Widget _messagePreview(BuildContext context) => StreamBuilder<List<Opportunity>>(
    stream: widget.contacts,
    builder: (_, snapshot) {
      final contacts = snapshot.data ?? const [];
      final selected = contacts.where((o) => o.id == _previewContactId).firstOrNull ??
          contacts.firstOrNull;
      final pipeline = widget.pipeline;
      final sender = widget.senderName ?? 'Nombre de quien creó la oportunidad';
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Tx.line),
          borderRadius: BorderRadius.circular(Tx.r2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s is SendEmailStep ? 'Vista previa del correo' : 'Vista previa de WhatsApp',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            if (selected == null || pipeline == null)
              Text(snapshot.hasError
                  ? 'No se pudieron cargar los contactos.'
                  : snapshot.connectionState == ConnectionState.waiting
                      ? 'Cargando contactos…'
                      : 'Agrega una oportunidad al pipeline para ver la vista previa.')
            else ...[
              FieldLabel(
                'Contacto para la vista previa',
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selected.id,
                  items: [
                    for (final o in contacts)
                      DropdownMenuItem(
                        value: o.id,
                        child: Text(o.contact.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) => setState(() => _previewContactId = id),
                ),
              ),
              const Divider(),
              ListenableBuilder(
                listenable: s is SendEmailStep ? Listenable.merge([_subject, _text]) : _text,
                builder: (_, _) {
                  if (s is SendWhatsAppStep) {
                    final message = renderTemplate(_text.text.trim(), selected, pipeline).trim();
                    return message.isEmpty
                        ? const Text('Escribe un mensaje.')
                        : SelectableText(message);
                  }
                  final draft = _buildEmail();
                  if (draft == null) return const Text('Completa el asunto y el mensaje.');
                  final subject = renderTemplate(draft.subject, selected, pipeline, senderName: sender);
                  final body = renderEmailBody(draft.body, selected, pipeline, senderName: sender);
                  final address = selected.contact.email.trim();
                  final to = address.isEmpty ? 'correo sin registrar' : address;
                  return SelectableText(
                    'De: $sender\nPara: ${selected.contact.name} <$to>\n'
                    'Asunto: $subject\n\n$body',
                  );
                },
              ),
            ],
          ],
        ),
      );
    },
  );

  List<Widget> _emailFields() => [
        FieldLabel(
          'Tipo de correo',
          child: DropdownButton<_EmailType>(
            value: _emailType,
            isExpanded: true,
            items: [
              for (final type in _EmailType.values)
                DropdownMenuItem(value: type, child: Text(type.label)),
            ],
            onChanged: _loadingPreferences ? null : _setEmailType,
          ),
        ),
        if (_preferencesFailed)
          TextButton(
            onPressed: _loadEmailPreferences,
            child: const Text('No se cargaron tus plantillas. Reintentar'),
          ),
        const SizedBox(height: 14),
        FieldLabel('Asunto', child: TextField(
          controller: _subject,
          onChanged: (_) => _markEmailAsCustom(),
        )),
        const SizedBox(height: 14),
      ];

  Widget _messageEditor(BuildContext context, {required bool wide}) {
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (s is SendEmailStep) ..._emailFields(),
        FieldLabel(
          'Mensaje',
          child: TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            onChanged: s is SendEmailStep ? (_) => _markEmailAsCustom() : null,
          ),
        ),
        const SizedBox(height: 10),
        _variables(_text),
        if (s is SendWhatsAppStep) ...[
          const SizedBox(height: 14),
          const Text(
            'Guarda el número de WhatsApp del contacto con el código de país, '
            'por ejemplo +57. Luego abre el mensaje desde Ejecuciones y envíalo '
            'con la cuenta que tengas abierta en WhatsApp.',
          ),
        ],
      ],
    );
    final preview = _messagePreview(context);
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: fields), const SizedBox(width: 20), Expanded(child: preview)],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [fields, const SizedBox(height: 16), preview],
    );
  }

  void _done() {
    final built = _build();
    if (built == null) {
      final message = s is SendEmailStep
          ? 'Revisa el asunto (hasta 200 caracteres) y el mensaje (hasta 10.000). Usa los botones para insertar datos del contacto.'
          : 'Completa los campos del paso.';
      showNotice(context, message, error: true);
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
          for (final e in (s is SendEmailStep ? emailTemplateVariables : templateVariables).entries)
            ActionChip(
              label: Text(e.value),
              tooltip: 'Insertar ${e.value.toLowerCase()}',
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
    final wideMessage = (s is SendEmailStep || s is SendWhatsAppStep) &&
        MediaQuery.sizeOf(context).width >= 950;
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
      SendWhatsAppStep() || SendEmailStep() => _messageEditor(context, wide: wideMessage),
    };

    return AlertDialog(
      title: Row(
        children: [
          Icon(v.icon, color: v.color),
          const SizedBox(width: 12),
          Text(v.kind),
        ],
      ),
      content: SizedBox(width: wideMessage ? 830 : 480, child: body),
      scrollable: true,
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
