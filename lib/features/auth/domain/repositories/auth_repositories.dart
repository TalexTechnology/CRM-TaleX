import '../entities/session_entities.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> watchUser();
  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> register({required String name, required String email, required String password});
  Future<void> sendEmailVerification();

  /// Vuelve a leer el usuario (y renueva el token) para saber si ya verificó.
  Future<AuthUser?> reload();
  Future<void> signOut();
}

abstract interface class WorkspaceRepository {
  /// Workspaces donde el usuario es miembro, con su rol.
  Future<List<WorkspaceInfo>> mine();
  Future<WorkspaceInfo> create({required String name, required AuthUser owner});

  /// Invitaciones para el correo verificado del usuario.
  Future<List<PendingInvitation>> myInvitations();
  Future<WorkspaceInfo> accept(PendingInvitation invitation, AuthUser user);
}

/// Abre/cierra todo lo que depende del workspace (repositorios, motor de reglas).
abstract interface class WorkspaceScope {
  Future<void> enter(WorkspaceInfo workspace, AuthUser user);
  Future<void> leave();
}
