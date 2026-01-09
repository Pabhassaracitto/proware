// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/audio_engine.dart';
import 'screens/studio_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final audioEngine = AudioEngine();
  await audioEngine.initialize();

  runApp(
    ChangeNotifierProvider.value(
      value: audioEngine,
      child: const ProToneApp(),
    ),
  );
}

class ProToneApp extends StatelessWidget {
  const ProToneApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ProTone Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: const Color(0xFF3B82F6),
      ),
      home: const StudioScreen(),
    );
  }
}