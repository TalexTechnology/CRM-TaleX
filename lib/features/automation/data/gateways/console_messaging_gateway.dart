import 'dart:developer' as dev;

import '../../domain/repositories/automation_repository.dart';

/// Gateway de demo: registra el mensaje en consola.
/// Cambiar por `WhatsAppCloudGateway` (Meta Cloud API) en producción.
class ConsoleMessagingGateway implements MessagingGateway {
  @override
  Future<void> sendWhatsApp({required String phone, required String text}) async {
    dev.log('→ $phone: $text', name: 'whatsapp');
  }

  @override
  Future<void> sendEmail({
    required String to,
    required String subject,
    required String body,
  }) async {
    dev.log('→ $to [$subject] $body', name: 'email');
  }
}
