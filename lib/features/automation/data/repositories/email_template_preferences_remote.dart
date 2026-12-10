import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart';
import '../../../../core/error/failure.dart';
import '../../domain/repositories/email_template_preferences.dart';
import '../../domain/services/template_renderer.dart';

class EmailTemplatePreferencesRemote implements EmailTemplatePreferences {
  const EmailTemplatePreferencesRemote(this._crm);

  final CrmConnector _crm;

  @override
  Future<Map<EmailPreset, String>> read() async {
    final result = await _crm.myEmailTemplates().ref().execute(fetchPolicy: QueryFetchPolicy.serverOnly);
    final user = result.data.user;
    if (user == null) throw const NotFoundFailure('No se encontró el perfil de la cuenta.');
    return {
      EmailPreset.reschedule: ?user.rescheduleEmailContent,
      EmailPreset.recontact: ?user.recontactEmailContent,
    };
  }

  @override
  Future<void> save(EmailPreset preset, String? content) async {
    final saved = switch (preset) {
      EmailPreset.reschedule =>
        (await _crm.setMyRescheduleEmailContent().content(content).execute()).data.user_update != null,
      EmailPreset.recontact =>
        (await _crm.setMyRecontactEmailContent().content(content).execute()).data.user_update != null,
    };
    if (!saved) throw const NotFoundFailure('No se encontró el perfil de la cuenta.');
  }
}
