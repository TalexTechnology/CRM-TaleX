import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/pipeline.dart';
import '../repositories/opportunity_repository.dart';
import '../repositories/pipeline_repository.dart';

class WatchPipelines implements StreamUseCase<List<Pipeline>, NoParams> {
  const WatchPipelines(this._repo);
  final PipelineRepository _repo;

  @override
  Stream<List<Pipeline>> call(NoParams params) => _repo.watchAll();
}

class GetPipelines implements UseCase<List<Pipeline>, NoParams> {
  const GetPipelines(this._repo);
  final PipelineRepository _repo;

  @override
  Future<Result<List<Pipeline>>> call(NoParams params) => guard(_repo.getAll);
}

/// Crea o edita. Valida nombre, etapas y que no se borre una etapa con
/// oportunidades dentro.
class SavePipeline implements UseCase<Pipeline, Pipeline> {
  const SavePipeline(this._pipelines, this._opportunities);
  final PipelineRepository _pipelines;
  final OpportunityRepository _opportunities;

  @override
  Future<Result<Pipeline>> call(Pipeline p) => guard(() async {
        if (p.name.trim().isEmpty) {
          throw const ValidationFailure('Ponle nombre al pipeline.');
        }
        if (p.stages.isEmpty) {
          throw const ValidationFailure('Agrega al menos una etapa.');
        }
        if (p.stages.any((s) => s.name.trim().isEmpty)) {
          throw const ValidationFailure('Hay etapas sin nombre.');
        }
        final kept = p.stages.map((s) => s.id).toSet();
        final opps = await _opportunities.getByPipeline(p.id);
        final orphan = opps.where((o) => !kept.contains(o.stageId)).length;
        if (orphan > 0) {
          throw ValidationFailure(
            'No puedes quitar etapas con oportunidades. Mueve $orphan antes.',
          );
        }
        return _pipelines.save(p);
      });
}

class DeletePipeline implements UseCase<void, String> {
  const DeletePipeline(this._pipelines, this._opportunities);
  final PipelineRepository _pipelines;
  final OpportunityRepository _opportunities;

  @override
  Future<Result<void>> call(String id) => guard(() async {
        final opps = await _opportunities.getByPipeline(id);
        if (opps.isNotEmpty) {
          throw ValidationFailure(
            'Este pipeline tiene ${opps.length} oportunidades. Muévelas o bórralas antes.',
          );
        }
        await _pipelines.delete(id);
      });
}

/// Cuántas oportunidades tiene cada pipeline. Para la lista de pipelines.
class CountOpportunitiesByPipeline
    implements UseCase<Map<String, int>, List<String>> {
  const CountOpportunitiesByPipeline(this._opportunities);
  final OpportunityRepository _opportunities;

  @override
  Future<Result<Map<String, int>>> call(List<String> pipelineIds) => guard(() async {
        return {
          for (final id in pipelineIds)
            id: (await _opportunities.getByPipeline(id)).length,
        };
      });
}
