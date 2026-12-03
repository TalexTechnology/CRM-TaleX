import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/session_entities.dart';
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
    required WorkspaceScope scope,
  })  : _watchUser = watchUser,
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
    on<SessionSignOutRequested>(_onSignOut);
  }

  final WatchAuthUser _watchUser;
  final SignIn _signIn;
  final Register _register;
  final SignOut _signOut;
  final GetMyWorkspaces _myWorkspaces;
  final CreateWorkspace _createWorkspace;
  final WorkspaceScope _scope;
  StreamSubscription<AuthUser?>? _sub;
  AuthUser? _user;

  void _onStarted(SessionStarted e, Emitter<SessionState> emit) {
    _sub ??= _watchUser(const NoParams()).listen((u) => add(SessionUserChanged(u)));
  }

  Future<void> _onUserChanged(SessionUserChanged e, Emitter<SessionState> emit) async {
    final user = e.user;
    if (user?.uid == _user?.uid && state is! SessionLoading) return;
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
        emit(SessionNeedsWorkspace(user: user));
      case Err(:final failure):
        emit(SessionFailure(user: user, message: failure.message));
    }
  }

  Future<void> _enter(AuthUser user, WorkspaceInfo ws, Emitter<SessionState> emit) async {
    await _scope.enter(ws);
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
        emit(SessionNeedsWorkspace(user: value, suggestedName: '${value.displayName} · TaleX'));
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
    emit(SessionNeedsWorkspace(user: user, busy: true));
    final r = await _createWorkspace((name: e.name, owner: user));
    switch (r) {
      case Ok(:final value):
        await _enter(user, value, emit);
      case Err(:final failure):
        emit(SessionNeedsWorkspace(user: user, error: failure.message));
    }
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
