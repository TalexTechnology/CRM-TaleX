import 'package:equatable/equatable.dart';

/// Cuándo arranca una regla.
sealed class AutomationTrigger extends Equatable {
  const AutomationTrigger({required this.pipelineId});
  final String pipelineId;
}

/// "Etapa cambiada a X".
class StageEnteredTrigger extends AutomationTrigger {
  const StageEnteredTrigger({required super.pipelineId, required this.stageId});
  final String stageId;

  @override
  List<Object?> get props => [pipelineId, stageId];
}

/// "Oportunidad creada" en el pipeline.
class OpportunityCreatedTrigger extends AutomationTrigger {
  const OpportunityCreatedTrigger({required super.pipelineId});

  @override
  List<Object?> get props => [pipelineId];
}

enum WaitUnit {
  minutes('minutos', 'minuto'),
  hours('horas', 'hora'),
  days('días', 'día');

  const WaitUnit(this.plural, this.singular);
  final String plural;
  final String singular;

  Duration of(int amount) => switch (this) {
        WaitUnit.minutes => Duration(minutes: amount),
        WaitUnit.hours => Duration(hours: amount),
        WaitUnit.days => Duration(days: amount),
      };
}

/// Un paso de la regla. Se ejecutan en orden.
sealed class AutomationStep extends Equatable {
  const AutomationStep({required this.id});
  final String id;
}

class WaitStep extends AutomationStep {
  const WaitStep({required super.id, required this.amount, this.unit = WaitUnit.minutes});
  final int amount;
  final WaitUnit unit;

  Duration get duration => unit.of(amount);
  String get label => '$amount ${amount == 1 ? unit.singular : unit.plural}';

  @override
  List<Object?> get props => [id, amount, unit];
}

/// Corta la ejecución si la oportunidad ya no está en [stageId].
/// Útil tras una espera: si alguien la movió a mano, no molestar.
class ContinueIfInStageStep extends AutomationStep {
  const ContinueIfInStageStep({required super.id, required this.stageId});
  final String stageId;

  @override
  List<Object?> get props => [id, stageId];
}

class SendWhatsAppStep extends AutomationStep {
  const SendWhatsAppStep({required super.id, required this.template});

  /// Admite {{nombre}}, {{nombre_completo}}, {{empresa}}, {{valor}},
  /// {{etapa}}, {{fecha_llamada}}.
  final String template;

  @override
  List<Object?> get props => [id, template];
}

class SendEmailStep extends AutomationStep {
  const SendEmailStep({required super.id, required this.subject, required this.body});
  final String subject;
  final String body;

  @override
  List<Object?> get props => [id, subject, body];
}

class MoveStageStep extends AutomationStep {
  const MoveStageStep({required super.id, required this.stageId});
  final String stageId;

  @override
  List<Object?> get props => [id, stageId];
}

class Automation extends Equatable {
  const Automation({
    required this.id,
    required this.name,
    required this.trigger,
    required this.steps,
    this.active = true,
  });

  final String id;
  final String name;
  final bool active;
  final AutomationTrigger trigger;
  final List<AutomationStep> steps;

  Automation copyWith({
    String? name,
    bool? active,
    AutomationTrigger? trigger,
    List<AutomationStep>? steps,
  }) =>
      Automation(
        id: id,
        name: name ?? this.name,
        active: active ?? this.active,
        trigger: trigger ?? this.trigger,
        steps: steps ?? this.steps,
      );

  @override
  List<Object?> get props => [id, name, active, trigger, steps];
}
