import '../../../../core/error/failure.dart';
import '../../../../core/utils/json_table.dart';
import '../../../pipeline/data/datasources/seed_data.dart';

abstract interface class AutomationDataSource {
  JsonTable get automations;
  JsonTable get runs;
}

class AutomationLocalDataSource implements AutomationDataSource {
  @override
  final JsonTable automations = JsonTable(_seed());

  @override
  final JsonTable runs = JsonTable();

  static List<Map<String, dynamic>> _seed() => [
        {
          'id': 'au_no_show',
          'name': 'Rescate de no asistencia',
          'active': true,
          'trigger': {
            'type': 'stage_entered',
            'pipeline_id': SeedData.salesPipelineId,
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
          'trigger': {'type': 'opportunity_created', 'pipeline_id': SeedData.salesPipelineId},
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
            'pipeline_id': SeedData.salesPipelineId,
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

Never _missing(String what) => throw NotFoundFailure('$what no encontrada.');

extension JsonTableFind on JsonTable {
  Map<String, dynamic> require(String id, String what) => find(id) ?? _missing(what);
}
