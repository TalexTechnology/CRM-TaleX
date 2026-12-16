import '../../../../core/utils/formatters.dart';
import '../../../pipeline/domain/entities/opportunity.dart';
import '../../../pipeline/domain/entities/pipeline.dart';

/// Variables disponibles en mensajes.
const templateVariables = {
  'nombre': 'Primer nombre del contacto',
  'nombre_completo': 'Nombre del contacto',
  'empresa': 'Empresa',
  'valor': 'Valor',
  'etapa': 'Etapa actual',
  'fecha_llamada': 'Fecha de la llamada',
};

const emailTemplateVariables = {
  ...templateVariables,
  'remitente': 'Nombre de quien creó la oportunidad',
};

const defaultEmailSubject = '¿Retomamos la conversación?';
const _emailCompanyLine = 'Empresa: {{empresa}}';
const _recontactIntro = 'Te escribo para dar seguimiento a nuestra conversación. '
    'Quisiera saber si podemos retomar el contacto.';
const _recontactAction = 'Si te parece, respóndeme con un horario que te quede bien.';
const defaultEmailBody = '$_recontactIntro\n\n$_emailCompanyLine\n\n$_recontactAction';
const rescheduleEmailSubject = 'Reunión no asistida: ¿reagendamos?';
const _rescheduleAppointmentLine = 'Reunión prevista: {{fecha_llamada}}';
const _rescheduleIntro = 'Vi que no pudiste asistir a nuestra reunión.';
const _rescheduleAction =
    'Si quieres reagendarla, responde a este correo con el día y la hora que te queden mejor.';
const rescheduleEmailBody =
    '$_rescheduleIntro\n\n$_rescheduleAppointmentLine\n\n$_emailCompanyLine\n\n$_rescheduleAction';

enum EmailPreset {
  reschedule('Reagendar reunión', rescheduleEmailSubject, '$_rescheduleIntro\n\n$_rescheduleAction'),
  recontact('Volver a contactar', defaultEmailSubject, '$_recontactIntro\n\n$_recontactAction');

  const EmailPreset(this.label, this.subject, this.defaultContent);
  final String label;
  final String subject;
  final String defaultContent;

  String bodyWith(String? content) {
    final paragraphs = (content ?? defaultContent).trim().split(RegExp(r'\r?\n[ \t]*\r?\n'));
    return [
      paragraphs.first,
      if (this == reschedule) _rescheduleAppointmentLine,
      _emailCompanyLine,
      ...paragraphs.skip(1),
    ].join('\n\n');
  }
}

String emailBodyWithGreetingAndSignature(String body) {
  final text = body.trim();
  final firstLine = text.split('\n').first;
  final hasGreeting = _templateVariablePattern.allMatches(firstLine).any(
    (match) => match[1] == 'nombre' || match[1] == 'nombre_completo',
  );
  final hasSignature = _templateVariablePattern.allMatches(text).any(
    (match) => match[1] == 'remitente',
  );
  return [
    if (!hasGreeting) 'Hola {{nombre_completo}},',
    text,
    if (!hasSignature) 'Gracias,\n{{remitente}}',
  ].join('\n\n');
}

String renderEmailBody(
  String body,
  Opportunity opportunity,
  Pipeline pipeline, {
  required String senderName,
}) {
  final template = body.split('\n\n').where((paragraph) {
    if (paragraph == _rescheduleAppointmentLine) return opportunity.scheduledAt != null;
    if (paragraph == _emailCompanyLine) return opportunity.contact.company.trim().isNotEmpty;
    return true;
  }).join('\n\n');
  return renderTemplate(
    emailBodyWithGreetingAndSignature(template),
    opportunity,
    pipeline,
    senderName: senderName,
  );
}

String readableEmailTemplate(String template) => substituteTemplate(template, {
  for (final entry in emailTemplateVariables.entries) entry.key: '«${entry.value}»',
});

String parseReadableEmailTemplate(String text) {
  for (final entry in emailTemplateVariables.entries) {
    text = text.replaceAll('«${entry.value}»', '{{${entry.key}}}');
  }
  return text;
}

String renderTemplate(
  String template,
  Opportunity o,
  Pipeline p, {
  String? senderName,
}) {
  final values = {
    'nombre': o.contact.firstName,
    'nombre_completo': o.contact.name.trim(),
    'empresa': o.contact.company.trim(),
    'valor': formatMoney(o.value, o.currency),
    'etapa': p.stageById(o.stageId)?.name ?? '',
    'fecha_llamada': o.scheduledAt == null
        ? 'por definir'
        : '${formatDay(o.scheduledAt!.toLocal())} a las ${formatTime(o.scheduledAt!.toLocal())}',
    'remitente': ?senderName,
  };
  return substituteTemplate(template, values);
}

String substituteTemplate(String template, Map<String, String> values) =>
  template.replaceAllMapped(
    _templateVariablePattern,
    (m) => values[m[1]] ?? m[0]!,
  );

final _templateVariablePattern = RegExp(r'\{\{\s*(\w+)\s*\}\}');

bool isEmailAddressValid(String address) =>
    address.length <= 254 &&
    RegExp(r'^[a-zA-Z0-9.!#$%&\x27*+\/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$')
        .hasMatch(address);

bool isEmailTemplateValid(String subject, String body) =>
    subject.trim().isNotEmpty &&
    subject.length <= 200 &&
    body.trim().isNotEmpty &&
    body.length <= 10000 &&
    !subject.contains(RegExp(r'[\r\n]')) &&
    [subject, body].every(
      (text) => _templateVariablePattern.allMatches(text).every(
        (match) => emailTemplateVariables.containsKey(match[1]),
      ),
    );
