// lib/services/actions/sms_service.dart
import 'package:url_launcher/url_launcher.dart';

class SMSService {
  static Future<void> sendSMS(String number, String message) async {
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse("sms:$number?body=$encoded");
    if (!await launchUrl(uri)) throw Exception("SMS failed");
  }
}
