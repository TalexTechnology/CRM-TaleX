part of 'pipelines_bloc.dart';

@blocUnion
sealed class PipelinesState extends Equatable {
  const PipelinesState();

  @override
  List<Object?> get props => [];
}

class PipelinesLoading extends PipelinesState {
  const PipelinesLoading();
}

class PipelinesFailure extends PipelinesState {
  const PipelinesFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class PipelinesLoaded extends PipelinesState {
  const PipelinesLoaded({
    required this.pipelines,
    required this.counts,
    this.error,
    this.errorSeq = 0,
  });

  final List<Pipeline> pipelines;
  final Map<String, int> counts;
  final String? error;
  final int errorSeq;

  PipelinesLoaded copyWith({String? error, int? errorSeq}) => PipelinesLoaded(
        pipelines: pipelines,
        counts: counts,
        error: error ?? this.error,
        errorSeq: errorSeq ?? this.errorSeq,
      );

  @override
  List<Object?> get props => [pipelines, counts, error, errorSeq];
}
