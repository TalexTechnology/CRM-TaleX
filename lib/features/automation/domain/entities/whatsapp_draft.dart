class WhatsAppDraft {
  const WhatsAppDraft._(this.number, this.message);

  final String number;
  final String message;

  static const _prefix = 'WhatsApp preparado para ';

  static WhatsAppDraft? prepare(String phone, String text) {
    final input = phone.trim();
    if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(input)) return null;
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    final localMobile = !input.startsWith('+') && RegExp(r'^3\d{9}$').hasMatch(digits);
    final number = localMobile ? '57$digits' : digits;
    final message = text.trim();
    if (!RegExp(r'^[1-9]\d{7,14}$').hasMatch(number) || message.isEmpty) {
      return null;
    }
    if (number.startsWith('57')) {
      if (number.length != 12) return null;
    } else if (!input.startsWith('+')) {
      return null;
    }
    return WhatsAppDraft._(number, message);
  }

  // El historial existente guarda texto. El encabezado identifica los
  // borradores nuevos sin requerir una migración de ejecuciones antiguas.
  String get logText => '$_prefix+$number\n$message';

  static WhatsAppDraft? fromLog(String log) {
    if (!log.startsWith(_prefix)) return null;
    final end = log.indexOf('\n');
    if (end == -1) return null;
    return prepare(log.substring(_prefix.length, end), log.substring(end + 1));
  }

  Uri get uri => Uri.https('wa.me', '/$number')
      .replace(query: 'text=${Uri.encodeComponent(message)}');
}
