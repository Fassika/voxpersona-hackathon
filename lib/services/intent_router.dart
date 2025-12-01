// lib/services/intent_router.dart
import '../models/intent.dart';
import 'actions/sms_service.dart';
import 'actions/call_service.dart';
import 'actions/weather_service.dart';
import 'actions/reminder_service.dart';

class IntentRouter {
  static Future<String> execute(DetectedIntent intent, String userText) async {
    switch (intent.type) {
      case IntentType.sms:
        return _executeSMS(userText);

      case IntentType.call:
        return _executeCall(userText);

      case IntentType.weather:
        return _executeWeather();

      case IntentType.reminder:
        return _executeReminder(userText);

      case IntentType.smallTalk:
        return "Sure! Let's chat 😊";

      default:
        return "Let me think… I'm not sure what you meant.";
    }
  }

  static Future<String> _executeSMS(String text) async {
    // Extract number/message using LLM
    // Example: “Send a text to John: I will arrive late.”
    // For now, placeholder:
    await SMSService.sendSMS("1234567890", "Hello from Vox Persona!");
    return "Text sent!";
  }

  static Future<String> _executeCall(String text) async {
    await CallService.makeCall("1234567890");
    return "Calling now...";
  }

  static Future<String> _executeWeather() async {
    final weather = await WeatherService.getCurrentWeather();
    final temp = weather["current_weather"]["temperature"];
    final wind = weather["current_weather"]["windspeed"];
    return "It's currently $temp°C with wind at $wind km/h.";
  }

  static Future<String> _executeReminder(String text) async {
    final time = DateTime.now().add(const Duration(minutes: 1));
    await ReminderService.scheduleReminder("Your task", time);
    return "Reminder set!";
  }
}
