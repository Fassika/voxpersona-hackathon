import 'package:url_launcher/url_launcher.dart';

class CallSmsService {
  static Future<void> makeCall(String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    await launchUrl(uri);
  }

  static Future<void> sendSMS(String number, String text) async {
    final Uri uri = Uri(scheme: 'sms', path: number, queryParameters: {'body': text});
    await launchUrl(uri);
  }
}
