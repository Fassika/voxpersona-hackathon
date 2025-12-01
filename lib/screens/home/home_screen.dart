import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/gemini_service.dart';
import '../../services/intent_service.dart';
import '../../services/elevenlabs_service.dart';
import '../../services/tts_controller.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late GeminiService gemini;
  late IntentService intentService;
  late ElevenLabsService elevenlabs;

  String? language;
  String? personality;
  String? voiceId;

  final TextEditingController _controller = TextEditingController();
  String assistantReply = "";

  @override
  void initState() {
    super.initState();
    _loadPrefs();

    gemini = GeminiService("YOUR_GEMINI_API_KEY");
    intentService = IntentService("YOUR_GEMINI_API_KEY");
    elevenlabs = ElevenLabsService("YOUR_ELEVENLABS_API_KEY");
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    language = prefs.getString("language");
    personality = prefs.getString("personality");
    voiceId = prefs.getString("voice_id");
    setState(() {});
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    assistantReply = "Processing...";
    setState((){});

    // STEP 1: Detect user intent
    final intent = await intentService.detectIntent(text);

    switch (intent["intent"]) {

      case "send_sms":
        assistantReply = "Okay, sending SMS to ${intent['entities']['recipient']}.";
        break;

      case "call_contact":
        assistantReply = "Calling ${intent['entities']['recipient']}...";
        break;

      case "get_weather":
        assistantReply = "Let me fetch the weather for you.";
        break;

      case "create_reminder":
        assistantReply = "Reminder created!";
        break;

      case "smalltalk":
        assistantReply = await gemini.generatePersonaReply(
          userMessage: text,
          language: language!,
          personality: personality!,
        );
        break;

      default:
        // Default LLM response
        assistantReply = await gemini.generatePersonaReply(
          userMessage: text,
          language: language!,
          personality: personality!,
        );
    }

    setState(() {});

    // STEP 2: ElevenLabs TTS playback
    final audioBytes = await elevenlabs.generateTTS(
      text: assistantReply,
      voiceId: voiceId!,
    );

    if (!mounted) return;

    Provider.of<TTSController>(context, listen: false)
        .playAudioBytes(audioBytes);

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("VoxPersona Assistant"),
        centerTitle: true,
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ===== ASSISTANT REPLY BUBBLE =====
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Text(
                    assistantReply,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),

            // ===== INPUT FIELD =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Say something...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // SEND BUTTON
                  IconButton(
                    icon: const Icon(Icons.send, size: 28),
                    onPressed: _handleSend,
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
