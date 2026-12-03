import '../entities/money.dart';

abstract interface class ExchangeRateRepository {
  Stream<ExchangeRate> watch();
  Future<ExchangeRate> get();
  Future<ExchangeRate> save(ExchangeRate rate);
}
