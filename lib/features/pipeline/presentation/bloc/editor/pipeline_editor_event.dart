part of 'pipeline_editor_bloc.dart';

sealed class PipelineEditorEvent extends Equatable {
  const PipelineEditorEvent();

  @override
  List<Object?> get props => [];
}

class EditorNameChanged extends PipelineEditorEvent {
  const EditorNameChanged(this.name);
  final String name;

  @override
  List<Object?> get props => [name];
}

class EditorStageAdded extends PipelineEditorEvent {
  const EditorStageAdded();
}

class EditorStageRenamed extends PipelineEditorEvent {
  const EditorStageRenamed(this.stageId, this.name);
  final String stageId;
  final String name;

  @override
  List<Object?> get props => [stageId, name];
}

class EditorStageKindChanged extends PipelineEditorEvent {
  const EditorStageKindChanged(this.stageId, this.kind);
  final String stageId;
  final StageKind kind;

  @override
  List<Object?> get props => [stageId, kind];
}

class EditorStageRemoved extends PipelineEditorEvent {
  const EditorStageRemoved(this.stageId);
  final String stageId;

  @override
  List<Object?> get props => [stageId];
}

class EditorStagesReordered extends PipelineEditorEvent {
  /// [newIndex] ya ajustado (onReorderItem).
  const EditorStagesReordered(this.oldIndex, this.newIndex);
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class EditorSubmitted extends PipelineEditorEvent {
  const EditorSubmitted();
}
