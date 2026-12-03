// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_bloc.dart';

// **************************************************************************
// BlocUnionGenerator
// **************************************************************************

extension SessionStateMap on SessionState {
  R map<R>({
    required R Function(SessionLoading value) loading,
    required R Function(SessionSignedOut value) signedOut,
    required R Function(SessionNeedsWorkspace value) needsWorkspace,
    required R Function(SessionFailure value) failure,
    required R Function(SessionReady value) ready,
  }) {
    final self = this;
    return switch (self) {
      SessionLoading() => loading(self),
      SessionSignedOut() => signedOut(self),
      SessionNeedsWorkspace() => needsWorkspace(self),
      SessionFailure() => failure(self),
      SessionReady() => ready(self),
    };
  }

  R maybeMap<R>({
    R Function(SessionLoading value)? loading,
    R Function(SessionSignedOut value)? signedOut,
    R Function(SessionNeedsWorkspace value)? needsWorkspace,
    R Function(SessionFailure value)? failure,
    R Function(SessionReady value)? ready,
    required R Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      SessionLoading() => loading != null ? loading(self) : orElse(),
      SessionSignedOut() => signedOut != null ? signedOut(self) : orElse(),
      SessionNeedsWorkspace() =>
        needsWorkspace != null ? needsWorkspace(self) : orElse(),
      SessionFailure() => failure != null ? failure(self) : orElse(),
      SessionReady() => ready != null ? ready(self) : orElse(),
    };
  }

  R? mapOrNull<R>({
    R Function(SessionLoading value)? loading,
    R Function(SessionSignedOut value)? signedOut,
    R Function(SessionNeedsWorkspace value)? needsWorkspace,
    R Function(SessionFailure value)? failure,
    R Function(SessionReady value)? ready,
  }) {
    final self = this;
    return switch (self) {
      SessionLoading() => loading?.call(self),
      SessionSignedOut() => signedOut?.call(self),
      SessionNeedsWorkspace() => needsWorkspace?.call(self),
      SessionFailure() => failure?.call(self),
      SessionReady() => ready?.call(self),
    };
  }
}
