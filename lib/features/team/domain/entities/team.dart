import 'package:equatable/equatable.dart';

import '../../../../core/session/member_role.dart';

class Member extends Equatable {
  const Member({required this.userId, required this.name, required this.email, required this.role});
  final String userId;
  final String name;
  final String email;
  final MemberRole role;

  String get label => name.isEmpty ? email : name;

  @override
  List<Object?> get props => [userId, name, email, role];
}

class Invitation extends Equatable {
  const Invitation({required this.email, required this.role, required this.createdAt});
  final String email;
  final MemberRole role;
  final DateTime createdAt;

  @override
  List<Object?> get props => [email, role, createdAt];
}
