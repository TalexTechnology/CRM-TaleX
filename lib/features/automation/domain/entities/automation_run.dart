import 'package:equatable/equatable.dart';

enum RunStatus {
  running('En curso'),
  waiting('Esperando'),
  completed('Completada'),
  stopped('Detenida'),
  cancelled('Cancelada'),
  failed('Falló');

  const RunStatus(this.label);
  final String label;

  bool get isLive => this == running || this == waiting;
}

class RunLogEntry extends Equatable {
  const RunLogEntry({required this.at, required this.stepIndex, required this.text});
  final DateTime at;

  /// -1 = disparador.
  final int stepIndex;
  final String text;

  @override
  List<Object?> get props => [at, stepIndex, text];
}

/// Una ejecución de una regla sobre una oportunidad.
class AutomationRun extends Equatable {
  const AutomationRun({
    required this.id,
    required this.automationId,
    required this.automationName,
    required this.opportunityId,
    required this.contactName,
    required this.startedAt,
    required this.status,
    required this.currentStep,
    this.depth = 0,
    this.resumeAt,
    this.log = const [],
  });

  final String id;
  final String automationId;
  final String automationName;
  final String opportunityId;
  final String contactName;
  final DateTime startedAt;
  final RunStatus status;

  /// Índice del paso en curso. Igual a steps.length al terminar.
  final int currentStep;

  /// Profundidad de encadenamiento (una regla que dispara otra).
  final int depth;

  /// Si está esperando: cuándo sigue.
  final DateTime? resumeAt;
  final List<RunLogEntry> log;

  AutomationRun copyWith({
    RunStatus? status,
    int? currentStep,
    DateTime? Function()? resumeAt,
    List<RunLogEntry>? log,
  }) =>
      AutomationRun(
        id: id,
        automationId: automationId,
        automationName: automationName,
        opportunityId: opportunityId,
        contactName: contactName,
        startedAt: startedAt,
        depth: depth,
        status: status ?? this.status,
        currentStep: currentStep ?? this.currentStep,
        resumeAt: resumeAt != null ? resumeAt() : this.resumeAt,
        log: log ?? this.log,
      );

  AutomationRun note(int stepIndex, String text) => copyWith(
        log: [...log, RunLogEntry(at: DateTime.now(), stepIndex: stepIndex, text: text)],
      );

  @override
  List<Object?> get props => [
        id, automationId, automationName, opportunityId, contactName,
        startedAt, status, currentStep, depth, resumeAt, log,
      ];
}
