// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'todo_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final String _fullText = "Welcome to To-Do App"; // النص اللي هيظهر حرف حرف
  String _visibleText = ""; // النص اللي ظهر لحد دلوقتي
  int _currentIndex = 0;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    const duration = Duration(milliseconds: 100); // سرعة الكتابة
    _typingTimer = Timer.periodic(duration, (timer) {
      if (_currentIndex < _fullText.length) {
        setState(() {
          _visibleText = _fullText.substring(0, _currentIndex + 1);
          _currentIndex++;
        });
      } else {
        timer.cancel();
        // لما يخلص الانيميشن، استنى ثانية وادخل على الهوم
        Future.delayed(const Duration(seconds: 1), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ToDoScreen()),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo, // لون الخلفية
      body: Center(
        child: Text(
          _visibleText,
          style: const TextStyle(
            fontSize: 30,
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
