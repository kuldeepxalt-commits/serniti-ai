import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../../core/constants/app_colors.dart';
import 'widgets/breathing_circle.dart';
import 'scroll_reflection_screen.dart';

class NeuralResetScreen extends StatefulWidget {
  const NeuralResetScreen({super.key});

  @override
  State<NeuralResetScreen> createState() => _NeuralResetScreenState();
}

class _NeuralResetScreenState extends State<NeuralResetScreen> {
  int _secondsRemaining = 40;
  Timer? _timer;
  bool _isBreatheIn = true;
  Timer? _breatheTimer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _startBreatheCycle();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _breatheTimer?.cancel();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ScrollReflectionScreen()));
      }
    });
  }

  void _startBreatheCycle() {
    _breatheTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      setState(() => _isBreatheIn = !_isBreatheIn);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breatheTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMain),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    "00:${_secondsRemaining.toString().padLeft(2, '0')}",
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const BreathingCircle(size: 200, duration: Duration(seconds: 4)),
            const SizedBox(height: 64),
            Text(
              _isBreatheIn ? "Breathe in" : "Breathe out",
              style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textMain),
            ),
            const SizedBox(height: 16),
            Text(
              _isBreatheIn ? "Take a slow breath in..." : "Release the tension.",
              style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 18),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
