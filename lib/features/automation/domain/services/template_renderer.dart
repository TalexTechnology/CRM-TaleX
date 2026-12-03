import '../../../../core/utils/formatters.dart';
import '../../../pipeline/domain/entities/opportunity.dart';
import '../../../pipeline/domain/entities/pipeline.dart';

/// Variables disponibles en mensajes.
const templateVariables = {
  'nombre': 'Primer nombre',
  'nombre_completo': 'Nombre completo',
  'empresa': 'Empresa',
  'valor': 'Valor',
  'etapa': 'Etapa actual',
  'fecha_llamada': 'Fecha de la llamada',
};

String renderTemplate(String template, Opportunity o, Pipeline p) {
  final values = {
    'nombre': o.contact.firstName,
    'nombre_completo': o.contact.name,
    'empresa': o.contact.company,
    'valor': formatMoney(o.value, o.currency),
    'etapa': p.stageById(o.stageId)?.name ?? '',
    'fecha_llamada': o.scheduledAt == null
        ? 'por definir'
        : '${formatDay(o.scheduledAt!)} a las ${formatTime(o.scheduledAt!)}',
  };
  return template.replaceAllMapped(
    RegExp(r'\{\{\s*(\w+)\s*\}\}'),
    (m) => values[m[1]] ?? m[0]!,
  );
}
