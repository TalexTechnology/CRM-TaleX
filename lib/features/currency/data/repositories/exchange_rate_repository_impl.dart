import 'dart:async';

import '../../domain/entities/money.dart';
import '../../domain/repositories/exchange_rate_repository.dart';

/// Tasa en memoria. Pasa a la base (ajustes del workspace) con el backend.
class ExchangeRateRepositoryImpl implements ExchangeRateRepository {
  ExchangeRateRepositoryImpl({required double initialCopPerUsd})
      : _current = ExchangeRate(copPerUsd: initialCopPerUsd, updatedAt: DateTime.now());

  ExchangeRate _current;
  final _changes = StreamController<ExchangeRate>.broadcast();

  @override
  Stream<ExchangeRate> watch() {
    StreamSubscription<ExchangeRate>? sub;
    late final StreamController<ExchangeRate> out;
    out = StreamController(
      onListen: () {
        out.add(_current);
        sub = _changes.stream.listen(out.add);
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<ExchangeRate> get() async => _current;

  @override
  Future<ExchangeRate> save(ExchangeRate rate) async {
    _current = rate;
    _changes.add(rate);
    return rate;
  }
}
