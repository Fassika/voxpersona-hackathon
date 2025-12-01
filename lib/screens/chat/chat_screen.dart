import 'package:flutter/material.dart';
import '../../models/message.dart';
import '../../widgets/mic_button.dart';
import '../../utils/audio_recorder.dart';
import '../../services/stt_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  bool _isRecording = false;
  final List<Message> _messages = [];

  Future<void> _handleMic() async {
    if (!_isRecording) {
      // Start recording
      final path = await AudioRecorder.startRecording();
      if (path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Microphone permission denied")),
        );
        return;
      }

      setState(() => _isRecording = true);

    } else {
      // Stop recording
      final filePath = await AudioRecorder.stopRecording();

      setState(() => _isRecording = false);

      if (filePath != null) {
        _messages.add(Message(sender: "assistant", text: "Transcribing..."));
        setState(() {});

        final text = await STTService.transcribeAudio(filePath);

        _messages.removeLast();

        if (text.isNotEmpty) {
          _messages.add(Message(sender: "user", text: text));
        } else {
          _messages.add(Message(sender: "assistant", text: "Didn't catch that. Please try again."));
        }

        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isUser = m.sender == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue[100] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(m.text),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  MicButton(
                    onPressed: _handleMic,
                    isRecording: _isRecording,
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
