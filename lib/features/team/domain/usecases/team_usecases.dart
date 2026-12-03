import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/session/member_role.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

class WatchMembers implements StreamUseCase<List<Member>, NoParams> {
  const WatchMembers(this._repo);
  final TeamRepository _repo;

  @override
  Stream<List<Member>> call(NoParams _) => _repo.watchMembers();
}

class WatchInvitations implements StreamUseCase<List<Invitation>, NoParams> {
  const WatchInvitations(this._repo);
  final TeamRepository _repo;

  @override
  Stream<List<Invitation>> call(NoParams _) => _repo.watchInvitations();
}

typedef InviteParams = ({String email, MemberRole role});

class InviteMember implements UseCase<void, InviteParams> {
  const InviteMember(this._repo);
  final TeamRepository _repo;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Future<Result<void>> call(InviteParams p) => guard(() {
        final email = p.email.trim().toLowerCase();
        if (!_email.hasMatch(email)) throw const ValidationFailure('Escribe un correo válido.');
        if (p.role == MemberRole.owner) {
          throw const ValidationFailure('Solo puede haber un propietario.');
        }
        return _repo.invite(email, p.role);
      });
}

class RevokeInvitation implements UseCase<void, String> {
  const RevokeInvitation(this._repo);
  final TeamRepository _repo;

  @override
  Future<Result<void>> call(String email) => guard(() => _repo.revoke(email));
}

typedef SetRoleParams = ({Member member, MemberRole role});

class ChangeMemberRole implements UseCase<void, SetRoleParams> {
  const ChangeMemberRole(this._repo);
  final TeamRepository _repo;

  @override
  Future<Result<void>> call(SetRoleParams p) => guard(() {
        if (p.member.role == MemberRole.owner || p.role == MemberRole.owner) {
          throw const ValidationFailure('El propietario no cambia de rol.');
        }
        return _repo.setRole(p.member.userId, p.role);
      });
}

class RemoveMember implements UseCase<void, Member> {
  const RemoveMember(this._repo);
  final TeamRepository _repo;

  @override
  Future<Result<void>> call(Member m) => guard(() {
        if (m.role == MemberRole.owner) throw const ValidationFailure('No se puede sacar al propietario.');
        return _repo.remove(m.userId);
      });
}
