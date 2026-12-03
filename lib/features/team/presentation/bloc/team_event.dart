part of 'team_bloc.dart';

sealed class TeamEvent extends Equatable {
  const TeamEvent();

  @override
  List<Object?> get props => [];
}

class TeamStarted extends TeamEvent {
  const TeamStarted();
}

class TeamMembersArrived extends TeamEvent {
  const TeamMembersArrived(this.members, {this.error});
  final List<Member> members;
  final String? error;

  @override
  List<Object?> get props => [members, error];
}

class TeamInvitationsArrived extends TeamEvent {
  const TeamInvitationsArrived(this.invitations);
  final List<Invitation> invitations;

  @override
  List<Object?> get props => [invitations];
}

class TeamInviteRequested extends TeamEvent {
  const TeamInviteRequested({required this.email, required this.role});
  final String email;
  final MemberRole role;

  @override
  List<Object?> get props => [email, role];
}

class TeamInvitationRevoked extends TeamEvent {
  const TeamInvitationRevoked(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

class TeamRoleChanged extends TeamEvent {
  const TeamRoleChanged(this.member, this.role);
  final Member member;
  final MemberRole role;

  @override
  List<Object?> get props => [member, role];
}

class TeamMemberRemoved extends TeamEvent {
  const TeamMemberRemoved(this.member);
  final Member member;

  @override
  List<Object?> get props => [member];
}
