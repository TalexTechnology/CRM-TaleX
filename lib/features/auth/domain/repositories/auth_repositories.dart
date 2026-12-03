import '../entities/session_entities.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> watchUser();
  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> register({required String name, required String email, required String password});
  Future<void> signOut();
}

abstract interface class WorkspaceRepository {
  /// Workspaces donde el usuario es miembro.
  Future<List<WorkspaceInfo>> mine();
  Future<WorkspaceInfo> create({required String name, required AuthUser owner});
}

/// Abre/cierra todo lo que depende del workspace (repositorios, motor de reglas).
abstract interface class WorkspaceScope {
  Future<void> enter(WorkspaceInfo workspace);
  Future<void> leave();
}
