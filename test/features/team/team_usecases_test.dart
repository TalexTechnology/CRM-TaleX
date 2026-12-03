import 'package:crm_talex/core/error/failure.dart';
import 'package:crm_talex/core/error/result.dart';
import 'package:crm_talex/core/session/member_role.dart';
import 'package:crm_talex/features/team/domain/entities/team.dart';
import 'package:crm_talex/features/team/domain/repositories/team_repository.dart';
import 'package:crm_talex/features/team/domain/usecases/team_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTeam implements TeamRepository {
  final invited = <String, MemberRole>{};
  final roles = <String, MemberRole>{};

  @override
  Future<void> invite(String email, MemberRole role) async => invited[email] = role;
  @override
  Future<void> setRole(String userId, MemberRole role) async => roles[userId] = role;
  @override
  Future<void> remove(String userId) async {}
  @override
  Future<void> revoke(String email) async {}
  @override
  Future<void> refresh() async {}
  @override
  Stream<List<Member>> watchMembers() => const Stream.empty();
  @override
  Stream<List<Invitation>> watchInvitations() => const Stream.empty();
}

void main() {
  const owner = Member(userId: 'o', name: 'Dueño', email: 'o@x.co', role: MemberRole.owner);
  const ana = Member(userId: 'a', name: 'Ana', email: 'a@x.co', role: MemberRole.sales);

  test('invitar normaliza el correo y rechaza inválidos u OWNER', () async {
    final repo = _FakeTeam();
    final invite = InviteMember(repo);

    expect(await invite((email: '  Ana@Empresa.CO ', role: MemberRole.sales)), isA<Ok<void>>());
    expect(repo.invited, {'ana@empresa.co': MemberRole.sales});

    final bad = await invite((email: 'no-es-correo', role: MemberRole.sales));
    expect((bad as Err).failure, isA<ValidationFailure>());

    final asOwner = await invite((email: 'b@x.co', role: MemberRole.owner));
    expect(asOwner, isA<Err<void>>());
  });

  test('el propietario no cambia de rol ni se saca', () async {
    final repo = _FakeTeam();
    expect(await ChangeMemberRole(repo)((member: owner, role: MemberRole.sales)), isA<Err<void>>());
    expect(await RemoveMember(repo)(owner), isA<Err<void>>());

    expect(await ChangeMemberRole(repo)((member: ana, role: MemberRole.admin)), isA<Ok<void>>());
    expect(repo.roles, {'a': MemberRole.admin});
  });

  test('solo owner y admin son administradores', () {
    expect(MemberRole.owner.isAdmin, isTrue);
    expect(MemberRole.admin.isAdmin, isTrue);
    expect(MemberRole.sales.isAdmin, isFalse);
  });
}
