import '../../domain/entities/opportunity.dart';
import '../../domain/entities/pipeline.dart';
import '../../domain/repositories/opportunity_repository.dart';
import '../../domain/repositories/pipeline_repository.dart';
import '../datasources/pipeline_local_datasource.dart';
import '../models/opportunity_model.dart';
import '../models/pipeline_model.dart';

class PipelineRepositoryImpl implements PipelineRepository {
  const PipelineRepositoryImpl(this._ds);
  final PipelineDataSource _ds;

  @override
  Stream<List<Pipeline>> watchAll() =>
      _ds.watchPipelines().map((rows) => rows.map(PipelineModel.fromJson).toList());

  @override
  Future<List<Pipeline>> getAll() async =>
      _ds.pipelines().map(PipelineModel.fromJson).toList();

  @override
  Future<Pipeline> getById(String id) async => PipelineModel.fromJson(_ds.pipeline(id));

  @override
  Future<Pipeline> save(Pipeline pipeline) async {
    _ds.upsertPipeline(PipelineModel.toJson(pipeline));
    return pipeline;
  }

  @override
  Future<void> delete(String id) async => _ds.deletePipeline(id);
}

class OpportunityRepositoryImpl implements OpportunityRepository {
  const OpportunityRepositoryImpl(this._ds);
  final PipelineDataSource _ds;

  @override
  Stream<List<Opportunity>> watchByPipeline(String pipelineId) => _ds
      .watchOpportunities(pipelineId)
      .map((rows) => rows.map(OpportunityModel.fromJson).toList());

  @override
  Future<List<Opportunity>> getByPipeline(String pipelineId) async =>
      _ds.opportunities(pipelineId).map(OpportunityModel.fromJson).toList();

  @override
  Future<Opportunity> getById(String id) async =>
      OpportunityModel.fromJson(_ds.opportunity(id));

  @override
  Future<Opportunity> save(Opportunity opportunity) async {
    _ds.upsertOpportunity(OpportunityModel.toJson(opportunity));
    return opportunity;
  }

  @override
  Future<void> delete(String id) async => _ds.deleteOpportunity(id);

  @override
  Future<Opportunity> assign(String id, {required String ownerId, required String ownerName}) async =>
      save((await getById(id)).copyWith(ownerId: () => ownerId, ownerName: ownerName));
}
