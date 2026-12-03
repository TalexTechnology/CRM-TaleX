import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../core/error/result.dart';
import '../../../../core/session/member_role.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/team.dart';
import '../../domain/usecases/team_usecases.dart';

part 'team_event.dart';
part 'team_state.dart';
part 'team_bloc.g.dart';

/// Miembros e invitaciones del workspace. Todos lo usan para ver nombres
/// de responsables; solo administradores invitan y cambian roles.
class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({
    required WatchMembers watchMembers,
    required WatchInvitations watchInvitations,
    required InviteMember invite,
    required RevokeInvitation revoke,
    required ChangeMemberRole changeRole,
    required RemoveMember remove,
  })  : _watchMembers = watchMembers,
        _watchInvitations = watchInvitations,
        _invite = invite,
        _revoke = revoke,
        _changeRole = changeRole,
        _remove = remove,
        super(const TeamLoading()) {
    on<TeamStarted>(_onStarted);
    on<TeamMembersArrived>(_onMembers);
    on<TeamInvitationsArrived>(_onInvitations);
    on<TeamInviteRequested>(_onInvite);
    on<TeamInvitationRevoked>(_onRevoke);
    on<TeamRoleChanged>(_onRole);
    on<TeamMemberRemoved>(_onRemove);
  }

  final WatchMembers _watchMembers;
  final WatchInvitations _watchInvitations;
  final InviteMember _invite;
  final RevokeInvitation _revoke;
  final ChangeMemberRole _changeRole;
  final RemoveMember _remove;
  StreamSubscription<List<Member>>? _membersSub;
  StreamSubscription<List<Invitation>>? _invitationsSub;
  List<Invitation> _pendingInvites = const [];
  int _seq = 0;

  void _onStarted(TeamStarted e, Emitter<TeamState> emit) {
    _membersSub ??= _watchMembers(const NoParams()).listen(
      (m) => add(TeamMembersArrived(m)),
      onError: (Object err) => add(TeamMembersArrived(const [], error: '$err')),
    );
    _invitationsSub ??= _watchInvitations(const NoParams()).listen(
      (i) => add(TeamInvitationsArrived(i)),
      onError: (_) {},
    );
  }

  void _onMembers(TeamMembersArrived e, Emitter<TeamState> emit) {
    if (e.error != null && state is! TeamLoaded) return emit(TeamFailure(e.error!));
    final s = state;
    emit(s is TeamLoaded
        ? s.copyWith(members: e.members)
        : TeamLoaded(members: e.members, invitations: _pendingInvites));
  }

  void _onInvitations(TeamInvitationsArrived e, Emitter<TeamState> emit) {
    _pendingInvites = e.invitations;
    final s = state;
    if (s is TeamLoaded) emit(s.copyWith(invitations: e.invitations));
  }

  Future<void> _run(Emitter<TeamState> emit, Future<Result<void>> Function() action, String ok) async {
    final s = state;
    if (s is! TeamLoaded) return;
    emit(s.copyWith(busy: true));
    final r = await action();
    final now = state;
    if (now is! TeamLoaded) return;
    emit(now.copyWith(
      busy: false,
      notice: TeamNotice(
        id: ++_seq,
        text: r.fold((f) => f.message, (_) => ok),
        isError: r is Err,
      ),
    ));
  }

  Future<void> _onInvite(TeamInviteRequested e, Emitter<TeamState> emit) => _run(
        emit,
        () => _invite((email: e.email, role: e.role)),
        'Invitación lista. Dile a ${e.email.trim()} que entre con ese correo.',
      );

  Future<void> _onRevoke(TeamInvitationRevoked e, Emitter<TeamState> emit) =>
      _run(emit, () => _revoke(e.email), 'Invitación cancelada.');

  Future<void> _onRole(TeamRoleChanged e, Emitter<TeamState> emit) => _run(
        emit,
        () => _changeRole((member: e.member, role: e.role)),
        '${e.member.label} ahora es ${e.role.label.toLowerCase()}.',
      );

  Future<void> _onRemove(TeamMemberRemoved e, Emitter<TeamState> emit) => _run(
        emit,
        () => _remove(e.member),
        '${e.member.label} salió del equipo. Reasigna sus leads.',
      );

  @override
  Future<void> close() async {
    await _membersSub?.cancel();
    await _invitationsSub?.cancel();
    return super.close();
  }
}
