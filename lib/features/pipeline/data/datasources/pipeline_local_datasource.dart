import '../../../../core/error/failure.dart';
import '../../../../core/utils/json_table.dart';

/// Contrato de la fuente. Hoy memoria; mañana `PipelineRemoteDataSource`.
abstract interface class PipelineDataSource {
  Stream<List<Map<String, dynamic>>> watchPipelines();
  List<Map<String, dynamic>> pipelines();
  Map<String, dynamic> pipeline(String id);
  void upsertPipeline(Map<String, dynamic> json);
  void deletePipeline(String id);

  Stream<List<Map<String, dynamic>>> watchOpportunities(String pipelineId);
  List<Map<String, dynamic>> opportunities(String pipelineId);
  Map<String, dynamic> opportunity(String id);
  void upsertOpportunity(Map<String, dynamic> json);
  void deleteOpportunity(String id);
}

class PipelineLocalDataSource implements PipelineDataSource {
  /// Arranca vacía. Los tests pasan datos de ejemplo.
  PipelineLocalDataSource({
    Iterable<Map<String, dynamic>> pipelines = const [],
    Iterable<Map<String, dynamic>> opportunities = const [],
  })  : _pipelines = JsonTable(pipelines),
        _opps = JsonTable(opportunities);

  final JsonTable _pipelines;
  final JsonTable _opps;

  @override
  Stream<List<Map<String, dynamic>>> watchPipelines() => _pipelines.watch((_) => true);

  @override
  List<Map<String, dynamic>> pipelines() => _pipelines.all();

  @override
  Map<String, dynamic> pipeline(String id) =>
      _pipelines.find(id) ?? (throw const NotFoundFailure('Pipeline no encontrado.'));

  @override
  void upsertPipeline(Map<String, dynamic> json) => _pipelines.upsert(json);

  @override
  void deletePipeline(String id) => _pipelines.remove(id);

  @override
  Stream<List<Map<String, dynamic>>> watchOpportunities(String pipelineId) =>
      _opps.watch((r) => r['pipeline_id'] == pipelineId);

  @override
  List<Map<String, dynamic>> opportunities(String pipelineId) =>
      _opps.all().where((r) => r['pipeline_id'] == pipelineId).toList();

  @override
  Map<String, dynamic> opportunity(String id) =>
      _opps.find(id) ?? (throw const NotFoundFailure('Oportunidad no encontrada.'));

  @override
  void upsertOpportunity(Map<String, dynamic> json) => _opps.upsert(json);

  @override
  void deleteOpportunity(String id) => _opps.remove(id);
}
