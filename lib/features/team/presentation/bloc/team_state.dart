part of 'team_bloc.dart';

@blocUnion
sealed class TeamState extends Equatable {
  const TeamState();

  @override
  List<Object?> get props => [];
}

class TeamLoading extends TeamState {
  const TeamLoading();
}

class TeamFailure extends TeamState {
  const TeamFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class TeamNotice extends Equatable {
  const TeamNotice({required this.id, required this.text, this.isError = false});
  final int id;
  final String text;
  final bool isError;

  @override
  List<Object?> get props => [id, text, isError];
}

class TeamLoaded extends TeamState {
  const TeamLoaded({
    required this.members,
    required this.invitations,
    this.busy = false,
    this.notice,
  });

  final List<Member> members;
  final List<Invitation> invitations;
  final bool busy;
  final TeamNotice? notice;

  Member? byId(String? userId) => members.where((m) => m.userId == userId).firstOrNull;

  TeamLoaded copyWith({
    List<Member>? members,
    List<Invitation>? invitations,
    bool? busy,
    TeamNotice? notice,
  }) =>
      TeamLoaded(
        members: members ?? this.members,
        invitations: invitations ?? this.invitations,
        busy: busy ?? this.busy,
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props => [members, invitations, busy, notice];
}
