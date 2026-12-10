import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/widgets/common.dart';
import '../../../../app/widgets/role_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/call_stage.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/pipeline.dart';
import '../bloc/board/board_bloc.dart';

Future<DateTime?> pickCallAppointment(
  BuildContext context, {
  DateTime? initial,
}) async {
  final now = DateTime.now();
  final first = DateTime(now.year, now.month, now.day);
  final last = DateTime(now.year + 1, now.month, now.day);
  final local = initial?.toLocal();
  final suggested = local != null && local.isAfter(now) && !local.isAfter(last)
      ? local
      : now.add(const Duration(minutes: 15));
  final day = await showDatePicker(
    context: context,
    initialDate: suggested,
    firstDate: first,
    lastDate: last,
  );
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(suggested),
  );
  if (time == null || !context.mounted) return null;
  final appointment = DateTime(
    day.year,
    day.month,
    day.day,
    time.hour,
    time.minute,
  );
  if (appointment.isBefore(DateTime.now())) {
    showNotice(context, 'Selecciona una fecha y hora futuras.', error: true);
    return null;
  }
  return appointment;
}

enum _CallResult { attended, missed, reschedule }

Future<void> showCallResult(
  BuildContext context,
  Opportunity opportunity,
  Pipeline pipeline,
) async {
  final bloc = context.read<BoardBloc>();
  final attended = CallStage.attended.inPipeline(pipeline);
  final missed = CallStage.missed.inPipeline(pipeline);
  final scheduled = CallStage.scheduled.inPipeline(pipeline);
  final result = await showDialog<_CallResult>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('¿Qué pasó en la llamada con ${opportunity.contact.name}?'),
      content: attended == null || missed == null
          ? const Text(
              'Para registrar ambos resultados, el pipeline necesita las etapas Asistió y No asistió.',
            )
          : null,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cerrar'),
        ),
        if (scheduled != null)
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _CallResult.reschedule),
            child: const Text('Reagendar'),
          ),
        if (missed != null)
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, _CallResult.missed),
            child: const Text('No asistió'),
          ),
        if (attended != null)
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, _CallResult.attended),
            child: const Text('Asistió'),
          ),
      ],
    ),
  );
  if (result == null || !context.mounted) return;
  final newDate = result == _CallResult.reschedule
      ? await pickCallAppointment(context)
      : null;
  if (!context.mounted || (result == _CallResult.reschedule && newDate == null)) {
    return;
  }
  final state = bloc.state;
  if (state is! BoardLoaded || state.pipelineId != pipeline.id) return;
  final current = state.opportunities
      .where((o) => o.id == opportunity.id)
      .firstOrNull;
  if (current == null ||
      current.stageId != opportunity.stageId ||
      current.scheduledAt != opportunity.scheduledAt) {
    showNotice(
      context,
      'La cita cambió. Abre la oportunidad para ver su estado actual.',
    );
    return;
  }
  final target = switch (result) {
    _CallResult.attended => CallStage.attended,
    _CallResult.missed => CallStage.missed,
    _CallResult.reschedule => CallStage.scheduled,
  }.inPipeline(state.pipeline);
  if (target == null) {
    showNotice(
      context,
      'La etapa de destino ya no está disponible.',
      error: true,
    );
    return;
  }
  if (newDate != null) {
    bloc.add(
      BoardOpportunitySaved(
        current.copyWith(stageId: target.id, scheduledAt: () => newDate),
      ),
    );
  } else {
    bloc.add(
      BoardOpportunityMoved(opportunityId: current.id, toStageId: target.id),
    );
  }
}

class CallReminder extends StatefulWidget {
  const CallReminder({super.key});

  @override
  State<CallReminder> createState() => _CallReminderState();
}

class _CallReminderState extends State<CallReminder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _dial(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final canDial = RegExp(r'^\+?\d+$').hasMatch(number);
    if (canDial) {
      try {
        if (await launchUrl(Uri(scheme: 'tel', path: number))) return;
      } on PlatformException {
        // Algunos escritorios no tienen un marcador configurado.
      }
    }
    if (!mounted) return;
    await Clipboard.setData(ClipboardData(text: phone));
    if (mounted) showNotice(context, 'Teléfono copiado para llamar.');
  }

  @override
  Widget build(BuildContext context) {
    final userId = RoleScope.userIdOf(context);
    final now = DateTime.now();
    return BlocBuilder<BoardBloc, BoardState>(
      builder: (context, state) {
        if (state is! BoardLoaded || userId.isEmpty) {
          return const SizedBox.shrink();
        }
        final pending =
            state.opportunities
                .where(
                  (o) =>
                      o.ownerId == userId &&
                      CallStage.outcomePending(o, state.pipeline, now),
                )
                .toList()
              ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
        if (pending.isEmpty) return const SizedBox.shrink();
        final opportunity = pending.first;
        final phone = opportunity.contact.phone.trim();
        final date = opportunity.scheduledAt!.toLocal();
        return ColoredBox(
          color: Tx.petrolTint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Llamada pendiente con ${opportunity.contact.name} · ${formatDay(date)}, ${formatTime(date)}'
                  '${pending.length > 1 ? ' (+${pending.length - 1})' : ''}',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    if (phone.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _dial(phone),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('Llamar'),
                      ),
                    FilledButton(
                      onPressed: () =>
                          showCallResult(context, opportunity, state.pipeline),
                      child: const Text('Registrar resultado'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
