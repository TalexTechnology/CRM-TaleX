import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/pipeline.dart';
import '../../../domain/usecases/pipeline_usecases.dart';

part 'pipelines_event.dart';
part 'pipelines_state.dart';
part 'pipelines_bloc.g.dart';

/// Lista de pipelines con su conteo de oportunidades.
class PipelinesBloc extends Bloc<PipelinesEvent, PipelinesState> {
  PipelinesBloc({
    required WatchPipelines watchPipelines,
    required CountOpportunitiesByPipeline countOpportunities,
    required DeletePipeline deletePipeline,
  })  : _watch = watchPipelines,
        _count = countOpportunities,
        _delete = deletePipeline,
        super(const PipelinesLoading()) {
    on<PipelinesStarted>(_onStarted);
    on<PipelinesArrived>(_onArrived);
    on<PipelinesDeleteRequested>(_onDelete);
  }

  final WatchPipelines _watch;
  final CountOpportunitiesByPipeline _count;
  final DeletePipeline _delete;
  StreamSubscription<List<Pipeline>>? _sub;

  void _onStarted(PipelinesStarted e, Emitter<PipelinesState> emit) {
    _sub ??= _watch(const NoParams()).listen((p) => add(PipelinesArrived(p)));
  }

  Future<void> _onArrived(PipelinesArrived e, Emitter<PipelinesState> emit) async {
    final counts = await _count(e.pipelines.map((p) => p.id).toList());
    emit(counts.fold(
      (f) => PipelinesFailure(f.message),
      (c) => PipelinesLoaded(pipelines: e.pipelines, counts: c),
    ));
  }

  Future<void> _onDelete(PipelinesDeleteRequested e, Emitter<PipelinesState> emit) async {
    final result = await _delete(e.pipelineId);
    final s = state;
    if (result case Err(:final failure) when s is PipelinesLoaded) {
      emit(s.copyWith(error: failure.message, errorSeq: s.errorSeq + 1));
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
