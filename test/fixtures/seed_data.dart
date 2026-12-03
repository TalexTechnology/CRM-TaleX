/// Datos de ejemplo SOLO para tests. La app arranca vacía.
class SeedData {
  const SeedData._();

  static const salesPipelineId = 'pl_comercial';
  static const highTicketPipelineId = 'pl_high_ticket';

  static List<Map<String, dynamic>> pipelines() => [
        {
          'id': salesPipelineId,
          'name': 'Pipeline comercial',
          'stages': [
            {'id': 'st_nuevo', 'name': 'Nuevo lead', 'kind': 'open'},
            {'id': 'st_contactado', 'name': 'Contactado', 'kind': 'open'},
            {'id': 'st_calificado', 'name': 'Calificado', 'kind': 'open'},
            {'id': 'st_agendada', 'name': 'Llamada agendada', 'kind': 'open'},
            {'id': 'st_asistio', 'name': 'Asistió', 'kind': 'open'},
            {'id': 'st_no_asistio', 'name': 'No asistió', 'kind': 'risk'},
            {'id': 'st_seguimiento', 'name': 'Seguimiento', 'kind': 'open'},
            {'id': 'st_cerrado', 'name': 'Cerrado', 'kind': 'won'},
            {'id': 'st_perdido', 'name': 'Perdido', 'kind': 'lost'},
          ],
        },
        {
          'id': highTicketPipelineId,
          'name': 'Ventas high ticket',
          'stages': [
            {'id': 'ht_aplicacion', 'name': 'Aplicación', 'kind': 'open'},
            {'id': 'ht_entrevista', 'name': 'Entrevista', 'kind': 'open'},
            {'id': 'ht_propuesta', 'name': 'Propuesta enviada', 'kind': 'open'},
            {'id': 'ht_ganado', 'name': 'Ganado', 'kind': 'won'},
          ],
        },
      ];

  static List<Map<String, dynamic>> opportunities() {
    final now = DateTime.now();
    var i = 0;
    Map<String, dynamic> o(
      String stage,
      String name,
      String company,
      num value, {
      String pipeline = salesPipelineId,
      int? callInDays,
      String notes = '',
    }) {
      i++;
      final created = now.subtract(Duration(days: 20 - i % 18, hours: i * 3));
      final slug = name.toLowerCase().split(' ').first
          .replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i')
          .replaceAll('ó', 'o').replaceAll('ú', 'u');
      final domain = company.toLowerCase().replaceAll(' ', '');
      return {
        'id': 'op_$i',
        'pipeline_id': pipeline,
        'stage_id': stage,
        'contact': {
          'name': name,
          'company': company,
          'phone': '+57 3${10 + i} ${400 + i * 7} ${1000 + i * 131}',
          'email': '$slug@$domain.co',
        },
        'value': value,
        'currency': 'USD',
        'created_at': created.toIso8601String(),
        'stage_changed_at': created.add(const Duration(days: 2)).toIso8601String(),
        'scheduled_at': callInDays == null
            ? null
            : DateTime(now.year, now.month, now.day + callInDays, 16).toIso8601String(),
        'notes': notes,
        'activity': [
          {'at': created.toIso8601String(), 'type': 'created', 'text': 'Oportunidad creada'},
        ],
      };
    }

    return [
      o('st_nuevo', 'Lorena Quintero', 'Café Altura', 1200),
      o('st_nuevo', 'Andrés Bermúdez', 'Logística Andina', 1500),
      o('st_nuevo', 'Camila Restrepo', 'Pausa Yoga', 1700),
      o('st_contactado', 'Julián Ospina', 'Taller Norte', 1000),
      o('st_contactado', 'Mariana Duque', 'Estudio Brava', 1300),
      o('st_calificado', 'Felipe Arango', 'Constructora Meseta', 1800),
      o('st_calificado', 'Natalia Cardona', 'Suministros Delta', 1400),
      o('st_agendada', 'Tomás Valencia', 'Innova Labs', 1600, callInDays: 1,
          notes: 'Interesado en el programa de dirección comercial. Pidió revisar una campaña actual.'),
      o('st_agendada', 'Daniela Salazar', 'Crece Digital', 2000, callInDays: 2),
      o('st_agendada', 'Sebastián Mejía', 'NextGen Academy', 1300, callInDays: 3),
      o('st_asistio', 'Valeria Gómez', 'CoreMedia', 2000),
      o('st_asistio', 'Nicolás Franco', 'Peak Fitness', 1500),
      o('st_no_asistio', 'Mateo Cifuentes', 'TrendLab', 1200),
      o('st_seguimiento', 'Paula Rendón', 'Wellness Pro', 1600),
      o('st_seguimiento', 'Lucas Herrera', 'AutoPlus', 1500),
      o('st_cerrado', 'Juliana Patiño', 'Growth Hub', 2800),
      o('st_cerrado', 'Ricardo Londoño', 'EduMax', 2500),
      o('ht_aplicacion', 'Isabela Correa', 'Clínica Sana', 8000, pipeline: highTicketPipelineId),
      o('ht_entrevista', 'Martín Zuluaga', 'Fondo Raíz', 12000, pipeline: highTicketPipelineId),
      o('ht_propuesta', 'Gabriela Toro', 'Marca Viva', 9500, pipeline: highTicketPipelineId),
    ];
  }

  static List<Map<String, dynamic>> automations() => [
        {
          'id': 'au_no_show',
          'name': 'Rescate de no asistencia',
          'active': true,
          'trigger': {
            'type': 'stage_entered',
            'pipeline_id': salesPipelineId,
            'stage_id': 'st_no_asistio',
          },
          'steps': [
            {'id': 's1', 'type': 'wait', 'amount': 10, 'unit': 'minutes'},
            {'id': 's2', 'type': 'continue_if_in_stage', 'stage_id': 'st_no_asistio'},
            {
              'id': 's3',
              'type': 'whatsapp',
              'template':
                  'Hola {{nombre}}, noté que no pudiste conectarte a la llamada. ¿Te queda bien reagendar esta semana?',
            },
            {'id': 's4', 'type': 'move_stage', 'stage_id': 'st_seguimiento'},
          ],
        },
        {
          'id': 'au_welcome',
          'name': 'Primer contacto con lead nuevo',
          'active': true,
          'trigger': {'type': 'opportunity_created', 'pipeline_id': salesPipelineId},
          'steps': [
            {'id': 's1', 'type': 'wait', 'amount': 2, 'unit': 'minutes'},
            {
              'id': 's2',
              'type': 'whatsapp',
              'template': 'Hola {{nombre}}, soy del equipo de TaleX. Vi tu interés y quiero entender qué necesita {{empresa}}. ¿Hablamos hoy?',
            },
            {'id': 's3', 'type': 'move_stage', 'stage_id': 'st_contactado'},
          ],
        },
        {
          'id': 'au_call_reminder',
          'name': 'Confirmación de llamada',
          'active': true,
          'trigger': {
            'type': 'stage_entered',
            'pipeline_id': salesPipelineId,
            'stage_id': 'st_agendada',
          },
          'steps': [
            {
              'id': 's1',
              'type': 'email',
              'subject': '{{nombre}}, tu llamada con TaleX',
              'body': 'Te esperamos el {{fecha_llamada}}. Si no puedes, responde este correo y la movemos.',
            },
            {'id': 's2', 'type': 'wait', 'amount': 1, 'unit': 'days'},
            {
              'id': 's3',
              'type': 'whatsapp',
              'template': 'Hola {{nombre}}, te recuerdo la llamada: {{fecha_llamada}}.',
            },
          ],
        },
      ];
}
