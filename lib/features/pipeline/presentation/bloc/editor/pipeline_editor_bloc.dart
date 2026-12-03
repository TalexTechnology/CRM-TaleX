import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../../core/utils/id.dart';
import '../../../domain/entities/pipeline.dart';
import '../../../domain/entities/stage.dart';
import '../../../domain/usecases/pipeline_usecases.dart';

part 'pipeline_editor_event.dart';
part 'pipeline_editor_state.dart';
part 'pipeline_editor_bloc.g.dart';

/// Borrador de "Crear / editar pipeline".
class PipelineEditorBloc extends Bloc<PipelineEditorEvent, PipelineEditorState> {
  PipelineEditorBloc({required SavePipeline savePipeline, Pipeline? initial})
      : _save = savePipeline,
        super(EditorEditing(
          draft: initial ?? _blank(),
          isNew: initial == null,
        )) {
    on<EditorNameChanged>((e, emit) => _edit(emit, (d) => d.copyWith(name: e.name)));
    on<EditorStageAdded>((e, emit) => _edit(
          emit,
          (d) => d.copyWith(stages: [...d.stages, Stage(id: newId(), name: '')]),
        ));
    on<EditorStageRenamed>((e, emit) => _edit(emit, (d) => d.copyWith(stages: [
          for (final s in d.stages) s.id == e.stageId ? s.copyWith(name: e.name) : s,
        ])));
    on<EditorStageKindChanged>((e, emit) => _edit(emit, (d) => d.copyWith(stages: [
          for (final s in d.stages) s.id == e.stageId ? s.copyWith(kind: e.kind) : s,
        ])));
    on<EditorStageRemoved>((e, emit) => _edit(
          emit,
          (d) => d.copyWith(stages: d.stages.where((s) => s.id != e.stageId).toList()),
        ));
    on<EditorStagesReordered>((e, emit) => _edit(emit, (d) {
          final list = [...d.stages];
          final item = list.removeAt(e.oldIndex);
          list.insert(e.newIndex, item);
          return d.copyWith(stages: list);
        }));
    on<EditorSubmitted>(_onSubmitted);
  }

  final SavePipeline _save;

  /// Etapas sugeridas para un pipeline nuevo. Se pueden editar antes de crear.
  static const suggestedStages = [
    ('Nuevo lead', StageKind.open),
    ('Contactado', StageKind.open),
    ('Calificado', StageKind.open),
    ('Llamada agendada', StageKind.open),
    ('Asistió', StageKind.open),
    ('No asistió', StageKind.risk),
    ('Seguimiento', StageKind.open),
    ('Cerrado', StageKind.won),
  ];

  static Pipeline _blank() => Pipeline(
        id: newId(),
        name: '',
        stages: [
          for (final (name, kind) in suggestedStages) Stage(id: newId(), name: name, kind: kind),
        ],
      );

  void _edit(Emitter<PipelineEditorState> emit, Pipeline Function(Pipeline) change) {
    final s = state;
    if (s is EditorEditing) emit(s.copyWith(draft: change(s.draft), error: () => null));
  }

  Future<void> _onSubmitted(EditorSubmitted e, Emitter<PipelineEditorState> emit) async {
    final s = state;
    if (s is! EditorEditing || s.saving) return;
    emit(s.copyWith(saving: true, error: () => null));
    final result = await _save(s.draft);
    emit(result.fold(
      (f) => s.copyWith(saving: false, error: () => f.message),
      (p) => EditorSaved(p, wasNew: s.isNew),
    ));
  }
}
