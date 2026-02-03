import 'package:flutter/material.dart';
import 'game/push_game.dart';

void main() {
  runApp(const PushApp());
}

class PushApp extends StatelessWidget {
  const PushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Push',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      ),
      home: const PushGameScreen(),
    );
  }
}
