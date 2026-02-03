import 'package:flutter/material.dart';
import 'game/cascade_game.dart';

void main() {
  runApp(const CascadeApp());
}

class CascadeApp extends StatelessWidget {
  const CascadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cascade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      ),
      home: const CascadeGameScreen(),
    );
  }
}
