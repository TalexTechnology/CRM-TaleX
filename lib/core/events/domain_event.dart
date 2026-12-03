import 'dart:async';

/// Hechos del dominio. El motor de automatizaciones los escucha.
sealed class DomainEvent {
  DomainEvent() : occurredAt = DateTime.now();
  final DateTime occurredAt;
}

class OpportunityStageChanged extends DomainEvent {
  OpportunityStageChanged({
    required this.opportunityId,
    required this.pipelineId,
    required this.fromStageId,
    required this.toStageId,
    this.causedByRunId,
  });

  final String opportunityId;
  final String pipelineId;
  final String? fromStageId;
  final String toStageId;

  /// Si el cambio lo hizo una automatización, su ejecución. Evita bucles.
  final String? causedByRunId;
}

class OpportunityCreated extends DomainEvent {
  OpportunityCreated({
    required this.opportunityId,
    required this.pipelineId,
    required this.stageId,
  });

  final String opportunityId;
  final String pipelineId;
  final String stageId;
}

/// Bus en memoria. Un solo lugar para publicar y escuchar.
class DomainEventBus {
  final _controller = StreamController<DomainEvent>.broadcast();

  Stream<DomainEvent> get stream => _controller.stream;

  Stream<T> on<T extends DomainEvent>() =>
      _controller.stream.where((e) => e is T).cast<T>();

  void publish(DomainEvent event) => _controller.add(event);

  Future<void> dispose() => _controller.close();
}
