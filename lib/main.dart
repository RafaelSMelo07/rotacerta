import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const RotaCertaApp());
}

class RotaCertaApp extends StatelessWidget {
  const RotaCertaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RotaCerta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E56A0)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
