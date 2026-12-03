import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/session_entities.dart';
import '../../../../core/session/member_role.dart';
import '../../domain/repositories/auth_repositories.dart';
import '../../domain/usecases/session_usecases.dart';

part 'session_event.dart';
part 'session_state.dart';
part 'session_bloc.g.dart';

/// Sesión: usuario de Firebase Auth + workspace activo.
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required WatchAuthUser watchUser,
    required SignIn signIn,
    required Register register,
    required SignOut signOut,
    required GetMyWorkspaces myWorkspaces,
    required CreateWorkspace createWorkspace,
    required GetMyInvitations myInvitations,
    required AcceptInvitation acceptInvitation,
    required SendEmailVerification sendVerification,
    required ReloadUser reloadUser,
    required WorkspaceScope scope,
  })  : _myInvitations = myInvitations,
        _accept = acceptInvitation,
        _sendVerification = sendVerification,
        _reload = reloadUser,
        _watchUser = watchUser,
        _signIn = signIn,
        _register = register,
        _signOut = signOut,
        _myWorkspaces = myWorkspaces,
        _createWorkspace = createWorkspace,
        _scope = scope,
        super(const SessionLoading()) {
    on<SessionStarted>(_onStarted);
    on<SessionUserChanged>(_onUserChanged);
    on<SessionSignInRequested>(_onSignIn);
    on<SessionRegisterRequested>(_onRegister);
    on<SessionWorkspaceCreateRequested>(_onCreateWorkspace);
    on<SessionRetryRequested>(_onRetry);
    on<SessionInvitationAccepted>(_onAccept);
    on<SessionVerificationResent>(_onResend);
    on<SessionVerificationChecked>(_onCheckVerification);
    on<SessionSignOutRequested>(_onSignOut);
  }

  final WatchAuthUser _watchUser;
  final SignIn _signIn;
  final Register _register;
  final SignOut _signOut;
  final GetMyWorkspaces _myWorkspaces;
  final CreateWorkspace _createWorkspace;
  final WorkspaceScope _scope;
  final GetMyInvitations _myInvitations;
  final AcceptInvitation _accept;
  final SendEmailVerification _sendVerification;
  final ReloadUser _reload;
  StreamSubscription<AuthUser?>? _sub;
  AuthUser? _user;

  void _onStarted(SessionStarted e, Emitter<SessionState> emit) {
    _sub ??= _watchUser(const NoParams()).listen((u) => add(SessionUserChanged(u)));
  }

  Future<void> _onUserChanged(SessionUserChanged e, Emitter<SessionState> emit) async {
    final user = e.user;
    // Mismo usuario (cambió nombre o verificación): se actualiza sin recargar.
    if (user != null && user.uid == _user?.uid && state is! SessionLoading) {
      _user = user;
      return;
    }
    _user = user;
    if (user == null) {
      await _scope.leave();
      emit(const SessionSignedOut());
      return;
    }
    await _loadWorkspace(user, emit);
  }

  Future<void> _loadWorkspace(AuthUser user, Emitter<SessionState> emit) async {
    emit(const SessionLoading());
    final result = await _myWorkspaces(const NoParams());
    switch (result) {
      case Ok(:final value) when value.isNotEmpty:
        await _enter(user, value.first, emit);
      case Ok():
        emit(await _needsWorkspace(user));
      case Err(:final failure):
        emit(SessionFailure(user: user, message: failure.message));
    }
  }

  /// Sin workspace: muestra invitaciones (si el correo está verificado).
  Future<SessionNeedsWorkspace> _needsWorkspace(
    AuthUser user, {
    String? error,
    String? info,
    String suggestedName = '',
  }) async {
    var invitations = const <PendingInvitation>[];
    if (user.emailVerified) {
      final r = await _myInvitations(const NoParams());
      if (r case Ok(:final value)) invitations = value;
    }
    return SessionNeedsWorkspace(
      user: user,
      invitations: invitations,
      error: error,
      info: info,
      suggestedName: suggestedName,
    );
  }

  Future<void> _enter(AuthUser user, WorkspaceInfo ws, Emitter<SessionState> emit) async {
    await _scope.enter(ws, user);
    emit(SessionReady(user: user, workspace: ws));
  }

  Future<void> _onSignIn(SessionSignInRequested e, Emitter<SessionState> emit) async {
    emit(const SessionSignedOut(busy: true));
    final r = await _signIn((email: e.email, password: e.password));
    // Si sale bien, authStateChanges trae al usuario.
    if (r case Err(:final failure)) emit(SessionSignedOut(error: failure.message));
  }

  Future<void> _onRegister(SessionRegisterRequested e, Emitter<SessionState> emit) async {
    emit(const SessionSignedOut(busy: true));
    final r = await _register((name: e.name, email: e.email, password: e.password));
    switch (r) {
      case Ok(:final value):
        // authStateChanges llega antes que el nombre: se usa el del registro.
        _user = value;
        emit(SessionNeedsWorkspace(
          user: value,
          suggestedName: '${value.displayName} · TaleX',
          info: 'Te enviamos un correo para verificar tu cuenta.',
        ));
      case Err(:final failure):
        emit(SessionSignedOut(error: failure.message));
    }
  }

  Future<void> _onCreateWorkspace(
    SessionWorkspaceCreateRequested e,
    Emitter<SessionState> emit,
  ) async {
    final user = _user;
    if (user == null) return;
    final current = state;
    if (current is SessionNeedsWorkspace) emit(current.copyWith(busy: true));
    final r = await _createWorkspace((name: e.name, owner: user));
    switch (r) {
      case Ok(:final value):
        await _enter(user, value, emit);
      case Err(:final failure):
        emit(await _needsWorkspace(user, error: failure.message));
    }
  }

  Future<void> _onAccept(SessionInvitationAccepted e, Emitter<SessionState> emit) async {
    final user = _user;
    if (user == null) return;
    final current = state;
    if (current is SessionNeedsWorkspace) emit(current.copyWith(busy: true));
    final r = await _accept((invitation: e.invitation, user: user));
    switch (r) {
      case Ok(:final value):
        await _enter(user, value, emit);
      case Err(:final failure):
        emit(await _needsWorkspace(user, error: failure.message));
    }
  }

  Future<void> _onResend(SessionVerificationResent e, Emitter<SessionState> emit) async {
    final user = _user;
    if (user == null) return;
    final r = await _sendVerification(const NoParams());
    final current = state;
    if (current is! SessionNeedsWorkspace) return;
    emit(r.fold(
      (f) => current.copyWith(error: () => f.message, info: () => null),
      (_) => current.copyWith(error: () => null, info: () => 'Listo: revisa tu correo (también spam).'),
    ));
  }

  Future<void> _onCheckVerification(SessionVerificationChecked e, Emitter<SessionState> emit) async {
    final current = state;
    if (current is SessionNeedsWorkspace) emit(current.copyWith(busy: true));
    final r = await _reload(const NoParams());
    final user = switch (r) {
      Ok(:final value) => value,
      Err() => null,
    } ?? _user;
    if (user == null) return;
    _user = user;
    emit(await _needsWorkspace(
      user,
      error: user.emailVerified ? null : 'Aún no aparece verificado. Abre el enlace del correo.',
    ));
  }

  Future<void> _onRetry(SessionRetryRequested e, Emitter<SessionState> emit) async {
    final user = _user;
    if (user != null) await _loadWorkspace(user, emit);
  }

  Future<void> _onSignOut(SessionSignOutRequested e, Emitter<SessionState> emit) async {
    await _scope.leave();
    await _signOut(const NoParams());
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
