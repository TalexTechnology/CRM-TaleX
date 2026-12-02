import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/pipeline.dart';
import '../../domain/usecases/opportunity_usecases.dart';
import '../bloc/board/board_bloc.dart';

Future<void> showNewOpportunityDialog(BuildContext context, Pipeline pipeline) {
  final bloc = context.read<BoardBloc>();
  return showDialog(
    context: context,
    builder: (_) => BlocProvider.value(value: bloc, child: _NewOpportunityDialog(pipeline: pipeline)),
  );
}

class _NewOpportunityDialog extends StatefulWidget {
  const _NewOpportunityDialog({required this.pipeline});
  final Pipeline pipeline;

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
          stageId: _stageId,
          value: double.parse(_value.text.trim()),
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
    return AlertDialog(
      title: const Text('Nueva oportunidad'),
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
                    child: FieldLabel('WhatsApp',
                        child: TextFormField(
                          controller: _phone,
                          decoration: const InputDecoration(hintText: '+57 300 000 0000'),
                        )),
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
                    child: FieldLabel('Valor (USD)',
                        child: TextFormField(
                          controller: _value,
                          keyboardType: TextInputType.number,
                          validator: (v) =>
                              double.tryParse((v ?? '').trim()) == null ? 'Solo números.' : null,
                        )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FieldLabel('Etapa inicial',
                        child: DropdownButtonFormField<String>(
                          initialValue: _stageId,
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(Tx.r2),
                          items: [
                            for (final s in widget.pipeline.stages)
                              DropdownMenuItem(value: s.id, child: Text(s.name)),
                          ],
                          onChanged: (v) => setState(() => _stageId = v ?? _stageId),
                        )),
                  ),
                ],
              ),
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
