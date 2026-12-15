import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/domain_event.dart';
import '../../../../core/utils/id.dart';
import '../../../pipeline/domain/entities/activity.dart';
import '../../../pipeline/domain/repositories/opportunity_repository.dart';
import '../../../pipeline/domain/repositories/pipeline_repository.dart';
import '../../../pipeline/domain/usecases/opportunity_usecases.dart';
import '../entities/automation.dart';
import '../entities/automation_run.dart';
import '../entities/whatsapp_draft.dart';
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
    this.emailSender,
    this.refreshEmailSender,
    this.previewEmails = false,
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
  final ({String email, String name})? Function()? emailSender;
  final Future<void> Function()? refreshEmailSender;
  final bool previewEmails;

  /// Límite de reglas encadenadas. Corta bucles A → B → A.
  static const maxDepth = 4;

  StreamSubscription<DomainEvent>? _sub;
  final _waits = <Timer, Completer<void>>{};

  /// Modo demo: 1 minuto de espera = 1 segundo real.
  bool fastWaits = false;

  void start() {
    _sub ??= _bus.stream.listen(_onEvent);
  }

  Future<void> stop() async {
    final subscription = _sub;
    _sub = null;
    for (final wait in _waits.entries) {
      wait.key.cancel();
      wait.value.complete();
    }
    _waits.clear();
    await subscription?.cancel();
  }

  Future<bool> _waitUntil(DateTime deadline) async {
    while (_sub != null) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) return true;
      // Los temporizadores del navegador tienen un máximo de unos 24 días.
      const maxInterval = Duration(days: 1);
      final done = Completer<void>();
      final timer = Timer(remaining > maxInterval ? maxInterval : remaining, done.complete);
      _waits[timer] = done;
      await done.future;
      _waits.remove(timer);
    }
    return false;
  }

  Future<void> _onEvent(DomainEvent event) async {
    final all = await _automations.getAll();
    if (_sub == null) return;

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
      if (_sub == null) return;
      // Releer: la persona pudo cancelar desde la UI.
      run = await _runs.getById(run.id);
      if (!run.status.isLive) return;
      run = await _runs.save(run.copyWith(currentStep: i, status: RunStatus.running));

      try {
        final keepGoing = await _runStep(a, a.steps[i], i, run, (r) async => run = r);
        if (!keepGoing) return;
      } catch (e) {
        final message = e is Failure ? e.message : 'Error: $e';
        await _runs.save(run.copyWith(status: RunStatus.failed).note(i, message));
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
        final resumeAt = DateTime.now().add(real);
        await save(run
            .copyWith(status: RunStatus.waiting, resumeAt: () => resumeAt)
            .note(i, 'Esperando ${step.label}'));
        if (!await _waitUntil(resumeAt)) return false;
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
        final message = renderTemplate(template, opp, pipeline).trim();
        if (message.isEmpty) {
          throw const ValidationFailure('Escribe un mensaje para WhatsApp.');
        }
        final draft = WhatsAppDraft.prepare(opp.contact.phone, message);
        if (draft == null) {
          throw const ValidationFailure('Agrega un teléfono válido con código de país.');
        }
        await _logActivity(LogActivityParams(
          opp.id,
          Activity(
            at: DateTime.now(),
            type: ActivityType.message,
            text: 'WhatsApp preparado para +${draft.number}',
            byAutomation: a.name,
          ),
        ));
        await save(run.note(i, draft.logText));
        return true;

      case SendEmailStep(:final subject, :final body):
        final to = opp.contact.email.trim();
        if (!isEmailAddressValid(to)) {
          throw const ValidationFailure('Agrega un correo válido al contacto.');
        }
        if (!isEmailTemplateValid(subject, body)) {
          throw const ValidationFailure('Revisa el asunto, el cuerpo y las variables del correo.');
        }
        if (_sub == null) return false;
        var sender = emailSender?.call();
        if (sender == null && refreshEmailSender != null) {
          await refreshEmailSender!();
          if (_sub == null || !(await _runs.getById(run.id)).status.isLive) return false;
          sender = emailSender?.call();
        }
        if (sender == null) {
          throw const ValidationFailure('Inicia sesión con un correo verificado para enviar.');
        }
        // El servidor resuelve el nombre a partir del registro de creación.
        const senderPlaceholder = '{{remitente}}';
        final s = renderTemplate(subject, opp, pipeline, senderName: senderPlaceholder).trim();
        final message = renderEmailBody(
          body,
          opp,
          pipeline,
          senderName: senderPlaceholder,
        ).trim();
        if (!isEmailTemplateValid(s, message)) {
          throw const ValidationFailure('El asunto o el cuerpo quedaron incompletos al sustituir las variables.');
        }
        if (previewEmails) {
          await save(run.note(
            i,
            'Simulación de correo (sin envío)\nDe: Quien creó la oportunidad\n'
            'Para: ${opp.contact.name} <$to>\n'
            'Asunto: ${s.replaceAll(senderPlaceholder, 'Nombre de quien creó la oportunidad')}\n\n'
            "${message.replaceAll(senderPlaceholder, 'Nombre de quien creó la oportunidad')}",
          ));
          return true;
        }
        await _messaging.sendEmail(
          opportunityId: opp.id,
          from: sender.email,
          to: to,
          subject: s,
          body: message,
        );
        await _logActivity(LogActivityParams(
          opp.id,
          Activity(at: DateTime.now(), type: ActivityType.message, text: 'Correo: $s', byAutomation: a.name),
        ));
        await save(run.note(i, 'Correo aceptado por el servidor para $to'));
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
