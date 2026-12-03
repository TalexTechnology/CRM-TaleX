import 'package:equatable/equatable.dart';

import 'stage.dart';

class Pipeline extends Equatable {
  const Pipeline({
    required this.id,
    required this.name,
    required this.stages,
  });

  final String id;
  final String name;

  /// Orden = orden de columnas en el tablero.
  final List<Stage> stages;

  Stage? stageById(String id) {
    for (final s in stages) {
      if (s.id == id) return s;
    }
    return null;
  }

  Pipeline copyWith({String? name, List<Stage>? stages}) => Pipeline(
        id: id,
        name: name ?? this.name,
        stages: stages ?? this.stages,
      );

  @override
  List<Object?> get props => [id, name, stages];
}
