import 'member_role.dart';

/// Workspace activo de la sesión. Los repositorios remotos lo leen en cada
/// llamada; lo fija el [SessionBloc] al entrar y lo limpia al salir.
class WorkspaceContext {
  String? _id;
  String _name = '';
  String _userId = '';
  MemberRole _role = MemberRole.sales;

  bool get isSet => _id != null;
  String get name => _name;
  String get userId => _userId;
  MemberRole get role => _role;

  String get id {
    final id = _id;
    if (id == null) throw StateError('No hay workspace activo.');
    return id;
  }

  void set({required String id, required String name, required String userId, required MemberRole role}) {
    _id = id;
    _name = name;
    _userId = userId;
    _role = role;
  }

  void clear() {
    _id = null;
    _name = '';
    _userId = '';
    _role = MemberRole.sales;
  }
}
