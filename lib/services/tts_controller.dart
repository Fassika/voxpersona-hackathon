// lib/services/tts_controller.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../services/tts_service.dart';
import '../utils/audio_player_service.dart';

class TTSController with ChangeNotifier {
  final AudioPlayerService _audio = AudioPlayerService();
  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  Future<void> speak(String text, {String? voiceId, double? stability, double? similarityBoost}) async {
    try {
      final TTSResult res = await TTSService.synthesize(
        text: text,
        voiceId: voiceId,
        stability: stability,
        similarityBoost: similarityBoost,
      );

      _isPlaying = true;
      notifyListeners();

      await _audio.playBytes(res.bytes, ext: res.ext);

      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      _isPlaying = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> stop() async {
    await _audio.stop();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> pause() async {
    await _audio.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> disposeController() async {
    await _audio.dispose();
  }
}
