// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipelines_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension PipelinesStateMap on PipelinesState {
  R map<R>({
    required R Function(PipelinesLoading value) loading,
    required R Function(PipelinesFailure value) failure,
    required R Function(PipelinesLoaded value) loaded,
  }) {
    final self = this;
    return switch (self) {
      PipelinesLoading() => loading(self),
      PipelinesFailure() => failure(self),
      PipelinesLoaded() => loaded(self),
    };
  }

  R maybeMap<R>({
    R Function(PipelinesLoading value)? loading,
    R Function(PipelinesFailure value)? failure,
    R Function(PipelinesLoaded value)? loaded,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      PipelinesLoading() => loading != null ? loading(self) : orElse(),
      PipelinesFailure() => failure != null ? failure(self) : orElse(),
      PipelinesLoaded() => loaded != null ? loaded(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(PipelinesLoading value)? loading,
    R Function(PipelinesFailure value)? failure,
    R Function(PipelinesLoaded value)? loaded,
  }) {
    final self = this;
    return switch (self) {
      PipelinesLoading() => loading?.call(self),
      PipelinesFailure() => failure?.call(self),
      PipelinesLoaded() => loaded?.call(self),
    };
  }
}
