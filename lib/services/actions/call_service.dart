// lib/services/actions/call_service.dart
import 'package:url_launcher/url_launcher.dart';

class CallService {
  static Future<void> makeCall(String number) async {
    final uri = Uri.parse("tel:$number");
    if (!await launchUrl(uri)) throw Exception("Call failed");
  }
}
