import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.email, this.displayName = ''});
  final String uid;
  final String email;
  final String displayName;

  @override
  List<Object?> get props => [uid, email, displayName];
}

class WorkspaceInfo extends Equatable {
  const WorkspaceInfo({required this.id, required this.name});
  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
