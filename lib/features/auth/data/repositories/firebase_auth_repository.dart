import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../../core/error/failure.dart';
import '../../../../core/utils/id.dart';
import '../../domain/entities/session_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  AuthUser _map(User u) =>
      AuthUser(uid: u.uid, email: u.email ?? '', displayName: u.displayName ?? '');

  @override
  Stream<AuthUser?> watchUser() => _auth.authStateChanges().map((u) => u == null ? null : _map(u));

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
        WorkspaceInfo(id: m.workspace.id, name: m.workspace.name),
    ];
  }

  @override
  Future<WorkspaceInfo> create({required String name, required AuthUser owner}) async {
    final id = newId();
    await _crm
        .bootstrapWorkspace(
          workspaceId: id,
          workspaceName: name,
          displayName: owner.displayName.isEmpty ? owner.email : owner.displayName,
          email: owner.email,
        )
        .execute();
    return WorkspaceInfo(id: id, name: name);
  }
}
