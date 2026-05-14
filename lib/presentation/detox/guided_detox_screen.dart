import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../../core/constants/app_colors.dart';
import '../calm/kaleidoscope_screen.dart';
import '../calm/harmonic_hearth_screen.dart';
import 'eye_movement_screen.dart';
import 'body_scan_screen.dart';
import 'wim_hof_breathing_screen.dart';

class GuidedDetoxScreen extends StatefulWidget {
  const GuidedDetoxScreen({super.key});

  @override
  State<GuidedDetoxScreen> createState() => _GuidedDetoxScreenState();
}

class _GuidedDetoxScreenState extends State<GuidedDetoxScreen> with TickerProviderStateMixin {
  late AnimationController _vibrateController;
  late AnimationController _swipeController;
  Offset _dragPosition = Offset.zero;
  bool _isDragging = false;
  bool _showGuide = false;

  @override
  void initState() {
    super.initState();
    _vibrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _vibrateController.dispose();
    _swipeController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragPosition += details.delta;
      _isDragging = true;
    });

    // Subtle haptic as you move
    if (_dragPosition.distance % 20 < 2) {
      HapticFeedback.selectionClick();
    }
  }

  void _onPanEnd(DragEndDetails details) {
    final threshold = 100.0;
    if (_dragPosition.dy < -threshold) {
      _navigate(const EyeMovementScreen());
    } else if (_dragPosition.dy > threshold) {
      _navigate(const BodyScanScreen());
    } else if (_dragPosition.dx < -threshold) {
      _navigate(const WimHofBreathingScreen());
    } else if (_dragPosition.dx > threshold) {
      _navigate(const KaleidoscopeScreen());
    }

    setState(() {
      _dragPosition = Offset.zero;
      _isDragging = false;
    });
  }

  void _navigate(Widget screen) {
    HapticFeedback.mediumImpact();
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Theme.of(context).iconTheme.color),
        actions: [
          IconButton(
            icon: Icon(_showGuide ? Icons.close_rounded : Icons.info_outline_rounded, 
                      color: AppColors.detoxPrimary),
            onPressed: () => setState(() => _showGuide = !_showGuide),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          _buildBackground(),
          if (_showGuide) _buildGuideOverlay() else _buildInteractiveMenu(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [
            AppColors.detoxPrimary.withValues(alpha: 0.05),
            Theme.of(context).scaffoldBackgroundColor,
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveMenu() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Swipe to Choose",
            style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary, letterSpacing: 2),
          ),
          const SizedBox(height: 60),
          GestureDetector(
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            onTap: () => _navigate(const HarmonicHearthScreen()),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Directional Glow & Arrows
                _buildDirectionalGlow(Alignment.topCenter, _dragPosition.dy < -60),
                _buildDirectionalGlow(Alignment.bottomCenter, _dragPosition.dy > 60),
                _buildDirectionalGlow(Alignment.centerLeft, _dragPosition.dx < -60),
                _buildDirectionalGlow(Alignment.centerRight, _dragPosition.dx > 60),

                // Directional Labels
                _buildLabel("EYE TRACKING", alignment: Alignment.topCenter, offset: const Offset(0, -140)),
                _buildLabel("BODY SCAN", alignment: Alignment.bottomCenter, offset: const Offset(0, 140)),
                _buildLabel("WIM HOF", alignment: Alignment.centerLeft, offset: const Offset(-140, 0)),
                _buildLabel("VISUAL RESET", alignment: Alignment.centerRight, offset: const Offset(140, 0)),

                // Connecting Lines
                _buildConnectingLines(),

                // The Central Core
                Transform.scale(
                  scale: _isDragging ? 1.1 : 1.0,
                  child: Transform.translate(
                    offset: _dragPosition * 0.4, // Magnet effect: resist full drag
                    child: _buildCoreButton(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 60),
          Text(
            "UP • DOWN • LEFT • RIGHT • CLICK",
            style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary.withValues(alpha: 0.5), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionalGlow(Alignment alignment, bool isActive) {
    return Align(
      alignment: alignment,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isActive ? 1.0 : 0.0,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.detoxPrimary.withValues(alpha: 0.2),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Icon(
            alignment == Alignment.topCenter ? Icons.keyboard_arrow_up_rounded :
            alignment == Alignment.bottomCenter ? Icons.keyboard_arrow_down_rounded :
            alignment == Alignment.centerLeft ? Icons.keyboard_arrow_left_rounded :
            Icons.keyboard_arrow_right_rounded,
            color: AppColors.detoxPrimary,
            size: 40,
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {required Alignment alignment, required Offset offset}) {
    return Transform.translate(
      offset: offset,
      child: Text(
        text,
        style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary.withValues(alpha: 0.4)),
      ),
    );
  }

  Widget _buildConnectingLines() {
    return Opacity(
      opacity: 0.1,
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.detoxPrimary, width: 2),
        ),
      ),
    );
  }

  Widget _buildCoreButton() {
    return AnimatedBuilder(
      animation: _vibrateController,
      builder: (context, child) {
        final vibrate = math.sin(_vibrateController.value * math.pi * 2) * 2;
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: AppColors.detoxPrimary.withValues(alpha: _isDragging ? 0.4 : 0.2),
                blurRadius: _isDragging ? 40 : 20,
                spreadRadius: _isDragging ? 5 : 0,
              ),
            ],
            border: Border.all(color: AppColors.detoxPrimary.withValues(alpha: 0.3), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, vibrate),
                child: const Icon(Icons.center_focus_strong_rounded, color: AppColors.detoxPrimary, size: 40),
              ),
              const SizedBox(height: 8),
              Text(
                "HEART",
                style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGuideOverlay() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideHeader(),
            const SizedBox(height: 32),
            _buildStep(1, "Eye Movement", "Swipe UP. Helps desensitize stress response by following horizontal movement."),
            _buildStep(2, "Body Scan", "Swipe DOWN. Reconnects your mind with physical sensations to ground yourself."),
            _buildStep(3, "Wim Hof Breathing", "Swipe LEFT. Oxygenates the blood and resets the autonomic nervous system."),
            _buildStep(4, "Visual Reset", "Swipe RIGHT. Uses fractals and patterns to break addictive scroll loops."),
            _buildStep(5, "Heart Focus", "Center CLICK. Synchronizes cardiac coherence for deep emotional calm."),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("DETOX GUIDE", style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary, letterSpacing: 2)),
        const SizedBox(height: 8),
        Text("Interactive Protocols", style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStep(int num, String title, String desc) {
    IconData icon;
    switch(num) {
      case 1: icon = Icons.visibility_rounded; break;
      case 2: icon = Icons.accessibility_new_rounded; break;
      case 3: icon = Icons.air_rounded; break;
      case 4: icon = Icons.auto_awesome_mosaic_rounded; break;
      case 5: icon = Icons.favorite_rounded; break;
      default: icon = Icons.check_circle_rounded;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.detoxPrimary.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.detoxPrimary, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(desc, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
          ])),
        ],
      ),
    );
  }
}
