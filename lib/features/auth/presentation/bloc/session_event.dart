part of 'session_bloc.dart';

sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

class SessionStarted extends SessionEvent {
  const SessionStarted();
}

class SessionUserChanged extends SessionEvent {
  const SessionUserChanged(this.user);
  final AuthUser? user;

  @override
  List<Object?> get props => [user];
}

class SessionSignInRequested extends SessionEvent {
  const SessionSignInRequested({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email];
}

class SessionRegisterRequested extends SessionEvent {
  const SessionRegisterRequested({required this.name, required this.email, required this.password});
  final String name;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, email];
}

class SessionWorkspaceCreateRequested extends SessionEvent {
  const SessionWorkspaceCreateRequested(this.name);
  final String name;

  @override
  List<Object?> get props => [name];
}

class SessionRetryRequested extends SessionEvent {
  const SessionRetryRequested();
}

class SessionSignOutRequested extends SessionEvent {
  const SessionSignOutRequested();
}

class SessionInvitationAccepted extends SessionEvent {
  const SessionInvitationAccepted(this.invitation);
  final PendingInvitation invitation;

  @override
  List<Object?> get props => [invitation];
}

class SessionVerificationResent extends SessionEvent {
  const SessionVerificationResent();
}

/// "Ya verifiqué": recarga el usuario y busca invitaciones.
class SessionVerificationChecked extends SessionEvent {
  const SessionVerificationChecked();
}
