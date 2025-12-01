import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';
import 'services/schedule_service.dart';

class VoxPersonaApp extends StatelessWidget {
  const VoxPersonaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ScheduleService.init();
    return MaterialApp(
      title: 'VoxPersona',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const HomeScreen(),
    );
  }
}
