import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../app/widgets/role_scope.dart';
import '../../../team/domain/entities/team.dart';
import '../../../team/presentation/bloc/team_bloc.dart';
import '../../../team/presentation/widgets/owner_picker.dart';
import '../../../currency/domain/entities/money.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/call_stage.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/pipeline.dart';
import '../../domain/usecases/opportunity_usecases.dart';
import '../bloc/board/board_bloc.dart';
import 'call_actions.dart';
import 'whatsapp_phone_field.dart';

Future<void> showNewOpportunityDialog(BuildContext context, Pipeline pipeline, Currency currency) {
  final bloc = context.read<BoardBloc>();
  final dialog = _NewOpportunityDialog(pipeline: pipeline, currency: currency);
  // El diálogo vive en otra ruta: se le pasan bloc, rol y equipo.
  final scope = context.dependOnInheritedWidgetOfExactType<RoleScope>();
  final team = scope != null && scope.role.isAdmin ? context.read<TeamBloc>() : null;
  return showDialog(
    context: context,
    builder: (_) {
      Widget child = BlocProvider.value(value: bloc, child: dialog);
      if (team != null) child = BlocProvider.value(value: team, child: child);
      if (scope != null) child = RoleScope(role: scope.role, userId: scope.userId, child: child);
      return child;
    },
  );
}

class _NewOpportunityDialog extends StatefulWidget {
  const _NewOpportunityDialog({required this.pipeline, required this.currency});
  final Pipeline pipeline;
  final Currency currency;

  @override
  State<_NewOpportunityDialog> createState() => _NewOpportunityDialogState();
}

class _NewOpportunityDialogState extends State<_NewOpportunityDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _value = TextEditingController();
  late String _stageId = widget.pipeline.stages.first.id;
  late Currency _currency = widget.currency;
  Member? _owner;
  DateTime? _appointment;

  @override
  void dispose() {
    for (final c in [_name, _company, _phone, _email, _value]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<BoardBloc>().add(BoardOpportunityCreated(CreateOpportunityParams(
          pipelineId: widget.pipeline.id,
          stageId: _appointment == null
              ? _stageId
              : CallStage.scheduled.inPipeline(widget.pipeline)?.id ?? _stageId,
          scheduledAt: _appointment,
          value: double.parse(_value.text.trim()),
          currency: _currency.code,
          ownerId: _owner?.userId,
          ownerName: _owner?.label ?? '',
          contact: Contact(
            name: _name.text.trim(),
            company: _company.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
          ),
        )));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheduled = CallStage.scheduled.inPipeline(widget.pipeline);
    return AlertDialog(
      title: const Text('Nueva oportunidad'),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FieldLabel('Nombre del contacto',
                  child: TextFormField(
                    controller: _name,
                    autofocus: true,
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe el nombre.' : null,
                  )),
              const SizedBox(height: 14),
              FieldLabel('Empresa', child: TextFormField(controller: _company)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: WhatsAppPhoneField(controller: _phone),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FieldLabel('Correo',
                        child: TextFormField(
                          controller: _email,
                          validator: (v) {
                            final s = (v ?? '').trim();
                            return s.isEmpty || s.contains('@') ? null : 'Correo no válido.';
                          },
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FieldLabel('Valor',
                        child: TextFormField(
                          controller: _value,
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              double.tryParse((v ?? '').trim()) == null ? 'Solo números.' : null,
                          decoration: InputDecoration(
                            suffixIcon: _CurrencyPicker(
                              value: _currency,
                              onChanged: (c) => setState(() => _currency = c),
                            ),
                          ),
                        )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FieldLabel('Etapa inicial',
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(_appointment == null ? _stageId : scheduled?.id),
                          initialValue: _appointment == null ? _stageId : scheduled?.id,
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(Tx.r2),
                          items: [
                            for (final s in widget.pipeline.stages)
                              DropdownMenuItem(value: s.id, child: Text(s.name)),
                          ],
                          onChanged: _appointment == null
                              ? (v) => setState(() => _stageId = v ?? _stageId)
                              : null,
                        )),
                  ),
                ],
              ),
              if (scheduled != null) ...[
                const SizedBox(height: 14),
                FieldLabel(
                  'Fecha y hora de la llamada',
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final date = await pickCallAppointment(context, initial: _appointment);
                            if (date != null && mounted) setState(() => _appointment = date);
                          },
                          icon: const Icon(Icons.event_outlined, size: 18),
                          label: Text(_appointment == null
                              ? 'Agendar llamada'
                              : '${formatDay(_appointment!)} · ${formatTime(_appointment!)}'),
                        ),
                      ),
                      if (_appointment != null)
                        IconButton(
                          tooltip: 'Quitar cita',
                          onPressed: () => setState(() => _appointment = null),
                          icon: const Icon(Icons.clear),
                        ),
                    ],
                  ),
                ),
              ],
              if (RoleScope.isAdmin(context)) ...[
                const SizedBox(height: 14),
                FieldLabel(
                  'Vendedor responsable',
                  child: OwnerPicker(
                    value: _owner?.userId ?? RoleScope.userIdOf(context),
                    onChanged: (m) => setState(() => _owner = m),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _submit, child: const Text('Crear oportunidad')),
      ],
    );
  }
}

/// Selector USD/COP pegado al campo de valor.
class _CurrencyPicker extends StatelessWidget {
  const _CurrencyPicker({required this.value, required this.onChanged});
  final Currency value;
  final ValueChanged<Currency> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<Currency>(
        tooltip: 'Moneda',
        initialValue: value,
        onSelected: onChanged,
        itemBuilder: (_) => [
          for (final c in Currency.values) PopupMenuItem(value: c, child: Text('${c.code}  ${c.label}')),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value.code, style: Theme.of(context).textTheme.labelLarge),
              const Icon(Icons.arrow_drop_down, size: 18),
            ],
          ),
        ),
      );
}
