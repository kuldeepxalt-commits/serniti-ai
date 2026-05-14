import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/audio_voiceover_service.dart';
import '../../core/utils/injection_container.dart' as di;
import '../widgets/glass_card.dart';

enum BreathingType { box, fourSevenEight, calm, focus }

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<double> _pulseAnimation;
  
  BreathingType _type = BreathingType.box;
  String _status = "Inhale";
  int _counter = 4;
  Timer? _timer;
  int _sessionId = 0;
  final _voiceService = di.sl<AudioVoiceoverService>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _sizeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _startBreathing();
  }

  void _startBreathing() async {
    _timer?.cancel();
    _controller.reset();
    _sessionId++; // Increment session ID to invalidate old loops
    int currentSession = _sessionId;

    // Preparation Phase (matches intro script)
    setState(() {
      _status = "Prepare";
      _counter = 10;
    });
    
    _voiceService.playVoiceCue('intro');
    
    for (int i = 10; i > 0; i--) {
      if (!mounted || _sessionId != currentSession) return;
      setState(() => _counter = i);
      await Future.delayed(const Duration(seconds: 1));
    }

    if (!mounted || _sessionId != currentSession) return;

    switch (_type) {
      case BreathingType.box:
        _runBoxBreathing(currentSession);
        break;
      case BreathingType.fourSevenEight:
        _run478Breathing(currentSession);
        break;
      case BreathingType.calm:
        _runCalmBreathing(currentSession);
        break;
      case BreathingType.focus:
        _runFocusBreathing(currentSession);
        break;
    }
  }

  void _runBoxBreathing(int sessionId) async {
    while (mounted && _sessionId == sessionId) {
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Inhale"; _counter = 4; });
      _voiceService.playVoiceCue('box_inhale');
      _controller.animateTo(1.0, duration: const Duration(seconds: 4));
      await _wait(4, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Hold"; _counter = 4; });
      _voiceService.playVoiceCue('box_hold_1');
      await _wait(4, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Exhale"; _counter = 4; });
      _voiceService.playVoiceCue('box_exhale');
      _controller.animateTo(0.5, duration: const Duration(seconds: 4));
      await _wait(4, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Hold"; _counter = 4; });
      _voiceService.playVoiceCue('box_hold_2');
      await _wait(4, sessionId);
    }
  }

  void _run478Breathing(int sessionId) async {
    while (mounted && _sessionId == sessionId) {
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Inhale"; _counter = 4; });
      _voiceService.playVoiceCue('478_inhale');
      _controller.animateTo(1.0, duration: const Duration(seconds: 4));
      await _wait(4, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Hold"; _counter = 7; });
      _voiceService.playVoiceCue('478_hold');
      await _wait(7, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Exhale"; _counter = 8; });
      _voiceService.playVoiceCue('478_exhale');
      _controller.animateTo(0.5, duration: const Duration(seconds: 8));
      await _wait(8, sessionId);
    }
  }

  void _runCalmBreathing(int sessionId) async {
     while (mounted && _sessionId == sessionId) {
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Inhale"; _counter = 5; });
      _voiceService.playVoiceCue('calm_inhale');
      _controller.animateTo(1.0, duration: const Duration(seconds: 5));
      await _wait(5, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Exhale"; _counter = 6; });
      _voiceService.playVoiceCue('calm_exhale');
      _controller.animateTo(0.5, duration: const Duration(seconds: 6));
      await _wait(6, sessionId);
    }
  }

  void _runFocusBreathing(int sessionId) async {
     while (mounted && _sessionId == sessionId) {
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Inhale"; _counter = 4; });
      _voiceService.playVoiceCue('focus_inhale');
      _controller.animateTo(1.0, duration: const Duration(seconds: 4));
      await _wait(4, sessionId);
      
      if (!mounted || _sessionId != sessionId) return;
      setState(() { _status = "Exhale"; _counter = 2; });
      _voiceService.playVoiceCue('focus_exhale');
      _controller.animateTo(0.5, duration: const Duration(seconds: 2));
      await _wait(2, sessionId);
    }
  }

  Future<void> _wait(int seconds, int sessionId) async {
    for (int i = 1; i <= seconds; i++) {
      if (!mounted || _sessionId != sessionId) return;
      setState(() => _counter = i);
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _voiceService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withValues(alpha: 0.1),
              Theme.of(context).primaryColor.withValues(alpha: 0.05),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const Spacer(),
              _buildBreathingCircle(),
              const Spacer(),
              _buildTypeSelector(),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
            ),
          ),
          Text(
            "Breathing",
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(width: 48), // Balancing
        ],
      ),
    );
  }

  Widget _buildBreathingCircle() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer decorative ring
            Container(
              width: 300 * _sizeAnimation.value,
              height: 300 * _sizeAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
            ),
            // Middle ring
            Container(
              width: 280 * _sizeAnimation.value,
              height: 280 * _sizeAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
              ),
            ),
            // Main breathing circle
            Container(
              width: 240 * _sizeAnimation.value,
              height: 240 * _sizeAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    Theme.of(context).primaryColor.withValues(alpha: 0.3),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _status,
                        style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.headlineMedium?.color,
                        ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "$_counter",
                        style: GoogleFonts.outfit(
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          color: Theme.of(context).textTheme.headlineLarge?.color,
                        ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTypeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _typeButton("Box", BreathingType.box),
              _typeButton("4-7-8", BreathingType.fourSevenEight),
              _typeButton("Calm", BreathingType.calm),
              _typeButton("Focus", BreathingType.focus),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String label, BreathingType type) {
    bool isSelected = _type == type;
    return GestureDetector(
      onTap: () {
        setState(() => _type = type);
        _startBreathing();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
