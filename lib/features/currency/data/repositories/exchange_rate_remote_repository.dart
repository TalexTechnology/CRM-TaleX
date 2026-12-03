import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../../core/dataconnect/live_cache.dart';
import '../../../../core/session/workspace_context.dart';
import '../../domain/entities/money.dart';
import '../../domain/repositories/exchange_rate_repository.dart';

/// Tasa COP/USD guardada en el workspace (`Workspace.copPerUsd`).
class ExchangeRateRemoteRepository implements ExchangeRateRepository {
  ExchangeRateRemoteRepository(this._crm, this._ws) {
    _cache = LiveCache(_fetch);
  }

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  late final LiveCache<ExchangeRate> _cache;

  Future<ExchangeRate> _fetch() async {
    final res = await _crm.myWorkspaces().ref().execute(fetchPolicy: QueryFetchPolicy.serverOnly);
    final mine = res.data.workspaceMembers.where((m) => m.workspace.id == _ws.id).firstOrNull;
    return ExchangeRate(copPerUsd: mine?.workspace.copPerUsd ?? 4000, updatedAt: DateTime.now());
  }

  @override
  Stream<ExchangeRate> watch() => _cache.watch();

  @override
  Future<ExchangeRate> get() => _cache.get();

  @override
  Future<ExchangeRate> save(ExchangeRate rate) async {
    await _crm.setExchangeRate(workspaceId: _ws.id, copPerUsd: rate.copPerUsd).execute();
    _cache.set(rate);
    return rate;
  }

  void dispose() => _cache.dispose();
}
