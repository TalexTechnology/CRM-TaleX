/// Workspace activo de la sesión. Los repositorios remotos lo leen en cada
/// llamada; lo fija el [SessionBloc] al entrar y lo limpia al salir.
class WorkspaceContext {
  String? _id;
  String? _name;

  bool get isSet => _id != null;
  String get name => _name ?? '';

  String get id {
    final id = _id;
    if (id == null) throw StateError('No hay workspace activo.');
    return id;
  }

  void set({required String id, required String name}) {
    _id = id;
    _name = name;
  }

  void clear() {
    _id = null;
    _name = null;
  }
}
