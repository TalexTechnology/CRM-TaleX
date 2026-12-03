part of 'pipelines_bloc.dart';

sealed class PipelinesEvent extends Equatable {
  const PipelinesEvent();

  @override
  List<Object?> get props => [];
}

class PipelinesStarted extends PipelinesEvent {
  const PipelinesStarted();
}

class PipelinesArrived extends PipelinesEvent {
  const PipelinesArrived(this.pipelines);
  final List<Pipeline> pipelines;

  @override
  List<Object?> get props => [pipelines];
}

class PipelinesDeleteRequested extends PipelinesEvent {
  const PipelinesDeleteRequested(this.pipelineId);
  final String pipelineId;

  @override
  List<Object?> get props => [pipelineId];
}
