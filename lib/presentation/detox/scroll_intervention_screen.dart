import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/detox_widgets.dart';
import '../../core/services/smart_detox_engine.dart';
import 'detox_provider.dart';
import '../calm/breathing_screen.dart';
import '../calm/kaleidoscope_screen.dart';
import '../calm/sound_library_screen.dart';
import 'neural_reset_screen.dart';
import '../../data/models/detox_model.dart';

class ScrollInterventionScreen extends StatelessWidget {
  final int scrollingMinutes;

  const ScrollInterventionScreen({super.key, this.scrollingMinutes = 22});

  @override
  Widget build(BuildContext context) {
    return Consumer<DetoxProvider>(
      builder: (context, detox, child) {
        final state = detox.currentState;
        final recommendation = SmartDetoxEngine.getRecommendedActivity(state);
        
        return Scaffold(
          backgroundColor: Colors.black.withValues(alpha: 0.85),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DetoxCard(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: _getStatusColor(state).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_getStatusIcon(state), color: _getStatusColor(state), size: 40),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          _getStatusTitle(state),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "You've been scrolling for $scrollingMinutes minutes. We recommend a $recommendation.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 18),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () => _navigateToDetox(context, state),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.detoxPrimary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text("Start $recommendation", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            "Continue Scrolling",
                            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(MentalState state) {
    switch (state) {
      case MentalState.stress: return AppColors.detoxDanger;
      case MentalState.dopamineOverload: return AppColors.detoxWarning;
      case MentalState.boredom: return AppColors.detoxAccent;
      default: return AppColors.detoxPrimary;
    }
  }

  IconData _getStatusIcon(MentalState state) {
    switch (state) {
      case MentalState.stress: return Icons.warning_amber_rounded;
      case MentalState.dopamineOverload: return Icons.bolt_rounded;
      case MentalState.boredom: return Icons.loop_rounded;
      default: return Icons.info_outline_rounded;
    }
  }

  String _getStatusTitle(MentalState state) {
    switch (state) {
      case MentalState.stress: return "Time to Unwind";
      case MentalState.dopamineOverload: return "Reset Your Focus";
      case MentalState.boredom: return "Break the Cycle";
      default: return "Mindful Moment";
    }
  }

  void _navigateToDetox(BuildContext context, MentalState state) {
    Widget target;
    switch (state) {
      case MentalState.boredom:
        target = const KaleidoscopeScreen();
        break;
      case MentalState.dopamineOverload:
        target = const NeuralResetScreen();
        break;
      case MentalState.mentalFatigue:
        target = const BreathingScreen();
        break;
      case MentalState.stress:
        target = const SoundLibraryScreen();
        break;
      default:
        target = const NeuralResetScreen();
    }
    
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => target));
  }
}
