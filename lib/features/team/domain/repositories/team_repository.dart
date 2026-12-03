import '../../../../core/session/member_role.dart';
import '../entities/team.dart';

abstract interface class TeamRepository {
  Stream<List<Member>> watchMembers();

  /// Vacío para quien no es administrador.
  Stream<List<Invitation>> watchInvitations();
  Future<void> refresh();
  Future<void> invite(String email, MemberRole role);
  Future<void> revoke(String email);
  Future<void> setRole(String userId, MemberRole role);
  Future<void> remove(String userId);
}
