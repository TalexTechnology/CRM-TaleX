/// Rol dentro del workspace.
enum MemberRole {
  owner('Propietario', 'Todo, incluido el equipo. No se puede quitar.'),
  admin('Administrador', 'Ve todos los leads, asigna, configura pipelines y reglas.'),
  sales('Vendedor', 'Ve y trabaja solo los leads que tiene asignados.');

  const MemberRole(this.label, this.description);
  final String label;
  final String description;

  /// Ve todo el tablero y configura el workspace.
  bool get isAdmin => this == owner || this == admin;
}
