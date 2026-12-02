import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/events/domain_event.dart';
import '../../../../core/utils/id.dart';
import '../../../pipeline/domain/entities/activity.dart';
import '../../../pipeline/domain/repositories/opportunity_repository.dart';
import '../../../pipeline/domain/repositories/pipeline_repository.dart';
import '../../../pipeline/domain/usecases/opportunity_usecases.dart';
import '../entities/automation.dart';
import '../entities/automation_run.dart';
import '../repositories/automation_repository.dart';
import 'template_renderer.dart';

/// Motor de reglas. Escucha el bus de dominio, busca reglas activas cuyo
/// disparador coincide y ejecuta sus pasos en orden.
///
/// Corre en el cliente para la demo. En producción esta misma lógica vive
/// en un worker (Edge Function / cola) porque las esperas sobreviven al
/// navegador cerrado.
class AutomationEngine {
  AutomationEngine({
    required DomainEventBus bus,
    required AutomationRepository automations,
    required AutomationRunRepository runs,
    required OpportunityRepository opportunities,
    required PipelineRepository pipelines,
    required MoveOpportunity moveOpportunity,
    required LogActivity logActivity,
    required MessagingGateway messaging,
  })  : _bus = bus,
        _automations = automations,
        _runs = runs,
        _opps = opportunities,
        _pipelines = pipelines,
        _move = moveOpportunity,
        _logActivity = logActivity,
        _messaging = messaging;

  final DomainEventBus _bus;
  final AutomationRepository _automations;
  final AutomationRunRepository _runs;
  final OpportunityRepository _opps;
  final PipelineRepository _pipelines;
  final MoveOpportunity _move;
  final LogActivity _logActivity;
  final MessagingGateway _messaging;

  /// Límite de reglas encadenadas. Corta bucles A → B → A.
  static const maxDepth = 4;

  StreamSubscription<DomainEvent>? _sub;

  /// Modo demo: 1 minuto de espera = 1 segundo real.
  bool fastWaits = true;

  void start() {
    _sub ??= _bus.stream.listen(_onEvent);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }

  Future<void> _onEvent(DomainEvent event) async {
    final all = await _automations.getAll();

    var depth = 0;
    String? parentAutomationId;
    if (event case OpportunityStageChanged(:final causedByRunId?)) {
      final parent = await _runs.getById(causedByRunId);
      depth = parent.depth + 1;
      parentAutomationId = parent.automationId;
    }
    if (depth > maxDepth) return;

    for (final a in all.where((a) => a.active && _matches(a.trigger, event))) {
      // Una regla nunca se redispara a sí misma.
      if (a.id == parentAutomationId) continue;
      final oppId = switch (event) {
        OpportunityStageChanged(:final opportunityId) => opportunityId,
        OpportunityCreated(:final opportunityId) => opportunityId,
      };
      unawaited(_execute(a, oppId, depth, _describe(event)));
    }
  }

  bool _matches(AutomationTrigger t, DomainEvent e) => switch ((t, e)) {
        (StageEnteredTrigger(:final pipelineId, :final stageId), OpportunityStageChanged ev) =>
          ev.pipelineId == pipelineId && ev.toStageId == stageId,
        (OpportunityCreatedTrigger(:final pipelineId), OpportunityCreated ev) =>
          ev.pipelineId == pipelineId,
        _ => false,
      };

  String _describe(DomainEvent e) => switch (e) {
        OpportunityStageChanged() => 'Disparada por cambio de etapa',
        OpportunityCreated() => 'Disparada por oportunidad nueva',
      };

  Future<void> _execute(Automation a, String oppId, int depth, String reason) async {
    final opp = await _opps.getById(oppId);
    var run = await _runs.save(AutomationRun(
      id: newId(),
      automationId: a.id,
      automationName: a.name,
      opportunityId: oppId,
      contactName: opp.contact.name,
      startedAt: DateTime.now(),
      status: RunStatus.running,
      currentStep: 0,
      depth: depth,
    ).note(-1, reason));

    for (var i = 0; i < a.steps.length; i++) {
      // Releer: la persona pudo cancelar desde la UI.
      run = await _runs.getById(run.id);
      if (!run.status.isLive) return;
      run = await _runs.save(run.copyWith(currentStep: i, status: RunStatus.running));

      try {
        final keepGoing = await _runStep(a, a.steps[i], i, run, (r) async => run = r);
        if (!keepGoing) return;
      } catch (e) {
        await _runs.save(run.copyWith(status: RunStatus.failed).note(i, 'Error: $e'));
        return;
      }
    }

    run = await _runs.getById(run.id);
    if (run.status.isLive) {
      await _runs.save(run
          .copyWith(status: RunStatus.completed, currentStep: a.steps.length)
          .note(a.steps.length, 'Terminada'));
    }
  }

  /// Devuelve false si la ejecución debe parar.
  Future<bool> _runStep(
    Automation a,
    AutomationStep step,
    int i,
    AutomationRun run,
    Future<void> Function(AutomationRun) update,
  ) async {
    Future<AutomationRun> save(AutomationRun r) async {
      final saved = await _runs.save(r);
      await update(saved);
      return saved;
    }

    final opp = await _opps.getById(run.opportunityId);
    final pipeline = await _pipelines.getById(opp.pipelineId);

    switch (step) {
      case WaitStep():
        final real = fastWaits
            ? Duration(milliseconds: step.duration.inSeconds * 1000 ~/ 60)
            : step.duration;
        await save(run
            .copyWith(status: RunStatus.waiting, resumeAt: () => DateTime.now().add(real))
            .note(i, 'Esperando ${step.label}'));
        await Future<void>.delayed(real);
        final fresh = await _runs.getById(run.id);
        if (!fresh.status.isLive) return false;
        await save(fresh.copyWith(status: RunStatus.running, resumeAt: () => null));
        return true;

      case ContinueIfInStageStep(:final stageId):
        if (opp.stageId != stageId) {
          final now = pipeline.stageById(opp.stageId)?.name ?? 'otra etapa';
          await save(run
              .copyWith(status: RunStatus.stopped)
              .note(i, 'Detenida: ya está en $now'));
          return false;
        }
        await save(run.note(i, 'Sigue en ${pipeline.stageById(stageId)?.name}'));
        return true;

      case SendWhatsAppStep(:final template):
        if (opp.contact.phone.isEmpty) {
          await save(run.copyWith(status: RunStatus.failed).note(i, 'Sin teléfono'));
          return false;
        }
        final text = renderTemplate(template, opp, pipeline);
        await _messaging.sendWhatsApp(phone: opp.contact.phone, text: text);
        await _logActivity(LogActivityParams(
          opp.id,
          Activity(at: DateTime.now(), type: ActivityType.message, text: 'WhatsApp: $text', byAutomation: a.name),
        ));
        await save(run.note(i, 'WhatsApp enviado a ${opp.contact.phone}'));
        return true;

      case SendEmailStep(:final subject, :final body):
        if (opp.contact.email.isEmpty) {
          await save(run.copyWith(status: RunStatus.failed).note(i, 'Sin correo'));
          return false;
        }
        final s = renderTemplate(subject, opp, pipeline);
        await _messaging.sendEmail(
          to: opp.contact.email,
          subject: s,
          body: renderTemplate(body, opp, pipeline),
        );
        await _logActivity(LogActivityParams(
          opp.id,
          Activity(at: DateTime.now(), type: ActivityType.message, text: 'Correo: $s', byAutomation: a.name),
        ));
        await save(run.note(i, 'Correo enviado a ${opp.contact.email}'));
        return true;

      case MoveStageStep(:final stageId):
        final result = await _move(MoveOpportunityParams(
          opportunityId: opp.id,
          toStageId: stageId,
          byAutomation: a.name,
          runId: run.id,
        ));
        if (result case Err(:final failure)) {
          await save(run.copyWith(status: RunStatus.failed).note(i, failure.message));
          return false;
        }
        await save(run.note(i, 'Movida a ${pipeline.stageById(stageId)?.name}'));
        return true;
    }
  }
}
