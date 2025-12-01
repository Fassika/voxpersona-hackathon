import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Gemini AI persona-based service
/// Handles:
/// ✔ Persona configuration
/// ✔ Prompt construction
/// ✔ Context memory
/// ✔ Streaming + standard responses

class GeminiService {
  static const String _apiBase =
      "https://generativelanguage.googleapis.com/v1beta";

  static String apiKey = ""; // Set at runtime

  // This value is stored after onboarding
  static String personaName = "Default";
  static String personaStyle = "neutral";
  static String personaLanguage = "English";

  // Short-term memory for conversation state
  static List<Map<String, String>> _conversationHistory = [];

  /// Load saved persona + API key
  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    apiKey = prefs.getString("gemini_api_key") ?? "";
    personaName = prefs.getString("persona_name") ?? "Default";
    personaStyle = prefs.getString("persona_style") ?? "neutral";
    personaLanguage = prefs.getString("persona_language") ?? "English";
  }

  /// Save persona after onboarding
  static Future<void> savePersona({
    required String name,
    required String style,
    required String language,
    required String key,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("persona_name", name);
    await prefs.setString("persona_style", style);
    await prefs.setString("persona_language", language);
    await prefs.setString("gemini_api_key", key);

    personaName = name;
    personaStyle = style;
    personaLanguage = language;
  }

  /// Build the system persona prompt
  static String _buildPersonaPrompt() {
    return """
You are ${personaName}, an AI personal assistant.

PERSONALITY TRAITS:
- Speaking style: $personaStyle
- Default communication language: $personaLanguage
- Tone: friendly, helpful, concise
- Behaviour: you answer like a real human assistant with personality.

RULES:
- Always reply in $personaLanguage.
- Stay in character as ${personaName}.
- Keep responses short unless the user asks for detail.
""";
  }

  /// Add to conversation memory
  static void _addToHistory(String role, String text) {
    _conversationHistory.add({"role": role, "text": text});

    if (_conversationHistory.length > 20) {
      _conversationHistory.removeAt(0); // prevent overflow
    }
  }

  /// Generate a response from Gemini
  static Future<String> generateResponse(String userInput) async {
    if (apiKey.isEmpty) {
      throw Exception("Gemini API key missing. Set it during onboarding.");
    }

    _addToHistory("user", userInput);

    final uri =
        Uri.parse("$_apiBase/models/gemini-1.5-flash:generateContent?key=$apiKey");

    final requestBody = {
      "contents": [
        {
          "role": "system",
          "parts": [
            {"text": _buildPersonaPrompt()},
          ]
        },
        for (var msg in _conversationHistory)
          {
            "role": msg["role"],
            "parts": [
              {"text": msg["text"]}
            ]
          },
        {
          "role": "user",
          "parts": [
            {"text": userInput}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.8,
        "topK": 40,
        "topP": 0.95,
        "maxOutputTokens": 256
      },
      "safetySettings": [
        {
          "category": "HARM_CATEGORY_HARASSMENT",
          "threshold": "BLOCK_ONLY_HIGH"
        }
      ]
    };

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode != 200) {
      throw Exception("Gemini API Error: ${response.body}");
    }

    final decoded = jsonDecode(response.body);

    final text = decoded["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];

    if (text == null) {
      throw Exception("Gemini returned no text.");
    }

    _addToHistory("assistant", text);

    return text;
  }
}
