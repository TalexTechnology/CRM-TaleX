import 'package:crm_talex/features/automation/domain/entities/automation.dart';
import 'package:crm_talex/features/automation/domain/repositories/email_template_preferences.dart';
import 'package:crm_talex/features/automation/domain/services/template_renderer.dart';
import 'package:crm_talex/features/automation/presentation/widgets/step_editor_dialog.dart';
import 'package:crm_talex/features/pipeline/domain/entities/contact.dart';
import 'package:crm_talex/features/pipeline/domain/entities/opportunity.dart';
import 'package:crm_talex/features/pipeline/domain/entities/pipeline.dart';
import 'package:crm_talex/features/pipeline/domain/entities/stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _Preferences implements EmailTemplatePreferences {
  final contents = <EmailPreset, String>{};

  @override
  Future<Map<EmailPreset, String>> read() async => Map.of(contents);

  @override
  Future<void> save(EmailPreset preset, String? content) async {
    if (content == null) {
      contents.remove(preset);
    } else {
      contents[preset] = content;
    }
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  const pipeline = Pipeline(
    id: 'sales',
    name: 'Ventas',
    stages: [Stage(id: 'missed', name: 'No asistió')],
  );
  final contact = Opportunity(
    id: 'contact',
    pipelineId: pipeline.id,
    stageId: 'missed',
    contact: const Contact(
      name: 'Laura Gómez',
      email: 'laura@example.com',
      company: 'Estudio Norte',
    ),
    value: 100,
    createdAt: DateTime(2026, 12, 1),
    stageChangedAt: DateTime(2026, 12, 3),
    scheduledAt: DateTime(2026, 12, 3, 18),
  );

  testWidgets('Elegir reagendar rellena el correo y muestra datos de la oportunidad', (tester) async {
    AutomationStep? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) => TextButton(
          onPressed: () async {
            result = await showStepEditor(
              context,
              step: const SendEmailStep(id: 'email', subject: 'Asunto antiguo', body: 'Texto antiguo'),
              pipeline: pipeline,
              senderName: 'Gabriel Ramírez',
              contacts: Stream.value([contact]),
            );
          },
          child: const Text('Editar'),
        )),
      ),
    ));
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personalizado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reagendar reunión').last);
    await tester.pumpAndSettle();

    final preview = tester.widget<SelectableText>(find.byType(SelectableText)).data!;
    expect(preview, contains('laura@example.com'));
    expect(preview, contains('Hola Laura Gómez,'));
    expect(preview, contains('Empresa: Estudio Norte'));
    expect(preview, contains('Reunión prevista: Jue 3 de dic a las 18:00'));
    expect(preview, contains('Gracias,\nGabriel Ramírez'));
    expect(preview, isNot(contains('{{')));

    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(
      result,
      const SendEmailStep(id: 'email', subject: rescheduleEmailSubject, body: rescheduleEmailBody),
    );
  });

  test('No muestra campos vacíos si faltan empresa y fecha de la reunión', () {
    final body = renderEmailBody(
      rescheduleEmailBody,
      contact.copyWith(
        scheduledAt: () => null,
        contact: contact.contact.copyWith(company: ''),
      ),
      pipeline,
      senderName: 'Gabriel Ramírez',
    );
    expect(body, isNot(contains('Reunión prevista')));
    expect(body, isNot(contains('Empresa:')));
    expect(body, startsWith('Hola Laura Gómez,'));
  });

  testWidgets('Personaliza y restaura solo el contenido de la plantilla', (tester) async {
    final preferences = _Preferences();
    const original = SendEmailStep(id: 'email', subject: rescheduleEmailSubject, body: rescheduleEmailBody);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) => TextButton(
          onPressed: () => showStepEditor(
            context,
            step: original,
            pipeline: pipeline,
            senderName: 'Gabriel Ramírez',
            contacts: Stream.value([contact]),
            emailPreferences: preferences,
          ),
          child: const Text('Editar'),
        )),
      ),
    ));
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personalizar mi mensaje'));
    await tester.pumpAndSettle();
    final personalDialog = find.byType(AlertDialog).last;
    await tester.enterText(
      find.descendant(of: personalDialog, matching: find.byType(TextField)),
      '¿Tienes tiempo para retomar la reunión?',
    );
    await tester.tap(find.text('Guardar mi mensaje'));
    await tester.pumpAndSettle();
    expect(preferences.contents, {EmailPreset.reschedule: '¿Tienes tiempo para retomar la reunión?'});
    final preview = tester.widget<SelectableText>(find.byType(SelectableText)).data!;
    expect(preview, contains('Asunto: $rescheduleEmailSubject'));
    expect(preview, contains('Reunión prevista:'));
    expect(preview, contains('¿Tienes tiempo para retomar la reunión?'));
    expect(preview, contains('Gabriel Ramírez'));
    expect(original.body, rescheduleEmailBody);

    await tester.tap(find.text('Personalizar mi mensaje'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restaurar mensaje predeterminado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar mi mensaje'));
    await tester.pumpAndSettle();
    expect(preferences.contents, isEmpty);
    expect(tester.widget<SelectableText>(find.byType(SelectableText)).data,
        contains('Vi que no pudiste asistir'));
  });
}
