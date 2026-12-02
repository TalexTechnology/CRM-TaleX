import '../../domain/entities/automation.dart';
import '../../domain/entities/automation_run.dart';
import '../../domain/repositories/automation_repository.dart';
import '../datasources/automation_local_datasource.dart';
import '../models/automation_model.dart';

class AutomationRepositoryImpl implements AutomationRepository {
  const AutomationRepositoryImpl(this._ds);
  final AutomationDataSource _ds;

  @override
  Stream<List<Automation>> watchAll() => _ds.automations
      .watch((_) => true)
      .map((rows) => rows.map(AutomationModel.fromJson).toList());

  @override
  Future<List<Automation>> getAll() async =>
      _ds.automations.all().map(AutomationModel.fromJson).toList();

  @override
  Future<Automation> getById(String id) async =>
      AutomationModel.fromJson(_ds.automations.require(id, 'Automatización'));

  @override
  Future<Automation> save(Automation automation) async {
    _ds.automations.upsert(AutomationModel.toJson(automation));
    return automation;
  }

  @override
  Future<void> delete(String id) async => _ds.automations.remove(id);
}

class AutomationRunRepositoryImpl implements AutomationRunRepository {
  const AutomationRunRepositoryImpl(this._ds);
  final AutomationDataSource _ds;

  @override
  Stream<List<AutomationRun>> watchRecent({int limit = 50}) =>
      _ds.runs.watch((_) => true).map((rows) {
        final runs = rows.map(AutomationRunModel.fromJson).toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
        return runs.take(limit).toList();
      });

  @override
  Future<AutomationRun> getById(String id) async =>
      AutomationRunModel.fromJson(_ds.runs.require(id, 'Ejecución'));

  @override
  Future<AutomationRun> save(AutomationRun run) async {
    _ds.runs.upsert(AutomationRunModel.toJson(run));
    return run;
  }
}
