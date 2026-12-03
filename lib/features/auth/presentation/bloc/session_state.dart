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
    this.invitations = const [],
    this.busy = false,
    this.error,
    this.info,
    this.suggestedName = '',
  });
  final AuthUser user;

  /// Invitaciones a workspaces de otros (solo con correo verificado).
  final List<PendingInvitation> invitations;
  final bool busy;
  final String? error;
  final String? info;
  final String suggestedName;

  SessionNeedsWorkspace copyWith({
    bool? busy,
    String? Function()? error,
    String? Function()? info,
  }) =>
      SessionNeedsWorkspace(
        user: user,
        invitations: invitations,
        busy: busy ?? false,
        error: error != null ? error() : this.error,
        info: info != null ? info() : this.info,
        suggestedName: suggestedName,
      );

  @override
  List<Object?> get props => [user, invitations, busy, error, info, suggestedName];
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

  MemberRole get role => workspace.role;

  @override
  List<Object?> get props => [user, workspace];
}
