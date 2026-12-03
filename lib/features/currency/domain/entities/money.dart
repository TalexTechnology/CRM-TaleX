import 'package:equatable/equatable.dart';

/// Monedas soportadas. El código es el que se guarda en la base.
enum Currency {
  usd('USD', 'Dólar estadounidense'),
  cop('COP', 'Peso colombiano');

  const Currency(this.code, this.label);
  final String code;
  final String label;

  static Currency fromCode(String code) =>
      Currency.values.firstWhere((c) => c.code == code, orElse: () => Currency.usd);
}

/// Tasa de cambio USD ↔ COP.
class ExchangeRate extends Equatable {
  const ExchangeRate({required this.copPerUsd, required this.updatedAt});

  /// Cuántos pesos vale un dólar.
  final double copPerUsd;
  final DateTime updatedAt;

  /// Convierte [amount] de [from] a [to].
  double convert(double amount, Currency from, Currency to) {
    if (from == to) return amount;
    return switch ((from, to)) {
      (Currency.usd, Currency.cop) => amount * copPerUsd,
      (Currency.cop, Currency.usd) => amount / copPerUsd,
      _ => amount,
    };
  }

  @override
  List<Object?> get props => [copPerUsd, updatedAt];
}
