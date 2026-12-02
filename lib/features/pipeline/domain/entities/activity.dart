import 'package:equatable/equatable.dart';

enum ActivityType { created, stageChanged, message, note, edited }

/// Línea de historial de una oportunidad. La escribe la persona o una regla.
class Activity extends Equatable {
  const Activity({
    required this.at,
    required this.type,
    required this.text,
    this.byAutomation,
  });

  final DateTime at;
  final ActivityType type;
  final String text;

  /// Nombre de la automatización que la generó, si aplica.
  final String? byAutomation;

  @override
  List<Object?> get props => [at, type, text, byAutomation];
}
