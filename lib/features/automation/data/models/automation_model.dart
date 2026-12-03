import '../../domain/entities/automation.dart';
import '../../domain/entities/automation_run.dart';

class AutomationModel {
  const AutomationModel._();

  static Automation fromJson(Map<String, dynamic> j) => Automation(
        id: j['id'] as String,
        name: j['name'] as String,
        active: j['active'] as bool? ?? true,
        trigger: _triggerFromJson(j['trigger'] as Map<String, dynamic>),
        steps: [
          for (final s in (j['steps'] as List).cast<Map<String, dynamic>>()) _stepFromJson(s),
        ],
      );

  static Map<String, dynamic> toJson(Automation a) => {
        'id': a.id,
        'name': a.name,
        'active': a.active,
        'trigger': switch (a.trigger) {
          StageEnteredTrigger t => {
              'type': 'stage_entered',
              'pipeline_id': t.pipelineId,
              'stage_id': t.stageId,
            },
          OpportunityCreatedTrigger t => {
              'type': 'opportunity_created',
              'pipeline_id': t.pipelineId,
            },
        },
        'steps': [for (final s in a.steps) _stepToJson(s)],
      };

  static AutomationTrigger _triggerFromJson(Map<String, dynamic> j) =>
      switch (j['type']) {
        'stage_entered' => StageEnteredTrigger(
            pipelineId: j['pipeline_id'] as String,
            stageId: j['stage_id'] as String,
          ),
        'opportunity_created' =>
          OpportunityCreatedTrigger(pipelineId: j['pipeline_id'] as String),
        final t => throw FormatException('Disparador desconocido: $t'),
      };

  static AutomationStep _stepFromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    return switch (j['type']) {
      'wait' => WaitStep(
          id: id,
          amount: j['amount'] as int,
          unit: WaitUnit.values.byName(j['unit'] as String),
        ),
      'continue_if_in_stage' => ContinueIfInStageStep(id: id, stageId: j['stage_id'] as String),
      'whatsapp' => SendWhatsAppStep(id: id, template: j['template'] as String),
      'email' => SendEmailStep(id: id, subject: j['subject'] as String, body: j['body'] as String),
      'move_stage' => MoveStageStep(id: id, stageId: j['stage_id'] as String),
      final t => throw FormatException('Paso desconocido: $t'),
    };
  }

  static Map<String, dynamic> _stepToJson(AutomationStep s) => switch (s) {
        WaitStep() => {'id': s.id, 'type': 'wait', 'amount': s.amount, 'unit': s.unit.name},
        ContinueIfInStageStep() => {'id': s.id, 'type': 'continue_if_in_stage', 'stage_id': s.stageId},
        SendWhatsAppStep() => {'id': s.id, 'type': 'whatsapp', 'template': s.template},
        SendEmailStep() => {'id': s.id, 'type': 'email', 'subject': s.subject, 'body': s.body},
        MoveStageStep() => {'id': s.id, 'type': 'move_stage', 'stage_id': s.stageId},
      };
}

class AutomationRunModel {
  const AutomationRunModel._();

  static AutomationRun fromJson(Map<String, dynamic> j) => AutomationRun(
        id: j['id'] as String,
        automationId: j['automation_id'] as String,
        automationName: j['automation_name'] as String,
        opportunityId: j['opportunity_id'] as String,
        contactName: j['contact_name'] as String,
        startedAt: DateTime.parse(j['started_at'] as String),
        status: RunStatus.values.byName(j['status'] as String),
        currentStep: j['current_step'] as int,
        depth: j['depth'] as int? ?? 0,
        resumeAt: j['resume_at'] == null ? null : DateTime.parse(j['resume_at'] as String),
        log: [
          for (final l in (j['log'] as List).cast<Map<String, dynamic>>())
            RunLogEntry(
              at: DateTime.parse(l['at'] as String),
              stepIndex: l['step'] as int,
              text: l['text'] as String,
            ),
        ],
      );

  static Map<String, dynamic> toJson(AutomationRun r) => {
        'id': r.id,
        'automation_id': r.automationId,
        'automation_name': r.automationName,
        'opportunity_id': r.opportunityId,
        'contact_name': r.contactName,
        'started_at': r.startedAt.toIso8601String(),
        'status': r.status.name,
        'current_step': r.currentStep,
        'depth': r.depth,
        'resume_at': r.resumeAt?.toIso8601String(),
        'log': [
          for (final l in r.log)
            {'at': l.at.toIso8601String(), 'step': l.stepIndex, 'text': l.text},
        ],
      };
}
