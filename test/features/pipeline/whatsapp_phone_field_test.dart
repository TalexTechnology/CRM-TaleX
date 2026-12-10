import 'package:country_picker/country_picker.dart';
import 'package:crm_talex/features/automation/domain/entities/whatsapp_draft.dart';
import 'package:crm_talex/features/pipeline/presentation/widgets/whatsapp_phone_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Busca el prefijo internacional y conserva los dígitos del contacto', (tester) async {
    final phone = TextEditingController(text: '+57 310 333 6410');
    addTearDown(phone.dispose);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: const [
        CountryLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: WhatsAppPhoneField(controller: phone)),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('whatsapp-country-picker')));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('whatsapp-country-search'));
    await tester.enterText(search, '+34');
    await tester.pumpAndSettle();
    await tester.tap(find.text('España'));
    await tester.pumpAndSettle();

    expect(phone.text, '+34 3103336410');
    final draft = WhatsAppDraft.prepare(phone.text, 'Hola')!;
    expect(draft.uri.path, '/343103336410');
  });
}
