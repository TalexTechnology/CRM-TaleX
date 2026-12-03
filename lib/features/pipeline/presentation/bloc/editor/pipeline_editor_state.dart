part of 'pipeline_editor_bloc.dart';

@blocUnion
sealed class PipelineEditorState extends Equatable {
  const PipelineEditorState();
}

class EditorEditing extends PipelineEditorState {
  const EditorEditing({
    required this.draft,
    required this.isNew,
    this.saving = false,
    this.error,
  });

  final Pipeline draft;
  final bool isNew;
  final bool saving;
  final String? error;

  EditorEditing copyWith({Pipeline? draft, bool? saving, String? Function()? error}) =>
      EditorEditing(
        draft: draft ?? this.draft,
        isNew: isNew,
        saving: saving ?? this.saving,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [draft, isNew, saving, error];
}

class EditorSaved extends PipelineEditorState {
  const EditorSaved(this.pipeline, {required this.wasNew});
  final Pipeline pipeline;
  final bool wasNew;

  @override
  List<Object?> get props => [pipeline, wasNew];
}
