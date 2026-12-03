import '../../domain/entities/activity.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/opportunity.dart';

class OpportunityModel {
  const OpportunityModel._();

  static Opportunity fromJson(Map<String, dynamic> j) {
    final c = j['contact'] as Map<String, dynamic>;
    return Opportunity(
      id: j['id'] as String,
      pipelineId: j['pipeline_id'] as String,
      stageId: j['stage_id'] as String,
      contact: Contact(
        name: c['name'] as String,
        company: c['company'] as String? ?? '',
        phone: c['phone'] as String? ?? '',
        email: c['email'] as String? ?? '',
      ),
      value: (j['value'] as num).toDouble(),
      currency: j['currency'] as String? ?? 'USD',
      createdAt: DateTime.parse(j['created_at'] as String),
      stageChangedAt: DateTime.parse(j['stage_changed_at'] as String),
      scheduledAt: j['scheduled_at'] == null
          ? null
          : DateTime.parse(j['scheduled_at'] as String),
      notes: j['notes'] as String? ?? '',
      ownerId: j['owner_id'] as String?,
      ownerName: j['owner_name'] as String? ?? '',
      activity: [
        for (final a in (j['activity'] as List? ?? const []).cast<Map<String, dynamic>>())
          Activity(
            at: DateTime.parse(a['at'] as String),
            type: ActivityType.values.byName(a['type'] as String),
            text: a['text'] as String,
            byAutomation: a['by_automation'] as String?,
          ),
      ],
    );
  }

  static Map<String, dynamic> toJson(Opportunity o) => {
        'id': o.id,
        'pipeline_id': o.pipelineId,
        'stage_id': o.stageId,
        'contact': {
          'name': o.contact.name,
          'company': o.contact.company,
          'phone': o.contact.phone,
          'email': o.contact.email,
        },
        'value': o.value,
        'currency': o.currency,
        'created_at': o.createdAt.toIso8601String(),
        'stage_changed_at': o.stageChangedAt.toIso8601String(),
        'scheduled_at': o.scheduledAt?.toIso8601String(),
        'notes': o.notes,
        'owner_id': o.ownerId,
        'owner_name': o.ownerName,
        'activity': [
          for (final a in o.activity)
            {
              'at': a.at.toIso8601String(),
              'type': a.type.name,
              'text': a.text,
              'by_automation': a.byAutomation,
            },
        ],
      };
}
