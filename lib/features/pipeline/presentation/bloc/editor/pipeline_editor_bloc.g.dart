// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_editor_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension PipelineEditorStateMap on PipelineEditorState {
  R map<R>({
    required R Function(EditorEditing value) editing,
    required R Function(EditorSaved value) saved,
  }) {
    final self = this;
    return switch (self) {
      EditorEditing() => editing(self),
      EditorSaved() => saved(self),
    };
  }

  R maybeMap<R>({
    R Function(EditorEditing value)? editing,
    R Function(EditorSaved value)? saved,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      EditorEditing() => editing != null ? editing(self) : orElse(),
      EditorSaved() => saved != null ? saved(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(EditorEditing value)? editing,
    R Function(EditorSaved value)? saved,
  }) {
    final self = this;
    return switch (self) {
      EditorEditing() => editing?.call(self),
      EditorSaved() => saved?.call(self),
    };
  }
}
