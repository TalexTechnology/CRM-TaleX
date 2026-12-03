import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session_entities.dart';
import '../repositories/auth_repositories.dart';

class WatchAuthUser implements StreamUseCase<AuthUser?, NoParams> {
  const WatchAuthUser(this._auth);
  final AuthRepository _auth;

  @override
  Stream<AuthUser?> call(NoParams _) => _auth.watchUser();
}

typedef SignInParams = ({String email, String password});

class SignIn implements UseCase<AuthUser, SignInParams> {
  const SignIn(this._auth);
  final AuthRepository _auth;

  @override
  Future<Result<AuthUser>> call(SignInParams p) => guard(() {
        if (p.email.trim().isEmpty || p.password.isEmpty) {
          throw const ValidationFailure('Escribe correo y contraseña.');
        }
        return _auth.signIn(email: p.email.trim(), password: p.password);
      });
}

typedef RegisterParams = ({String name, String email, String password});

class Register implements UseCase<AuthUser, RegisterParams> {
  const Register(this._auth);
  final AuthRepository _auth;

  @override
  Future<Result<AuthUser>> call(RegisterParams p) => guard(() {
        if (p.name.trim().isEmpty) throw const ValidationFailure('Escribe tu nombre.');
        if (p.password.length < 6) {
          throw const ValidationFailure('La contraseña debe tener al menos 6 caracteres.');
        }
        return _auth.register(name: p.name.trim(), email: p.email.trim(), password: p.password);
      });
}

class SignOut implements UseCase<void, NoParams> {
  const SignOut(this._auth);
  final AuthRepository _auth;

  @override
  Future<Result<void>> call(NoParams _) => guard(_auth.signOut);
}

class GetMyWorkspaces implements UseCase<List<WorkspaceInfo>, NoParams> {
  const GetMyWorkspaces(this._repo);
  final WorkspaceRepository _repo;

  @override
  Future<Result<List<WorkspaceInfo>>> call(NoParams _) => guard(_repo.mine);
}

typedef CreateWorkspaceParams = ({String name, AuthUser owner});

class CreateWorkspace implements UseCase<WorkspaceInfo, CreateWorkspaceParams> {
  const CreateWorkspace(this._repo);
  final WorkspaceRepository _repo;

  @override
  Future<Result<WorkspaceInfo>> call(CreateWorkspaceParams p) => guard(() {
        if (p.name.trim().isEmpty) throw const ValidationFailure('Ponle nombre al workspace.');
        return _repo.create(name: p.name.trim(), owner: p.owner);
      });
}

class SendEmailVerification implements UseCase<void, NoParams> {
  const SendEmailVerification(this._auth);
  final AuthRepository _auth;

  @override
  Future<Result<void>> call(NoParams _) => guard(_auth.sendEmailVerification);
}

class ReloadUser implements UseCase<AuthUser?, NoParams> {
  const ReloadUser(this._auth);
  final AuthRepository _auth;

  @override
  Future<Result<AuthUser?>> call(NoParams _) => guard(_auth.reload);
}

class GetMyInvitations implements UseCase<List<PendingInvitation>, NoParams> {
  const GetMyInvitations(this._repo);
  final WorkspaceRepository _repo;

  @override
  Future<Result<List<PendingInvitation>>> call(NoParams _) => guard(_repo.myInvitations);
}

typedef AcceptInvitationParams = ({PendingInvitation invitation, AuthUser user});

class AcceptInvitation implements UseCase<WorkspaceInfo, AcceptInvitationParams> {
  const AcceptInvitation(this._repo);
  final WorkspaceRepository _repo;

  @override
  Future<Result<WorkspaceInfo>> call(AcceptInvitationParams p) =>
      guard(() => _repo.accept(p.invitation, p.user));
}
