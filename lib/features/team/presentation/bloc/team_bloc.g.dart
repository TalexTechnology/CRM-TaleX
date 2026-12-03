// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension TeamStateMap on TeamState {
  R map<R>({
    required R Function(TeamLoading value) loading,
    required R Function(TeamFailure value) failure,
    required R Function(TeamLoaded value) loaded,
  }) {
    final self = this;
    return switch (self) {
      TeamLoading() => loading(self),
      TeamFailure() => failure(self),
      TeamLoaded() => loaded(self),
    };
  }

  R maybeMap<R>({
    R Function(TeamLoading value)? loading,
    R Function(TeamFailure value)? failure,
    R Function(TeamLoaded value)? loaded,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      TeamLoading() => loading != null ? loading(self) : orElse(),
      TeamFailure() => failure != null ? failure(self) : orElse(),
      TeamLoaded() => loaded != null ? loaded(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(TeamLoading value)? loading,
    R Function(TeamFailure value)? failure,
    R Function(TeamLoaded value)? loaded,
  }) {
    final self = this;
    return switch (self) {
      TeamLoading() => loading?.call(self),
      TeamFailure() => failure?.call(self),
      TeamLoaded() => loaded?.call(self),
    };
  }
}
