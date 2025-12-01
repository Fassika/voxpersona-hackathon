// lib/services/tts_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/secrets.dart';

class TTSResult {
  final Uint8List bytes;
  final String ext; // 'mp3' or 'wav' etc
  TTSResult(this.bytes, this.ext);
}

class TTSService {
  /// Synthesize [text] using ElevenLabs TTS with optional [voiceId].
  /// Returns bytes + extension when successful, or throws on error.
  static Future<TTSResult> synthesize({
    required String text,
    String? voiceId,
    double? stability,
    double? similarityBoost,
    String? model, // optional model param if API supports it
  }) async {
    final id = voiceId ?? elevenLabsDefaultVoiceId;
    final url = Uri.parse('https://api.elevenlabs.io/v1/text-to-speech/$id');

    final requestBody = {
      'text': text,
      if (stability != null) 'stability': stability,
      if (similarityBoost != null) 'similarity_boost': similarityBoost,
      if (model != null) 'model_id': model,
    };

    final resp = await http.post(
      url,
      headers: {
        'xi-api-key': elevenLabsApiKey,
        'Content-Type': 'application/json',
        'Accept': 'audio/mpeg, audio/wav, application/octet-stream',
      },
      body: jsonEncode(requestBody),
    );

    if (resp.statusCode == 200) {
      final contentType = resp.headers['content-type'] ?? '';
      final bytes = resp.bodyBytes;

      // determine extension by content-type
      String ext = 'mp3';
      if (contentType.contains('mpeg') || contentType.contains('mp3')) {
        ext = 'mp3';
      } else if (contentType.contains('wav')) {
        ext = 'wav';
      } else if (contentType.contains('ogg')) {
        ext = 'ogg';
      } else {
        // fallback: try to detect from bytes header (not foolproof)
        ext = 'mp3';
      }

      return TTSResult(Uint8List.fromList(bytes), ext);
    } else {
      // Try to parse JSON to provide actionable error
      String message = 'TTS request failed: ${resp.statusCode}';
      try {
        final j = jsonDecode(resp.body);
        if (j is Map && j.containsKey('detail')) message += ' - ${j['detail']}';
      } catch (_) {}
      throw Exception(message);
    }
  }
}
