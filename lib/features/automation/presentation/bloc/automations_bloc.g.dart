// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'automations_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension AutomationsStateMap on AutomationsState {
  R map<R>({
    required R Function(AutomationsLoading value) loading,
    required R Function(AutomationsFailure value) failure,
    required R Function(AutomationsLoaded value) loaded,
  }) {
    final self = this;
    return switch (self) {
      AutomationsLoading() => loading(self),
      AutomationsFailure() => failure(self),
      AutomationsLoaded() => loaded(self),
    };
  }

  R maybeMap<R>({
    R Function(AutomationsLoading value)? loading,
    R Function(AutomationsFailure value)? failure,
    R Function(AutomationsLoaded value)? loaded,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      AutomationsLoading() => loading != null ? loading(self) : orElse(),
      AutomationsFailure() => failure != null ? failure(self) : orElse(),
      AutomationsLoaded() => loaded != null ? loaded(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(AutomationsLoading value)? loading,
    R Function(AutomationsFailure value)? failure,
    R Function(AutomationsLoaded value)? loaded,
  }) {
    final self = this;
    return switch (self) {
      AutomationsLoading() => loading?.call(self),
      AutomationsFailure() => failure?.call(self),
      AutomationsLoaded() => loaded?.call(self),
    };
  }
}
