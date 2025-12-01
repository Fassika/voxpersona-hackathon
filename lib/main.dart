import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/tts_controller.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load onboarding status before app launches
  final prefs = await SharedPreferences.getInstance();
  final bool onboardingDone = prefs.getBool("onboarding_complete") ?? false;

  runApp(
    ChangeNotifierProvider(
      create: (_) => TTSController(),
      child: VoxPersonaApp(onboardingDone: onboardingDone),
    ),
  );
}

class VoxPersonaApp extends StatelessWidget {
  final bool onboardingDone;
  const VoxPersonaApp({super.key, required this.onboardingDone});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "VoxPersona",
      debugShowCheckedModeBanner: false,

      // If onboarding was completed → go to HomeScreen
      // Otherwise → show onboarding screen
      home: onboardingDone ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}
