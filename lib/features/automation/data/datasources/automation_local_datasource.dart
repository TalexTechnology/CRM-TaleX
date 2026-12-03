import '../../../../core/error/failure.dart';
import '../../../../core/utils/json_table.dart';

abstract interface class AutomationDataSource {
  JsonTable get automations;
  JsonTable get runs;
}

class AutomationLocalDataSource implements AutomationDataSource {
  /// Arranca vacía. Los tests pasan reglas de ejemplo.
  AutomationLocalDataSource({Iterable<Map<String, dynamic>> automations = const []})
      : automations = JsonTable(automations);

  @override
  final JsonTable automations;

  @override
  final JsonTable runs = JsonTable();
}

Never _missing(String what) => throw NotFoundFailure('$what no encontrada.');

extension JsonTableFind on JsonTable {
  Map<String, dynamic> require(String id, String what) => find(id) ?? _missing(what);
}
