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

  Future<void> _personalizeEmail() async {
    final preset = _emailType.preset;
    final preferences = widget.emailPreferences;
    if (preset == null || preferences == null) return;
    final updated = await showDialog<({String? content})>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PersonalEmailDialog(
        preset: preset,
        savedContent: _personalContents[preset],
        preferences: preferences,
      ),
    );
    if (!mounted || updated == null) return;
    if (updated.content case final content?) {
      _personalContents[preset] = content;
    } else {
      _personalContents.remove(preset);
    }
    _setEmailType(_emailType);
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

  Widget _emailPreview(BuildContext context) => StreamBuilder<List<Opportunity>>(
    stream: widget.contacts,
    builder: (_, snapshot) {
      final contacts = snapshot.data ?? const [];
      final selected = contacts.where((o) => o.id == _previewContactId).firstOrNull ??
          contacts.firstOrNull;
      final pipeline = widget.pipeline;
      final sender = widget.senderName ?? 'Tu nombre';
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
            Text('Vista previa del correo', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            if (selected == null || pipeline == null)
              Text(snapshot.hasError
                  ? 'No se pudieron cargar los contactos.'
                  : snapshot.connectionState == ConnectionState.waiting
                      ? 'Cargando contactos…'
                      : 'Agrega una oportunidad al pipeline para previsualizar el correo.')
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
                listenable: Listenable.merge([_subject, _text]),
                builder: (_, _) {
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

  Widget _emailEditor(BuildContext context, {required bool wide}) {
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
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
          )
        else if (widget.emailPreferences != null && !_loadingPreferences && _emailType.preset != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _personalizeEmail,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Personalizar mi mensaje'),
            ),
          ),
        const SizedBox(height: 14),
        FieldLabel('Asunto', child: TextField(
          controller: _subject,
          onChanged: (_) => _markEmailAsCustom(),
        )),
        const SizedBox(height: 14),
        FieldLabel('Mensaje', child: TextField(
          controller: _text,
          minLines: 4,
          maxLines: 8,
          onChanged: (_) => _markEmailAsCustom(),
        )),
        const SizedBox(height: 10),
        _variables(_text),
      ],
    );
    final preview = _emailPreview(context);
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
    final wideEmail = s is SendEmailStep && MediaQuery.sizeOf(context).width >= 950;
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
            const Text(
              'Guarda el número de WhatsApp del contacto con el código de país, '
              'por ejemplo +57. Luego abre el mensaje desde Ejecuciones y envíalo '
              'con la cuenta que tengas abierta en WhatsApp.',
            ),
            const SizedBox(height: 10),
            FieldLabel('Mensaje',
                child: TextField(controller: _text, autofocus: true, minLines: 4, maxLines: 8)),
            const SizedBox(height: 10),
            _variables(_text),
          ],
        ),
      SendEmailStep() => _emailEditor(context, wide: wideEmail),
    };

    return AlertDialog(
      title: Row(
        children: [
          Icon(v.icon, color: v.color),
          const SizedBox(width: 12),
          Text(v.kind),
        ],
      ),
      content: SizedBox(width: wideEmail ? 830 : 480, child: body),
      scrollable: true,
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _done, child: const Text('Listo')),
      ],
    );
  }
}

class _PersonalEmailDialog extends StatefulWidget {
  const _PersonalEmailDialog({
    required this.preset,
    required this.savedContent,
    required this.preferences,
  });

  final EmailPreset preset;
  final String? savedContent;
  final EmailTemplatePreferences preferences;

  @override
  State<_PersonalEmailDialog> createState() => _PersonalEmailDialogState();
}

class _PersonalEmailDialogState extends State<_PersonalEmailDialog> {
  late final _content = TextEditingController(
    text: widget.savedContent ?? widget.preset.defaultContent,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _content.text.trim();
    final preset = widget.preset;
    if (text.isEmpty || !isEmailTemplateValid(preset.subject, preset.bodyWith(text))) {
      setState(() => _error = 'Escribe un mensaje válido de hasta 10.000 caracteres.');
      return;
    }
    final content = text == preset.defaultContent ? null : text;
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await widget.preferences.save(preset, content);
      if (mounted) Navigator.pop(context, (content: content));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo guardar tu mensaje. Intenta de nuevo.';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text('Personalizar mi mensaje · ${widget.preset.label}'),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Este texto se guarda en tu cuenta. El CRM añade el saludo, los datos de la cita y tu firma cuando corresponda.'),
            const SizedBox(height: 14),
            FieldLabel(
              'Contenido del mensaje',
              child: TextField(
                controller: _content,
                enabled: !_saving,
                autofocus: true,
                minLines: 5,
                maxLines: 9,
                decoration: InputDecoration(errorText: _error),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _saving ? null : () {
                  _content.text = widget.preset.defaultContent;
                  setState(() => _error = null);
                },
                child: const Text('Restaurar mensaje predeterminado'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Guardando…' : 'Guardar mi mensaje'),
        ),
      ],
    ),
  );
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
