import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../core/dataconnect/live_cache.dart';
import '../../../core/dataconnect/role_mapper.dart';
import '../../../core/session/member_role.dart';
import '../../../core/session/workspace_context.dart';
import '../domain/entities/team.dart';
import '../domain/repositories/team_repository.dart';

const _server = QueryFetchPolicy.serverOnly;

class TeamRemoteRepository implements TeamRepository {
  TeamRemoteRepository(this._crm, this._ws) {
    _members = LiveCache(_fetchMembers, pollEvery: const Duration(seconds: 30));
    _invitations = LiveCache(_fetchInvitations, pollEvery: const Duration(seconds: 30));
  }

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  late final LiveCache<List<Member>> _members;
  late final LiveCache<List<Invitation>> _invitations;

  Future<List<Member>> _fetchMembers() async {
    final res = await _crm.listMembers(workspaceId: _ws.id).ref().execute(fetchPolicy: _server);
    return [
      for (final m in res.data.workspaceMembers)
        Member(userId: m.user.id, name: m.user.displayName, email: m.user.email, role: roleFromDc(m.role)),
    ];
  }

  Future<List<Invitation>> _fetchInvitations() async {
    if (!_ws.role.isAdmin) return const [];
    final res = await _crm.listInvitations(workspaceId: _ws.id).ref().execute(fetchPolicy: _server);
    return [
      for (final i in res.data.invitations)
        Invitation(email: i.email, role: roleFromDc(i.role), createdAt: i.createdAt.toDateTime()),
    ];
  }

  @override
  Stream<List<Member>> watchMembers() => _members.watch();

  @override
  Stream<List<Invitation>> watchInvitations() => _invitations.watch();

  @override
  Future<void> refresh() async {
    await Future.wait([_members.refresh(), _invitations.refresh()]);
  }

  @override
  Future<void> invite(String email, MemberRole role) async {
    final ws = _ws.id;
    await (role == MemberRole.admin
        ? _crm.inviteAdmin(workspaceId: ws, email: email).execute()
        : _crm.inviteSales(workspaceId: ws, email: email).execute());
    await _invitations.refresh();
  }

  @override
  Future<void> revoke(String email) async {
    await _crm.revokeInvitation(workspaceId: _ws.id, email: email).execute();
    await _invitations.refresh();
  }

  @override
  Future<void> setRole(String userId, MemberRole role) async {
    final ws = _ws.id;
    await (role == MemberRole.admin
        ? _crm.setMemberAdmin(workspaceId: ws, userId: userId).execute()
        : _crm.setMemberSales(workspaceId: ws, userId: userId).execute());
    await _members.refresh();
  }

  @override
  Future<void> remove(String userId) async {
    await _crm.removeMember(workspaceId: _ws.id, userId: userId).execute();
    await _members.refresh();
  }

  void dispose() {
    _members.dispose();
    _invitations.dispose();
  }
}
