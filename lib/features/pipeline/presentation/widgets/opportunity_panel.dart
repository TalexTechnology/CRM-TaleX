import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../app/widgets/role_scope.dart';
import '../../../team/presentation/widgets/owner_picker.dart';
import '../../../../core/utils/formatters.dart';
import '../../../currency/domain/entities/money.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/pipeline.dart';
import '../bloc/board/board_bloc.dart';

/// Panel lateral con el detalle editable de una oportunidad.
/// El estado del formulario es efímero (de UI); al guardar se envía al bloc.
class OpportunityPanel extends StatefulWidget {
  const OpportunityPanel({super.key, required this.opportunity, required this.pipeline});
  final Opportunity opportunity;
  final Pipeline pipeline;

  @override
  State<OpportunityPanel> createState() => _OpportunityPanelState();
}

class _OpportunityPanelState extends State<OpportunityPanel> {
  late final _value = TextEditingController(text: widget.opportunity.value.toStringAsFixed(0));
  late final _notes = TextEditingController(text: widget.opportunity.notes);
  late String _stageId = widget.opportunity.stageId;
  late DateTime? _scheduled = widget.opportunity.scheduledAt;
  late Currency _currency = Currency.fromCode(widget.opportunity.currency);

  @override
  void didUpdateWidget(OpportunityPanel old) {
    super.didUpdateWidget(old);
    // Una regla movió la oportunidad mientras el panel estaba abierto.
    if (old.opportunity.stageId != widget.opportunity.stageId) {
      _stageId = widget.opportunity.stageId;
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _close() => context.read<BoardBloc>().add(const BoardOpportunitySelected(null));

  void _save() {
    final value = double.tryParse(_value.text.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (value == null) {
      showNotice(context, 'Escribe el valor solo con números.', error: true);
      return;
    }
    context.read<BoardBloc>().add(BoardOpportunitySaved(widget.opportunity.copyWith(
          stageId: _stageId,
          value: value,
          currency: _currency.code,
          notes: _notes.text.trim(),
          scheduledAt: () => _scheduled,
        )));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _scheduled ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d == null) return;
    final base = _scheduled ?? DateTime(d.year, d.month, d.day, 10);
    setState(() => _scheduled = DateTime(d.year, d.month, d.day, base.hour, base.minute));
  }

  Future<void> _pickTime() async {
    final base = _scheduled ?? DateTime.now();
    final tm = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (tm == null) return;
    setState(() => _scheduled = DateTime(base.year, base.month, base.day, tm.hour, tm.minute));
  }

  void _copy(String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    showNotice(context, '$label copiado');
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar oportunidad?'),
        content: Text('Se borra ${widget.opportunity.contact.name} y su historial. No se puede deshacer.'),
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
    if (ok == true && mounted) {
      context.read<BoardBloc>().add(BoardOpportunityDeleted(widget.opportunity.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final o = widget.opportunity;
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: Tx.paper,
      elevation: 12,
      shadowColor: Tx.ink.withValues(alpha: .3),
      child: SizedBox(
        width: width < 520 ? width : 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Tx.petrolTint,
                    child: Text(initials(o.contact.name),
                        style: t.titleSmall?.copyWith(color: Tx.petrol)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.contact.name, style: t.titleLarge),
                        if (o.contact.company.isNotEmpty) Text(o.contact.company, style: t.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(tooltip: 'Cerrar', onPressed: _close, icon: const Icon(Icons.close)),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  if (o.contact.phone.isNotEmpty)
                    _ContactRow(
                      icon: Icons.call_outlined,
                      text: o.contact.phone,
                      onCopy: () => _copy('Teléfono', o.contact.phone),
                    ),
                  if (o.contact.email.isNotEmpty)
                    _ContactRow(
                      icon: Icons.mail_outline,
                      text: o.contact.email,
                      onCopy: () => _copy('Correo', o.contact.email),
                    ),
                  const SizedBox(height: 18),
                  if (RoleScope.isAdmin(context)) ...[
                    FieldLabel(
                      'Vendedor responsable',
                      child: OwnerPicker(
                        value: o.ownerId,
                        onChanged: (m) => context.read<BoardBloc>().add(BoardOpportunityAssigned(
                              opportunityId: o.id,
                              ownerId: m.userId,
                              ownerName: m.label,
                            )),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FieldLabel(
                    'Etapa del pipeline',
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(_stageId),
                      initialValue: _stageId,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(Tx.r2),
                      items: [
                        for (final s in widget.pipeline.stages)
                          DropdownMenuItem(
                            value: s.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: stageColors(s.kind).strong,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(s.name),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _stageId = v ?? _stageId),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FieldLabel(
                    'Valor de la oportunidad',
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _value,
                            keyboardType: TextInputType.number,
                            style: t.titleMedium?.copyWith(fontFeatures: Tx.tabular),
                            decoration: const InputDecoration(prefixIcon: Icon(Icons.attach_money, size: 20)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SegmentedButton<Currency>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: Tx.petrol,
                            selectedForegroundColor: Colors.white,
                            side: const BorderSide(color: Tx.line),
                          ),
                          segments: [
                            for (final c in Currency.values) ButtonSegment(value: c, label: Text(c.code)),
                          ],
                          selected: {_currency},
                          onSelectionChanged: (s) => setState(() => _currency = s.first),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: FieldLabel(
                          'Fecha de la llamada',
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.event_outlined, size: 18),
                            label: Text(_scheduled == null ? 'Sin agendar' : formatDay(_scheduled!)),
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FieldLabel(
                          'Hora',
                          child: OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.schedule, size: 18),
                            label: Text(_scheduled == null ? '—' : formatTime(_scheduled!)),
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FieldLabel(
                    'Notas',
                    child: TextField(controller: _notes, minLines: 3, maxLines: 6),
                  ),
                  const SizedBox(height: 28),
                  Text('Historial', style: t.titleMedium),
                  const SizedBox(height: 10),
                  for (final a in o.activity) _ActivityTile(activity: a),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 24, 16),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _confirmDelete,
                    style: TextButton.styleFrom(foregroundColor: Tx.crimson),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Eliminar'),
                  ),
                  const Spacer(),
                  FilledButton(onPressed: _save, child: const Text('Guardar cambios')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text, required this.onCopy});
  final IconData icon;
  final String text;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Tx.line))),
        child: Row(
          children: [
            Icon(icon, size: 19, color: Tx.inkSoft),
            const SizedBox(width: 14),
            Expanded(child: SelectableText(text, style: Theme.of(context).textTheme.bodyMedium)),
            IconButton(
              tooltip: 'Copiar',
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 17),
            ),
          ],
        ),
      );
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final auto = activity.byAutomation != null;
    final icon = switch (activity.type) {
      ActivityType.created => Icons.add_circle_outline,
      ActivityType.stageChanged => Icons.swap_horiz,
      ActivityType.message => Icons.chat_bubble_outline,
      ActivityType.note => Icons.sticky_note_2_outlined,
      ActivityType.edited => Icons.edit_outlined,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(auto ? Icons.bolt : icon, size: 17, color: auto ? Tx.pulse : Tx.inkSoft),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.text, style: t.bodyMedium),
                Text(
                  auto ? '${formatStamp(activity.at)}, por ${activity.byAutomation}' : formatStamp(activity.at),
                  style: t.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
