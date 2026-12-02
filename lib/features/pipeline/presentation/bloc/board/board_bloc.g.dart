// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'board_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension BoardStateMap on BoardState {
  R map<R>({
    required R Function(BoardLoading value) loading,
    required R Function(BoardEmpty value) empty,
    required R Function(BoardFailure value) failure,
    required R Function(BoardLoaded value) loaded,
  }) {
    final self = this;
    return switch (self) {
      BoardLoading() => loading(self),
      BoardEmpty() => empty(self),
      BoardFailure() => failure(self),
      BoardLoaded() => loaded(self),
    };
  }

  R maybeMap<R>({
    R Function(BoardLoading value)? loading,
    R Function(BoardEmpty value)? empty,
    R Function(BoardFailure value)? failure,
    R Function(BoardLoaded value)? loaded,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      BoardLoading() => loading != null ? loading(self) : orElse(),
      BoardEmpty() => empty != null ? empty(self) : orElse(),
      BoardFailure() => failure != null ? failure(self) : orElse(),
      BoardLoaded() => loaded != null ? loaded(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(BoardLoading value)? loading,
    R Function(BoardEmpty value)? empty,
    R Function(BoardFailure value)? failure,
    R Function(BoardLoaded value)? loaded,
  }) {
    final self = this;
    return switch (self) {
      BoardLoading() => loading?.call(self),
      BoardEmpty() => empty?.call(self),
      BoardFailure() => failure?.call(self),
      BoardLoaded() => loaded?.call(self),
    };
  }
}
