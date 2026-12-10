import '../entities/automation.dart';
import '../entities/automation_run.dart';

abstract interface class AutomationRepository {
  Stream<List<Automation>> watchAll();
  Future<List<Automation>> getAll();
  Future<Automation> getById(String id);
  Future<Automation> save(Automation automation);
  Future<void> delete(String id);
}

abstract interface class AutomationRunRepository {
  /// Más recientes primero.
  Stream<List<AutomationRun>> watchRecent({int limit = 50});
  Future<AutomationRun> getById(String id);
  Future<AutomationRun> save(AutomationRun run);
}

/// Salida de correo de las automatizaciones.
abstract interface class MessagingGateway {
  Future<void> sendEmail({
    required String opportunityId,
    required String from,
    required String to,
    required String subject,
    required String body,
  });
}
