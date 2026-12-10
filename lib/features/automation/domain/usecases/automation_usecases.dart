import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../pipeline/domain/repositories/pipeline_repository.dart';
import '../entities/automation.dart';
import '../entities/automation_run.dart';
import '../repositories/automation_repository.dart';
import '../services/template_renderer.dart';

class WatchAutomations implements StreamUseCase<List<Automation>, NoParams> {
  const WatchAutomations(this._repo);
  final AutomationRepository _repo;

  @override
  Stream<List<Automation>> call(NoParams params) => _repo.watchAll();
}

class WatchAutomationRuns implements StreamUseCase<List<AutomationRun>, NoParams> {
  const WatchAutomationRuns(this._repo);
  final AutomationRunRepository _repo;

  @override
  Stream<List<AutomationRun>> call(NoParams params) => _repo.watchRecent();
}

/// Valida que la regla apunte a etapas reales del pipeline.
class SaveAutomation implements UseCase<Automation, Automation> {
  const SaveAutomation(this._repo, this._pipelines);
  final AutomationRepository _repo;
  final PipelineRepository _pipelines;

  @override
  Future<Result<Automation>> call(Automation a) => guard(() async {
        if (a.name.trim().isEmpty) {
          throw const ValidationFailure('Ponle nombre a la automatización.');
        }
        if (a.steps.isEmpty) {
          throw const ValidationFailure('Agrega al menos un paso.');
        }
        final pipeline = await _pipelines.getById(a.trigger.pipelineId);
        final stageIds = pipeline.stages.map((s) => s.id).toSet();
        bool missing(String id) => !stageIds.contains(id);

        if (a.trigger case StageEnteredTrigger(:final stageId) when missing(stageId)) {
          throw const ValidationFailure('El disparador usa una etapa que ya no existe.');
        }
        for (final step in a.steps) {
          final bad = switch (step) {
            MoveStageStep(:final stageId) => missing(stageId),
            ContinueIfInStageStep(:final stageId) => missing(stageId),
            WaitStep(:final amount) => amount <= 0,
            SendWhatsAppStep(:final template) => template.trim().isEmpty,
            SendEmailStep(:final subject, :final body) =>
              !isEmailTemplateValid(subject, body),
          };
          if (bad) {
            throw ValidationFailure('Revisa el paso ${a.steps.indexOf(step) + 1}: está incompleto.');
          }
        }
        return _repo.save(a);
      });
}

class ToggleAutomation implements UseCase<Automation, String> {
  const ToggleAutomation(this._repo);
  final AutomationRepository _repo;

  @override
  Future<Result<Automation>> call(String id) => guard(() async {
        final a = await _repo.getById(id);
        return _repo.save(a.copyWith(active: !a.active));
      });
}

class DeleteAutomation implements UseCase<void, String> {
  const DeleteAutomation(this._repo);
  final AutomationRepository _repo;

  @override
  Future<Result<void>> call(String id) => guard(() => _repo.delete(id));
}

class CancelAutomationRun implements UseCase<AutomationRun, String> {
  const CancelAutomationRun(this._runs);
  final AutomationRunRepository _runs;

  @override
  Future<Result<AutomationRun>> call(String id) => guard(() async {
        final run = await _runs.getById(id);
        if (!run.status.isLive) return run;
        return _runs.save(run
            .copyWith(status: RunStatus.cancelled, resumeAt: () => null)
            .note(run.currentStep, 'Cancelada a mano'));
      });
}
