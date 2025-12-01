// lib/services/actions/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherService {
  static Future<Map<String, dynamic>> getCurrentWeather() async {
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final url = Uri.parse(
      "https://api.open-meteo.com/v1/forecast"
      "?latitude=${pos.latitude}&longitude=${pos.longitude}"
      "&current_weather=true",
    );

    final r = await http.get(url);
    if (r.statusCode != 200) throw Exception("Weather fetch failed");

    return jsonDecode(r.body);
  }
}
