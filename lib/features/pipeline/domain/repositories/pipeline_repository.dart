import '../entities/pipeline.dart';

abstract interface class PipelineRepository {
  Stream<List<Pipeline>> watchAll();
  Future<List<Pipeline>> getAll();
  Future<Pipeline> getById(String id);
  Future<Pipeline> save(Pipeline pipeline);
  Future<void> delete(String id);
}
