import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../../core/dataconnect/role_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/id.dart';
import '../../domain/entities/session_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  AuthUser _map(User u) => AuthUser(
        uid: u.uid,
        email: u.email ?? '',
        displayName: u.displayName ?? '',
        emailVerified: u.emailVerified,
      );

  @override
  Stream<AuthUser?> watchUser() => _auth.userChanges().map((u) => u == null ? null : _map(u));

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw ValidationFailure(e.code == 'too-many-requests'
          ? 'Ya te enviamos un correo hace poco. Espera un momento.'
          : _message(e));
    }
  }

  @override
  Future<AuthUser?> reload() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    await u.reload();
    final fresh = _auth.currentUser!;
    // Token nuevo: SQL Connect lee email_verified del token.
    await fresh.getIdToken(true);
    return _map(fresh);
  }

  @override
  Future<AuthUser> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return _map(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw ValidationFailure(_message(e));
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user!.updateDisplayName(name);
      await cred.user!.sendEmailVerification();
      return AuthUser(uid: cred.user!.uid, email: email, displayName: name);
    } on FirebaseAuthException catch (e) {
      throw ValidationFailure(_message(e));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  String _message(FirebaseAuthException e) => switch (e.code) {
        'invalid-email' => 'El correo no es válido.',
        'user-disabled' => 'Esta cuenta está deshabilitada.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Correo o contraseña incorrectos.',
        'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
        'weak-password' => 'La contraseña es muy débil.',
        'operation-not-allowed' || 'configuration-not-found' =>
          'Activa Correo/Contraseña en Firebase Console → Authentication.',
        'network-request-failed' => 'Sin conexión. Intenta de nuevo.',
        _ => e.message ?? 'No se pudo iniciar sesión (${e.code}).',
      };
}

class WorkspaceRemoteRepository implements WorkspaceRepository {
  WorkspaceRemoteRepository(this._crm);
  final dc.CrmConnector _crm;

  @override
  Future<List<WorkspaceInfo>> mine() async {
    final res = await _crm.myWorkspaces().ref().execute(fetchPolicy: QueryFetchPolicy.serverOnly);
    return [
      for (final m in res.data.workspaceMembers)
        WorkspaceInfo(id: m.workspace.id, name: m.workspace.name, role: roleFromDc(m.role)),
    ];
  }

  @override
  Future<List<PendingInvitation>> myInvitations() async {
    final res = await _crm.myInvitations().ref().execute(fetchPolicy: QueryFetchPolicy.serverOnly);
    return [
      for (final i in res.data.invitations)
        PendingInvitation(
          workspaceId: i.workspace.id,
          workspaceName: i.workspace.name,
          role: roleFromDc(i.role),
          invitedBy: i.invitedBy?.displayName ?? '',
        ),
    ];
  }

  @override
  Future<WorkspaceInfo> accept(PendingInvitation invitation, AuthUser user) async {
    await _crm
        .acceptInvitation(
          workspaceId: invitation.workspaceId,
          role: roleToDc(invitation.role),
          displayName: user.label,
        )
        .execute();
    return WorkspaceInfo(id: invitation.workspaceId, name: invitation.workspaceName, role: invitation.role);
  }

  @override
  Future<WorkspaceInfo> create({required String name, required AuthUser owner}) async {
    final id = newId();
    await _crm
        .bootstrapWorkspace(
          workspaceId: id,
          workspaceName: name,
          displayName: owner.label,
          email: owner.email,
        )
        .execute();
    return WorkspaceInfo(id: id, name: name);  // role: owner
  }
}
