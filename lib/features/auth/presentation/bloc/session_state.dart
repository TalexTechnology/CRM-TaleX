part of 'session_bloc.dart';

@blocUnion
sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

class SessionSignedOut extends SessionState {
  const SessionSignedOut({this.busy = false, this.error});
  final bool busy;
  final String? error;

  @override
  List<Object?> get props => [busy, error];
}

class SessionNeedsWorkspace extends SessionState {
  const SessionNeedsWorkspace({
    required this.user,
    this.busy = false,
    this.error,
    this.suggestedName = '',
  });
  final AuthUser user;
  final bool busy;
  final String? error;
  final String suggestedName;

  @override
  List<Object?> get props => [user, busy, error, suggestedName];
}

class SessionFailure extends SessionState {
  const SessionFailure({required this.user, required this.message});
  final AuthUser user;
  final String message;

  @override
  List<Object?> get props => [user, message];
}

class SessionReady extends SessionState {
  const SessionReady({required this.user, required this.workspace});
  final AuthUser user;
  final WorkspaceInfo workspace;

  @override
  List<Object?> get props => [user, workspace];
}
