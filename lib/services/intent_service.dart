import 'dart:convert';
import 'package:http/http.dart' as http;

class IntentService {
  final String apiKey;

  IntentService(this.apiKey);

  /// Main intent analyzer function
  Future<Map<String, dynamic>> detectIntent(String message) async {
    final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$apiKey");

    final body = {
      "contents": [
        {
          "parts": [
            {
              "text": _buildSystemPrompt(message),
            }
          ]
        }
      ]
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      return {
        "intent": "unknown",
        "entities": {},
      };
    }

    final data = jsonDecode(response.body);

    final rawText =
        data["candidates"][0]["content"]["parts"][0]["text"] as String;

    final trimmed = rawText.replaceAll("```json", "").replaceAll("```", "");

    return jsonDecode(trimmed);
  }

  /// System prompt → Gemini produces clean JSON
  String _buildSystemPrompt(String msg) {
    return """
You are an AI intent detection engine. Analyze the user message and return ONLY a JSON object.

User message:
"$msg"

Extract:

{
  "intent": "<intent_name>",
  "entities": {
    ...
  }
}

Supported intents:

1. "send_sms"
   Entities: { "recipient": "...", "message": "..." }

2. "call_contact"
   Entities: { "recipient": "..." }

3. "get_weather"
   Entities: { "location": "..." }

4. "create_reminder"
   Entities: { "task": "...", "datetime": "..." }

5. "smalltalk"
   Entities: {}

If unclear → intent = "unknown"

Return only valid JSON.
""";
  }
}
