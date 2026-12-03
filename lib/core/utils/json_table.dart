import 'dart:async';

/// Tabla JSON en memoria con notificación de cambios.
/// Sustituible por Supabase / REST sin tocar dominio ni presentación.
class JsonTable {
  JsonTable([Iterable<Map<String, dynamic>> seed = const []]) {
    for (final row in seed) {
      _rows[row['id'] as String] = row;
    }
  }

  final _rows = <String, Map<String, dynamic>>{};
  final _changes = StreamController<void>.broadcast();

  List<Map<String, dynamic>> all() => _rows.values.map(Map.of).toList();

  Map<String, dynamic>? find(String id) {
    final row = _rows[id];
    return row == null ? null : Map.of(row);
  }

  void upsert(Map<String, dynamic> row) {
    _rows[row['id'] as String] = row;
    _changes.add(null);
  }

  void remove(String id) {
    if (_rows.remove(id) != null) _changes.add(null);
  }

  /// Emite la consulta ahora y después de cada cambio.
  Stream<List<Map<String, dynamic>>> watch(
    bool Function(Map<String, dynamic> row) where,
  ) {
    List<Map<String, dynamic>> query() => all().where(where).toList();
    StreamSubscription<void>? changes;
    late final StreamController<List<Map<String, dynamic>>> out;
    out = StreamController(
      onListen: () {
        out.add(query());
        changes = _changes.stream.listen((_) => out.add(query()));
      },
      onCancel: () => changes?.cancel(),
    );
    return out.stream;
  }
}
