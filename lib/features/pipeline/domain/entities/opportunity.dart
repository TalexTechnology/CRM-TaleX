import 'package:equatable/equatable.dart';

import 'activity.dart';
import 'contact.dart';

class Opportunity extends Equatable {
  const Opportunity({
    required this.id,
    required this.pipelineId,
    required this.stageId,
    required this.contact,
    required this.value,
    required this.createdAt,
    required this.stageChangedAt,
    this.currency = 'USD',
    this.scheduledAt,
    this.notes = '',
    this.activity = const [],
    this.ownerId,
    this.ownerName = '',
  });

  final String id;
  final String pipelineId;
  final String stageId;
  final Contact contact;
  final double value;
  final String currency;
  final DateTime createdAt;
  final DateTime stageChangedAt;

  /// Llamada o reunión agendada.
  final DateTime? scheduledAt;
  final String notes;

  /// Más reciente primero.
  final List<Activity> activity;

  /// Vendedor responsable (uid). Null = sin asignar.
  final String? ownerId;
  final String ownerName;

  Opportunity copyWith({
    String? stageId,
    Contact? contact,
    double? value,
    String? currency,
    DateTime? stageChangedAt,
    DateTime? Function()? scheduledAt,
    String? notes,
    List<Activity>? activity,
    String? Function()? ownerId,
    String? ownerName,
  }) =>
      Opportunity(
        id: id,
        pipelineId: pipelineId,
        stageId: stageId ?? this.stageId,
        contact: contact ?? this.contact,
        value: value ?? this.value,
        currency: currency ?? this.currency,
        createdAt: createdAt,
        stageChangedAt: stageChangedAt ?? this.stageChangedAt,
        scheduledAt: scheduledAt != null ? scheduledAt() : this.scheduledAt,
        notes: notes ?? this.notes,
        activity: activity ?? this.activity,
        ownerId: ownerId != null ? ownerId() : this.ownerId,
        ownerName: ownerName ?? this.ownerName,
      );

  Opportunity log(Activity entry) => copyWith(activity: [entry, ...activity]);

  @override
  List<Object?> get props => [
        id, pipelineId, stageId, contact, value, currency, createdAt,
        stageChangedAt, scheduledAt, notes, activity, ownerId, ownerName,
      ];
}
