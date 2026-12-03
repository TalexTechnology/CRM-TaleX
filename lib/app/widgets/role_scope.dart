import 'package:material_ui/material_ui.dart';

import '../../core/session/member_role.dart';

/// Rol y usuario de la sesión para la UI. Solo decide qué se muestra:
/// los permisos reales los valida el servidor (SQL Connect).
class RoleScope extends InheritedWidget {
  const RoleScope({super.key, required this.role, required this.userId, required super.child});

  final MemberRole role;
  final String userId;

  /// Sin scope (p. ej. en tests) se asume vendedor: la vista más limitada.
  static MemberRole roleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleScope>()?.role ?? MemberRole.sales;

  static bool isAdmin(BuildContext context) => roleOf(context).isAdmin;

  static String userIdOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleScope>()?.userId ?? '';

  @override
  bool updateShouldNotify(RoleScope old) => role != old.role || userId != old.userId;
}
