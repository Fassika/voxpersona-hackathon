import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/tts_controller.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Fields
  String? selectedLanguage;
  String? selectedVoice;
  String? selectedPersonality;

  bool isSaving = false;

  Future<void> saveAndContinue() async {
    if (selectedLanguage == null ||
        selectedVoice == null ||
        selectedPersonality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("app_language", selectedLanguage!);
    await prefs.setString("voice_preference", selectedVoice!);
    await prefs.setString("persona_style", selectedPersonality!);
    await prefs.setBool("onboarding_complete", true);

    setState(() => isSaving = false);

    // Navigate to home
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tts = Provider.of<TTSController>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Setup Your Assistant"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: ListView(
          children: [
            const SizedBox(height: 12),
            const Text(
              "Preferred Language",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            DropdownButton<String>(
              hint: const Text("Select Language"),
              value: selectedLanguage,
              items: const [
                DropdownMenuItem(value: "en", child: Text("English")),
                DropdownMenuItem(value: "am", child: Text("Amharic")),
                DropdownMenuItem(value: "fr", child: Text("French")),
              ],
              onChanged: (value) {
                setState(() => selectedLanguage = value);
              },
            ),

            const SizedBox(height: 25),
            const Divider(),
            const SizedBox(height: 25),

            const Text(
              "Choose Voice",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Column(
              children: [
                RadioListTile(
                  title: Row(
                    children: [
                      const Text("Male Voice"),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.volume_up),
                        onPressed: () => tts.speak("Hello, this is the male voice sample."),
                      ),
                    ],
                  ),
                  value: "male",
                  groupValue: selectedVoice,
                  onChanged: (v) => setState(() => selectedVoice = v),
                ),
                RadioListTile(
                  title: Row(
                    children: [
                      const Text("Female Voice"),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.volume_up),
                        onPressed: () => tts.speak("Hello, this is the female voice sample."),
                      ),
                    ],
                  ),
                  value: "female",
                  groupValue: selectedVoice,
                  onChanged: (v) => setState(() => selectedVoice = v),
                ),
              ],
            ),

            const SizedBox(height: 25),
            const Divider(),
            const SizedBox(height: 25),

            const Text(
              "Assistant Personality",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Column(
              children: [
                RadioListTile(
                  title: const Text("Friendly"),
                  value: "friendly",
                  groupValue: selectedPersonality,
                  onChanged: (v) => setState(() => selectedPersonality = v),
                ),
                RadioListTile(
                  title: const Text("Professional"),
                  value: "professional",
                  groupValue: selectedPersonality,
                  onChanged: (v) => setState(() => selectedPersonality = v),
                ),
                RadioListTile(
                  title: const Text("Humorous"),
                  value: "humorous",
                  groupValue: selectedPersonality,
                  onChanged: (v) => setState(() => selectedPersonality = v),
                ),
                RadioListTile(
                  title: const Text("Calm"),
                  value: "calm",
                  groupValue: selectedPersonality,
                  onChanged: (v) => setState(() => selectedPersonality = v),
                ),
              ],
            ),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: isSaving ? null : saveAndContinue,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blueAccent,
              ),
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Continue",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
