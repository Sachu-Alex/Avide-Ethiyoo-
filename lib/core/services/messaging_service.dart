import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class MessagingService {
  MessagingService._();
  static final MessagingService instance = MessagingService._();

  /// Send via SMS (opens SMS app pre-filled)
  Future<bool> sendSms({
    required String phoneNumber,
    required String message,
  }) async {
    final cleaned = _cleanPhone(phoneNumber);
    final encoded = Uri.encodeComponent(message);

    Uri uri;
    if (Platform.isAndroid) {
      uri = Uri.parse('sms:$cleaned?body=$encoded');
    } else {
      uri = Uri.parse('sms:$cleaned&body=$encoded');
    }

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }

  /// Send via WhatsApp deep link
  Future<bool> sendWhatsApp({
    required String phoneNumber,
    required String message,
  }) async {
    final cleaned = _cleanPhone(phoneNumber);
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('https://wa.me/$cleaned?text=$encoded');

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  String _cleanPhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
}
