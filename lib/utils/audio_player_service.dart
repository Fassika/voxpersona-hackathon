// lib/utils/audio_player_service.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  String? _currentFilePath;

  /// Play raw audio bytes. [ext] should be 'mp3','wav', 'ogg' etc.
  Future<void> playBytes(Uint8List bytes, {String ext = 'mp3'}) async {
    // Write bytes to temp file
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/voxpersona_tts_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    _currentFilePath = filePath;

    try {
      await _player.setFilePath(filePath);
      await _player.play();
    } catch (e) {
      // Clean up file if needed
      // ignore: avoid_print
      print('AudioPlayerService play error: $e');
      rethrow;
    }
  }

  Future<void> pause() async {
    if (_player.playing) await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
    if (_currentFilePath != null) {
      try {
        final file = File(_currentFilePath!);
        if (await file.exists()) await file.delete();
      } catch (_) {}
      _currentFilePath = null;
    }
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  bool isPlaying() => _player.playing;

  Future<void> dispose() async {
    await _player.dispose();
    if (_currentFilePath != null) {
      try {
        final file = File(_currentFilePath!);
        if (await file.exists()) await file.delete();
      } catch (_) {}
      _currentFilePath = null;
    }
  }
}
