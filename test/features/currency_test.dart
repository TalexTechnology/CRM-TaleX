import 'package:crm_talex/features/currency/domain/entities/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rate = ExchangeRate(copPerUsd: 4000, updatedAt: DateTime(2026));

  test('USD a COP y de vuelta', () {
    expect(rate.convert(10, Currency.usd, Currency.cop), 40000);
    expect(rate.convert(40000, Currency.cop, Currency.usd), 10);
    expect(rate.convert(7, Currency.usd, Currency.usd), 7);
  });

  test('código desconocido cae en USD', () {
    expect(Currency.fromCode('COP'), Currency.cop);
    expect(Currency.fromCode('EUR'), Currency.usd);
  });
}
