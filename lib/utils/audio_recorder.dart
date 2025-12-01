import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class AudioRecorder {
  static final _recorder = Record();

  /// Start recording to a temporary file
  static Future<String?> startRecording() async {
    if (!await _recorder.hasPermission()) {
      return null;
    }

    final dir = await getTemporaryDirectory();
    final filePath = "${dir.path}/voice_input_${DateTime.now().millisecondsSinceEpoch}.wav";

    await _recorder.start(
      path: filePath,
      encoder: AudioEncoder.wav,
      bitRate: 128000,
      samplingRate: 44100,
    );

    return filePath;
  }

  /// Stop recording and return the recorded file path
  static Future<String?> stopRecording() async {
    return await _recorder.stop();
  }

  static Future<bool> isRecording() async {
    return await _recorder.isRecording();
  }
}
