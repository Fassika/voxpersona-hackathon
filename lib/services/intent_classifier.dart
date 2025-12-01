// lib/services/intent_classifier.dart
import '../models/intent.dart';
import 'gemini_service.dart';

class IntentClassifier {
  static final _smsKeywords = ['text', 'sms', 'message'];
  static final _callKeywords = ['call', 'dial', 'ring'];
  static final _weatherKeywords = ['weather', 'temperature', 'forecast', 'rain', 'sunny', 'wind'];
  static final _reminderKeywords = ['remind', 'reminder', 'schedule', 'alarm', 'notify'];

  static DetectedIntent _ruleBased(String input) {
    final lower = input.toLowerCase();

    if (_smsKeywords.any(lower.contains)) {
      return DetectedIntent(IntentType.sms);
    }
    if (_callKeywords.any(lower.contains)) {
      return DetectedIntent(IntentType.call);
    }
    if (_weatherKeywords.any(lower.contains)) {
      return DetectedIntent(IntentType.weather);
    }
    if (_reminderKeywords.any(lower.contains)) {
      return DetectedIntent(IntentType.reminder);
    }
    return DetectedIntent(IntentType.unknown);
  }

  /// Fallback to LLM for complex or unknown phrasing.
  static Future<DetectedIntent> detect(String input) async {
    final rule = _ruleBased(input);
    if (rule.type != IntentType.unknown) return rule;

    final llmResponse = await GeminiService.generateResponse(
      """
      Classify the user's intention into one of the following EXACT labels:
      [sms, call, weather, reminder, smallTalk]

      User Input: "$input"
      Return ONLY the label.
      """,
    );

    final label = llmResponse.trim().toLowerCase();

    switch (label) {
      case "sms":
        return DetectedIntent(IntentType.sms);
      case "call":
        return DetectedIntent(IntentType.call);
      case "weather":
        return DetectedIntent(IntentType.weather);
      case "reminder":
        return DetectedIntent(IntentType.reminder);
      case "smalltalk":
        return DetectedIntent(IntentType.smallTalk);
      default:
        return DetectedIntent(IntentType.unknown);
    }
  }
}
