import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:just_audio/just_audio.dart';
import '../../core/constants/app_colors.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int _selectedMinutes = 10;
  int _remainingSeconds = 10 * 60;
  Timer? _timer;
  bool _isRunning = false;
  final AudioPlayer _bellPlayer = AudioPlayer();

  final List<int> _presetTimes = [5, 10, 15, 20, 30, 60];

  void _startTimer() async {
    setState(() => _isRunning = true);
    
    // Play start bell
    try {
      await _bellPlayer.setUrl("https://actions.google.com/sounds/v1/alarms/beep_short.ogg");
      _bellPlayer.play();
    } catch (_) {}

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _stopTimer(isFinished: true);
      }
    });
  }

  void _pauseTimer() {
    setState(() => _isRunning = false);
    _timer?.cancel();
  }

  void _stopTimer({bool isFinished = false}) async {
    if (isFinished) {
      // Play end bell
      try {
        await _bellPlayer.setUrl("https://actions.google.com/sounds/v1/alarms/digital_watch_alarm_long.ogg");
        _bellPlayer.play();
      } catch (_) {}
    }

    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
    _timer?.cancel();
  }

  void _setTime(int minutes) {
    if (_isRunning) _pauseTimer();
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  String get _formattedTime {
    int m = _remainingSeconds ~/ 60;
    int s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Meditation Timer"),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        height: 280,
                        child: CircularProgressIndicator(
                          value: _remainingSeconds / (_selectedMinutes * 60),
                          strokeWidth: 12,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      Text(
                        _formattedTime,
                        style: GoogleFonts.outfit(
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                          color: AppColors.textMain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!_isRunning) ...[
                const Text(
                  "Select Duration",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: _presetTimes.map((time) {
                    final isSelected = time == _selectedMinutes;
                    return InkWell(
                      onTap: () => _setTime(time),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "\$time min",
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textMain,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (_isRunning || _remainingSeconds < _selectedMinutes * 60)
                    IconButton(
                      icon: const Icon(Icons.stop, size: 40, color: AppColors.error),
                      onPressed: _stopTimer,
                    ),
                  GestureDetector(
                    onTap: _isRunning ? _pauseTimer : _startTimer,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: AppColors.primary, blurRadius: 16, spreadRadius: -4),
                        ],
                      ),
                      child: Icon(
                        _isRunning ? Icons.pause : Icons.play_arrow,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
