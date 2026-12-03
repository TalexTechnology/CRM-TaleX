import '../entities/opportunity.dart';

abstract interface class OpportunityRepository {
  Stream<List<Opportunity>> watchByPipeline(String pipelineId);
  Future<List<Opportunity>> getByPipeline(String pipelineId);
  Future<Opportunity> getById(String id);
  Future<Opportunity> save(Opportunity opportunity);
  Future<void> delete(String id);

  /// Cambia el vendedor responsable.
  Future<Opportunity> assign(String id, {required String ownerId, required String ownerName});
}
