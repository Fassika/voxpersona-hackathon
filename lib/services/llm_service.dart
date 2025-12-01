import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';

class LLMService {
  static Future<String> generateReply(String input, String persona) async {
    // NOTE: Adjust to Google Cloud Generative Language API format and auth.
    final url = Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=\$geminiApiKey");
    final prompt = "Persona: \$persona\nUser: \$input\nAssistant:";
    final resp = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({
      'prompt': prompt
    }));
    if (resp.statusCode == 200) {
      final j = jsonDecode(resp.body);
      // parse according to actual API
      return j.toString();
    }
    return "I'm sorry, I couldn't process that.";
  }
}
