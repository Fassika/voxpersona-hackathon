import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static Future<Map<String,dynamic>?> fetchWeather(double lat, double lon) async {
    final url = Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=\$lat&longitude=\$lon&hourly=temperature_2m,uv_index,precipitation_probability');
    final resp = await http.get(url);
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    return null;
  }
}
