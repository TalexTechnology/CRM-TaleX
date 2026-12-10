import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../pipeline/domain/entities/pipeline.dart';
import '../../domain/entities/automation.dart';
import '../../domain/services/template_renderer.dart';

const whatsappGreen = Color(0xFF1E8E5A);

/// Cómo se ve y se nombra cada pieza del flujo.
class StepVisual {
  const StepVisual(this.icon, this.color, this.kind, this.detail, {this.detailColor});
  final IconData icon;
  final Color color;
  final String kind;
  final String detail;
  final Color? detailColor;
}

String _stage(Pipeline? p, String id) => p?.stageById(id)?.name ?? 'etapa borrada';

StepVisual triggerVisual(AutomationTrigger t, Pipeline? p) => switch (t) {
      StageEnteredTrigger(:final stageId) => StepVisual(
          Icons.my_location,
          Tx.petrol,
          'Disparador',
          'Etapa cambiada a ${_stage(p, stageId)}',
        ),
      OpportunityCreatedTrigger() => StepVisual(
          Icons.my_location,
          Tx.petrol,
          'Disparador',
          'Oportunidad creada en ${p?.name ?? 'pipeline borrado'}',
        ),
    };

StepVisual stepVisual(AutomationStep s, Pipeline? p) => switch (s) {
      WaitStep() => StepVisual(Icons.schedule, Tx.inkSoft, 'Esperar', s.label),
      ContinueIfInStageStep(:final stageId) => StepVisual(
          Icons.alt_route,
          Tx.crimson,
          'Continuar solo si',
          'Sigue en ${_stage(p, stageId)}',
        ),
      SendWhatsAppStep(:final template) =>
        StepVisual(Icons.chat_outlined, whatsappGreen, 'Preparar WhatsApp', template),
      SendEmailStep(:final subject) =>
        StepVisual(Icons.mail_outline, Tx.petrol, 'Enviar correo', readableEmailTemplate(subject)),
      MoveStageStep(:final stageId) =>
        StepVisual(Icons.swap_horiz, Tx.brass, 'Mover a etapa', _stage(p, stageId)),
    };

/// Tipos de paso que se pueden insertar.
enum StepType {
  wait('Esperar', Icons.schedule),
  condition('Continuar solo si sigue en una etapa', Icons.alt_route),
  whatsapp('Preparar WhatsApp', Icons.chat_outlined),
  email('Enviar correo', Icons.mail_outline),
  move('Mover a etapa', Icons.swap_horiz);

  const StepType(this.label, this.icon);
  final String label;
  final IconData icon;
}
