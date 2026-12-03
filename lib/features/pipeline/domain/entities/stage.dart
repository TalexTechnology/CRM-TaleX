import 'package:equatable/equatable.dart';

/// Qué significa una etapa para el negocio. Define color y métricas.
enum StageKind {
  open('Abierta'),
  risk('En riesgo'),
  won('Ganada'),
  lost('Perdida');

  const StageKind(this.label);
  final String label;
}

class Stage extends Equatable {
  const Stage({
    required this.id,
    required this.name,
    this.kind = StageKind.open,
  });

  final String id;
  final String name;
  final StageKind kind;

  Stage copyWith({String? name, StageKind? kind}) =>
      Stage(id: id, name: name ?? this.name, kind: kind ?? this.kind);

  @override
  List<Object?> get props => [id, name, kind];
}
