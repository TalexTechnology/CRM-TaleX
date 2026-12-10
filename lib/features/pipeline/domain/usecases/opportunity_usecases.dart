import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/domain_event.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/id.dart';
import '../entities/activity.dart';
import '../entities/contact.dart';
import '../entities/opportunity.dart';
import '../repositories/opportunity_repository.dart';
import '../repositories/pipeline_repository.dart';

class WatchOpportunities implements StreamUseCase<List<Opportunity>, String> {
  const WatchOpportunities(this._repo);
  final OpportunityRepository _repo;

  @override
  Stream<List<Opportunity>> call(String pipelineId) =>
      _repo.watchByPipeline(pipelineId);
}

class CreateOpportunityParams {
  const CreateOpportunityParams({
    required this.pipelineId,
    required this.stageId,
    required this.contact,
    required this.value,
    this.currency = 'USD',
    this.scheduledAt,
    this.notes = '',
    this.ownerId,
    this.ownerName = '',
  });

  /// Responsable. Null = quien la crea.
  final String? ownerId;
  final String ownerName;
  final String pipelineId;
  final String stageId;
  final Contact contact;
  final double value;
  final String currency;
  final DateTime? scheduledAt;
  final String notes;
}

class CreateOpportunity implements UseCase<Opportunity, CreateOpportunityParams> {
  const CreateOpportunity(this._repo, this._bus);
  final OpportunityRepository _repo;
  final DomainEventBus _bus;

  @override
  Future<Result<Opportunity>> call(CreateOpportunityParams p) => guard(() async {
        if (p.contact.name.trim().isEmpty) {
          throw const ValidationFailure('Falta el nombre del contacto.');
        }
        if (p.value < 0) {
          throw const ValidationFailure('El valor no puede ser negativo.');
        }
        final now = DateTime.now();
        var saved = await _repo.save(Opportunity(
          id: newId(),
          pipelineId: p.pipelineId,
          stageId: p.stageId,
          contact: p.contact,
          value: p.value,
          currency: p.currency,
          scheduledAt: p.scheduledAt,
          notes: p.notes,
          createdAt: now,
          stageChangedAt: now,
          activity: [
            Activity(at: now, type: ActivityType.created, text: 'Oportunidad creada'),
          ],
        ));
        final owner = p.ownerId;
        if (owner != null && owner != saved.ownerId) {
          saved = await _repo.assign(saved.id, ownerId: owner, ownerName: p.ownerName);
        }
        _bus.publish(OpportunityCreated(
          opportunityId: saved.id,
          pipelineId: saved.pipelineId,
          stageId: saved.stageId,
        ));
        return saved;
      });
}

/// Edita datos (no la etapa). Para la etapa usa [MoveOpportunity].
class UpdateOpportunity implements UseCase<Opportunity, Opportunity> {
  const UpdateOpportunity(this._repo);
  final OpportunityRepository _repo;

  @override
  Future<Result<Opportunity>> call(Opportunity o) => guard(() async {
        final current = await _repo.getById(o.id);
        if (current.stageId != o.stageId) {
          throw const ValidationFailure('Usa MoveOpportunity para cambiar de etapa.');
        }
        return _repo.save(o);
      });
}

class MoveOpportunityParams {
  const MoveOpportunityParams({
    required this.opportunityId,
    required this.toStageId,
    this.byAutomation,
    this.runId,
  });

  final String opportunityId;
  final String toStageId;
  final String? byAutomation;
  final String? runId;
}

/// Cambia la etapa, deja rastro en el historial y publica
/// [OpportunityStageChanged] para que corran las reglas automáticas.
class MoveOpportunity implements UseCase<Opportunity, MoveOpportunityParams> {
  const MoveOpportunity(this._opps, this._pipelines, this._bus);
  final OpportunityRepository _opps;
  final PipelineRepository _pipelines;
  final DomainEventBus _bus;

  @override
  Future<Result<Opportunity>> call(MoveOpportunityParams p) => guard(() async {
        final current = await _opps.getById(p.opportunityId);
        if (current.stageId == p.toStageId) return current;

        final pipeline = await _pipelines.getById(current.pipelineId);
        final from = pipeline.stageById(current.stageId);
        final to = pipeline.stageById(p.toStageId);
        if (to == null) {
          throw const NotFoundFailure('La etapa destino no existe en este pipeline.');
        }

        final now = DateTime.now();
        final moved = await _opps.save(current
            .copyWith(stageId: to.id, stageChangedAt: now)
            .log(Activity(
              at: now,
              type: ActivityType.stageChanged,
              text: '${from?.name ?? '—'} a ${to.name}',
              byAutomation: p.byAutomation,
            )));

        _bus.publish(OpportunityStageChanged(
          opportunityId: moved.id,
          pipelineId: moved.pipelineId,
          fromStageId: from?.id,
          toStageId: to.id,
          causedByRunId: p.runId,
        ));
        return moved;
      });
}

class LogActivityParams {
  const LogActivityParams(this.opportunityId, this.activity);
  final String opportunityId;
  final Activity activity;
}

class LogActivity implements UseCase<Opportunity, LogActivityParams> {
  const LogActivity(this._repo);
  final OpportunityRepository _repo;

  @override
  Future<Result<Opportunity>> call(LogActivityParams p) => guard(() async {
        final current = await _repo.getById(p.opportunityId);
        return _repo.save(current.log(p.activity));
      });
}

class DeleteOpportunity implements UseCase<void, String> {
  const DeleteOpportunity(this._repo);
  final OpportunityRepository _repo;

  @override
  Future<Result<void>> call(String id) => guard(() => _repo.delete(id));
}

typedef AssignOpportunityParams = ({String opportunityId, String ownerId, String ownerName});

/// Pasa un lead a otro vendedor (solo administradores; el servidor lo valida).
class AssignOpportunity implements UseCase<Opportunity, AssignOpportunityParams> {
  const AssignOpportunity(this._repo);
  final OpportunityRepository _repo;

  @override
  Future<Result<Opportunity>> call(AssignOpportunityParams p) => guard(
        () => _repo.assign(p.opportunityId, ownerId: p.ownerId, ownerName: p.ownerName),
      );
}
