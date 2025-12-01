import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';

class STTService {
  static Future<String> transcribeAudio(String filePath) async {
    final url = Uri.parse("https://api.elevenlabs.io/v1/speech-to-text");

    final request = http.MultipartRequest("POST", url);
    request.headers["xi-api-key"] = elevenLabsApiKey;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',  // required field name
        filePath,
        filename: 'audio.wav',
        contentType: MediaType('audio', 'wav'),
      ),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final jsonResp = jsonDecode(body);
      return jsonResp["text"] ?? "";
    } else {
      print("STT error: ${response.statusCode} -> $body");
      return "";
    }
  }
}
