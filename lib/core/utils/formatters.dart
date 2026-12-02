import 'package:intl/intl.dart';

final _money = NumberFormat.decimalPattern('es');
final _day = DateFormat("EEE d 'de' MMM", 'es');
final _time = DateFormat('HH:mm', 'es');
final _stamp = DateFormat("d MMM, HH:mm:ss", 'es');

String formatMoney(num value, [String currency = 'USD']) =>
    '$currency ${_money.format(value)}';

String formatDay(DateTime d) {
  final s = _day.format(d);
  return s[0].toUpperCase() + s.substring(1);
}

String formatTime(DateTime d) => _time.format(d);

String formatStamp(DateTime d) => _stamp.format(d);

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

/// "Sofía Martínez" -> "Sofía M."
String shortName(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length < 2) return name;
  return '${parts.first} ${parts[1][0]}.';
}
