import 'package:equatable/equatable.dart';

import '../../../../core/session/member_role.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.emailVerified = false,
  });
  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;

  String get label => displayName.isEmpty ? email : displayName;

  @override
  List<Object?> get props => [uid, email, displayName, emailVerified];
}

class WorkspaceInfo extends Equatable {
  const WorkspaceInfo({required this.id, required this.name, this.role = MemberRole.owner});
  final String id;
  final String name;
  final MemberRole role;

  @override
  List<Object?> get props => [id, name, role];
}

/// Invitación que alguien le hizo al usuario con sesión.
class PendingInvitation extends Equatable {
  const PendingInvitation({
    required this.workspaceId,
    required this.workspaceName,
    required this.role,
    this.invitedBy = '',
  });
  final String workspaceId;
  final String workspaceName;
  final MemberRole role;
  final String invitedBy;

  @override
  List<Object?> get props => [workspaceId, workspaceName, role, invitedBy];
}
