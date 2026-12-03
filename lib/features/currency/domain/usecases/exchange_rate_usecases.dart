import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/money.dart';
import '../repositories/exchange_rate_repository.dart';

class WatchExchangeRate implements StreamUseCase<ExchangeRate, NoParams> {
  const WatchExchangeRate(this._repo);
  final ExchangeRateRepository _repo;

  @override
  Stream<ExchangeRate> call(NoParams params) => _repo.watch();
}

/// Cambia la tasa (pesos por dólar).
class SetExchangeRate implements UseCase<ExchangeRate, double> {
  const SetExchangeRate(this._repo);
  final ExchangeRateRepository _repo;

  @override
  Future<Result<ExchangeRate>> call(double copPerUsd) => guard(() async {
        if (copPerUsd <= 0) {
          throw const ValidationFailure('La tasa debe ser mayor que cero.');
        }
        return _repo.save(ExchangeRate(copPerUsd: copPerUsd, updatedAt: DateTime.now()));
      });
}
