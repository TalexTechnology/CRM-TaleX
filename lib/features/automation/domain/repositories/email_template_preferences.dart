import '../services/template_renderer.dart';

abstract interface class EmailTemplatePreferences {
  Future<Map<EmailPreset, String>> read();

  /// Un valor nulo restaura el contenido predeterminado.
  Future<void> save(EmailPreset preset, String? content);
}
