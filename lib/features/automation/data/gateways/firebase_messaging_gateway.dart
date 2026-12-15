import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../../../core/error/failure.dart';
import '../../../../core/session/workspace_context.dart';
import '../../domain/repositories/automation_repository.dart';

class FirebaseMessagingGateway implements MessagingGateway {
  FirebaseMessagingGateway(this._auth, this._workspace);

  final FirebaseAuth _auth;
  final WorkspaceContext _workspace;

  @override
  Future<void> sendEmail({
    required String opportunityId,
    required String from,
    required String to,
    required String subject,
    required String body,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified || user.email != from) {
      throw const ValidationFailure('La sesión del remitente cambió.');
    }
    final workspaceId = _workspace.id;
    final token = await user.getIdToken();
    if (token == null || _auth.currentUser?.uid != user.uid ||
        !_workspace.isSet || _workspace.id != workspaceId) {
      throw const ValidationFailure('La sesión del remitente cambió.');
    }
    final projectId = _auth.app.options.projectId;
    final response = await http.post(
      Uri.https('us-central1-$projectId.cloudfunctions.net', '/sendOpportunityCreatorEmail'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'data': {
          'workspaceId': workspaceId,
          'opportunityId': opportunityId,
          'to': to,
          'subject': subject,
          'body': body,
          'senderTemplateVersion': 1,
        },
      }),
    ).timeout(const Duration(seconds: 35));
    if (response.statusCode == 404) {
      throw const UnexpectedFailure('El servicio de correo todavía no está disponible en Firebase.');
    }
    final Object? payload;
    try {
      payload = jsonDecode(response.body);
    } on FormatException {
      throw const UnexpectedFailure('El servicio de correo no está disponible.');
    }
    if ((response.statusCode, payload) case (200, {'result': {'accepted': true}})) {
      return;
    }
    if (payload case {'error': {'message': final String message}}) {
      throw ValidationFailure(message);
    }
    throw const UnexpectedFailure('El servicio de correo no confirmó el envío.');
  }
}
