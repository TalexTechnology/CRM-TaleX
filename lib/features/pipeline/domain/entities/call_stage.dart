import 'opportunity.dart';
import 'pipeline.dart';
import 'stage.dart';

enum CallStage {
  contacted('Contactado'),
  scheduled('Llamada agendada'),
  attended('Asistió'),
  missed('No asistió');

  const CallStage(this.label);
  final String label;

  Stage? inPipeline(Pipeline pipeline) => pipeline.stages
      .where((stage) => _normalize(stage.name) == _normalize(label))
      .singleOrNull;

  static bool outcomePending(
    Opportunity opportunity,
    Pipeline pipeline,
    DateTime now,
  ) {
    final appointment = opportunity.scheduledAt;
    if (appointment == null || appointment.isAfter(now)) return false;
    if (opportunity.stageId == scheduled.inPipeline(pipeline)?.id) return true;
    // Citas guardadas desde Contactado antes de que el tablero cambiara la etapa.
    return opportunity.stageId == contacted.inPipeline(pipeline)?.id &&
        !appointment.isBefore(opportunity.stageChangedAt);
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('ó', 'o')
      .replaceAll(RegExp(r'\s+'), ' ');
}
