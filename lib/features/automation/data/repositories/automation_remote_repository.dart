import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../../core/dataconnect/live_cache.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/session/workspace_context.dart';
import '../../domain/entities/automation.dart';
import '../../domain/entities/automation_run.dart';
import '../../domain/repositories/automation_repository.dart';

const _server = QueryFetchPolicy.serverOnly;

/// Reglas y sus pasos en Firebase SQL Connect.
class AutomationRemoteRepository implements AutomationRepository {
  AutomationRemoteRepository(this._crm, this._ws) {
    _cache = LiveCache(_fetch, pollEvery: const Duration(seconds: 60));
  }

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  late final LiveCache<List<Automation>> _cache;
  final _writes = SerialQueue();

  Future<List<Automation>> _fetch() async {
    final res = await _crm.listAutomations(workspaceId: _ws.id).ref().execute(fetchPolicy: _server);
    return [
      for (final a in res.data.automations)
        Automation(
          id: a.id,
          name: a.name,
          active: a.active,
          trigger: switch (a.triggerType) {
            dc.Known(value: dc.TriggerType.STAGE_ENTERED) when a.triggerStageId != null =>
              StageEnteredTrigger(pipelineId: a.triggerPipelineId, stageId: a.triggerStageId!),
            _ => OpportunityCreatedTrigger(pipelineId: a.triggerPipelineId),
          },
          steps: [
            for (final s in a.automationSteps_on_automation)
              ?_stepFromDc(s),
          ],
        ),
    ];
  }

  AutomationStep? _stepFromDc(dc.ListAutomationsAutomationsAutomationStepsOnAutomation s) =>
      switch (s.type) {
        dc.Known(value: dc.StepType.WAIT) => WaitStep(
            id: s.id,
            amount: s.waitAmount ?? 1,
            unit: switch (s.waitUnit) {
              dc.Known(value: dc.WaitUnit.HOURS) => WaitUnit.hours,
              dc.Known(value: dc.WaitUnit.DAYS) => WaitUnit.days,
              _ => WaitUnit.minutes,
            },
          ),
        dc.Known(value: dc.StepType.CONTINUE_IF_IN_STAGE) when s.stageId != null =>
          ContinueIfInStageStep(id: s.id, stageId: s.stageId!),
        dc.Known(value: dc.StepType.MOVE_STAGE) when s.stageId != null =>
          MoveStageStep(id: s.id, stageId: s.stageId!),
        dc.Known(value: dc.StepType.SEND_WHATSAPP) =>
          SendWhatsAppStep(id: s.id, template: s.template ?? ''),
        dc.Known(value: dc.StepType.SEND_EMAIL) =>
          SendEmailStep(id: s.id, subject: s.emailSubject ?? '', body: s.emailBody ?? ''),
        _ => null,
      };

  @override
  Stream<List<Automation>> watchAll() => _cache.watch();

  @override
  Future<List<Automation>> getAll() => _cache.get();

  @override
  Future<Automation> getById(String id) async {
    for (final a in await _cache.get()) {
      if (a.id == id) return a;
    }
    throw const NotFoundFailure('Automatización no encontrada.');
  }

  @override
  Future<Automation> save(Automation a) => _writes.run(() async {
        final ws = _ws.id;
        final prev = (await _cache.get()).where((x) => x.id == a.id).firstOrNull;

        final onlyToggle = prev != null && prev.copyWith(active: a.active) == a;
        if (onlyToggle) {
          await _crm.setAutomationActive(workspaceId: ws, id: a.id, active: a.active).execute();
        } else {
          final trigger = a.trigger;
          await _crm
              .upsertAutomation(
                workspaceId: ws,
                id: a.id,
                name: a.name,
                active: a.active,
                triggerType: switch (trigger) {
                  StageEnteredTrigger() => dc.TriggerType.STAGE_ENTERED,
                  OpportunityCreatedTrigger() => dc.TriggerType.OPPORTUNITY_CREATED,
                },
                triggerPipelineId: trigger.pipelineId,
              )
              .triggerStageId(switch (trigger) {
                StageEnteredTrigger(:final stageId) => stageId,
                OpportunityCreatedTrigger() => null,
              })
              .execute();

          // Equatable compara las listas por contenido.
          if (prev == null || prev != prev.copyWith(steps: a.steps)) {
            await _crm.clearAutomationSteps(workspaceId: ws, automationId: a.id).execute();
            for (final (i, s) in a.steps.indexed) {
              await _insertStep(ws, a.id, i, s);
            }
          }
        }

        final list = [...?_cache.valueOrNull];
        final i = list.indexWhere((x) => x.id == a.id);
        i < 0 ? list.add(a) : list[i] = a;
        _cache.set(list);
        return a;
      });

  Future<void> _insertStep(String ws, String automationId, int position, AutomationStep s) {
    dc.InsertAutomationStepVariablesBuilder b(dc.StepType type) => _crm.insertAutomationStep(
          workspaceId: ws,
          automationId: automationId,
          id: s.id,
          position: position,
          type: type,
        );
    final builder = switch (s) {
      WaitStep(:final amount, :final unit) => b(dc.StepType.WAIT).waitAmount(amount).waitUnit(switch (unit) {
          WaitUnit.minutes => dc.WaitUnit.MINUTES,
          WaitUnit.hours => dc.WaitUnit.HOURS,
          WaitUnit.days => dc.WaitUnit.DAYS,
        }),
      ContinueIfInStageStep(:final stageId) => b(dc.StepType.CONTINUE_IF_IN_STAGE).stageId(stageId),
      MoveStageStep(:final stageId) => b(dc.StepType.MOVE_STAGE).stageId(stageId),
      SendWhatsAppStep(:final template) => b(dc.StepType.SEND_WHATSAPP).template(template),
      SendEmailStep(:final subject, :final body) =>
        b(dc.StepType.SEND_EMAIL).emailSubject(subject).emailBody(body),
    };
    return builder.execute();
  }

  @override
  Future<void> delete(String id) => _writes.run(() async {
        await _crm.deleteAutomation(workspaceId: _ws.id, id: id).execute();
        _cache.set([...?_cache.valueOrNull?.where((a) => a.id != id)]);
      });

  void dispose() => _cache.dispose();
}

/// Historial de ejecuciones en Firebase SQL Connect.
class AutomationRunRemoteRepository implements AutomationRunRepository {
  AutomationRunRemoteRepository(this._crm, this._ws) {
    _cache = LiveCache(_fetch);
  }

  static const _limit = 50;

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  late final LiveCache<List<AutomationRun>> _cache;
  final _writes = SerialQueue();

  Future<List<AutomationRun>> _fetch() async {
    final res =
        await _crm.listRuns(workspaceId: _ws.id, limit: _limit).ref().execute(fetchPolicy: _server);
    return [
      for (final r in res.data.automationRuns)
        AutomationRun(
          id: r.id,
          automationId: r.automationId ?? '',
          automationName: r.automationName,
          opportunityId: r.opportunityId,
          contactName: r.contactName,
          startedAt: r.startedAt.toDateTime(),
          status: _statusFromDc(r.status),
          currentStep: r.currentStep,
          depth: r.depth,
          resumeAt: r.resumeAt?.toDateTime(),
          log: [
            for (final l in r.automationRunLogs_on_run)
              RunLogEntry(at: l.at.toDateTime(), stepIndex: l.stepIndex, text: l.text),
          ],
        ),
    ];
  }

  @override
  Stream<List<AutomationRun>> watchRecent({int limit = 50}) =>
      _cache.watch().map((l) => l.take(limit).toList());

  @override
  Future<AutomationRun> getById(String id) async {
    for (final r in await _cache.get()) {
      if (r.id == id) return r;
    }
    throw const NotFoundFailure('Ejecución no encontrada.');
  }

  @override
  Future<AutomationRun> save(AutomationRun run) => _writes.run(() async {
        final ws = _ws.id;
        final prev = (await _cache.get()).where((r) => r.id == run.id).firstOrNull;

        if (prev == null) {
          await _crm
              .createRun(
                workspaceId: ws,
                id: run.id,
                automationName: run.automationName,
                opportunityId: run.opportunityId,
                contactName: run.contactName,
                status: _statusToDc(run.status),
                currentStep: run.currentStep,
                depth: run.depth,
                startedAt: _ts(run.startedAt),
              )
              .automationId(run.automationId.isEmpty ? null : run.automationId)
              .execute();
        }
        if (prev != null || run.resumeAt != null) {
          final changed = prev == null ||
              prev.status != run.status ||
              prev.currentStep != run.currentStep ||
              prev.resumeAt != run.resumeAt;
          if (changed) {
            await _crm
                .updateRun(
                  workspaceId: ws,
                  id: run.id,
                  status: _statusToDc(run.status),
                  currentStep: run.currentStep,
                )
                .resumeAt(run.resumeAt == null ? null : _ts(run.resumeAt!))
                .finishedAt(run.status.isLive ? null : _ts(DateTime.now()))
                .execute();
          }
        }
        final already = prev?.log.length ?? 0;
        for (final l in run.log.skip(already)) {
          await _crm
              .addRunLog(workspaceId: ws, runId: run.id, at: _ts(l.at), stepIndex: l.stepIndex, text: l.text)
              .execute();
        }

        final list = [...?_cache.valueOrNull];
        final i = list.indexWhere((r) => r.id == run.id);
        i < 0 ? list.insert(0, run) : list[i] = run;
        _cache.set(list);
        return run;
      });

  void dispose() => _cache.dispose();
}

Timestamp _ts(DateTime d) => Timestamp.fromJson(d.toUtc().toIso8601String());

RunStatus _statusFromDc(dc.EnumValue<dc.RunStatus> s) => switch (s) {
      dc.Known(value: dc.RunStatus.RUNNING) => RunStatus.running,
      dc.Known(value: dc.RunStatus.WAITING) => RunStatus.waiting,
      dc.Known(value: dc.RunStatus.COMPLETED) => RunStatus.completed,
      dc.Known(value: dc.RunStatus.STOPPED) => RunStatus.stopped,
      dc.Known(value: dc.RunStatus.CANCELLED) => RunStatus.cancelled,
      _ => RunStatus.failed,
    };

dc.RunStatus _statusToDc(RunStatus s) => switch (s) {
      RunStatus.running => dc.RunStatus.RUNNING,
      RunStatus.waiting => dc.RunStatus.WAITING,
      RunStatus.completed => dc.RunStatus.COMPLETED,
      RunStatus.stopped => dc.RunStatus.STOPPED,
      RunStatus.cancelled => dc.RunStatus.CANCELLED,
      RunStatus.failed => dc.RunStatus.FAILED,
    };
