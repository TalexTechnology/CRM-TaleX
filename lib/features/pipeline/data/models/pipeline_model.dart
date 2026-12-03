import '../../domain/entities/pipeline.dart';
import '../../domain/entities/stage.dart';

/// DTO. Traduce JSON (API / almacenamiento) <-> entidad de dominio.
class PipelineModel {
  const PipelineModel._();

  static Pipeline fromJson(Map<String, dynamic> j) => Pipeline(
        id: j['id'] as String,
        name: j['name'] as String,
        stages: [
          for (final s in (j['stages'] as List).cast<Map<String, dynamic>>())
            Stage(
              id: s['id'] as String,
              name: s['name'] as String,
              kind: StageKind.values.byName(s['kind'] as String? ?? 'open'),
            ),
        ],
      );

  static Map<String, dynamic> toJson(Pipeline p) => {
        'id': p.id,
        'name': p.name,
        'stages': [
          for (final s in p.stages) {'id': s.id, 'name': s.name, 'kind': s.kind.name},
        ],
      };
}
