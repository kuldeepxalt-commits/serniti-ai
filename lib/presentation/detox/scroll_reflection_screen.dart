import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/detox_widgets.dart';
import 'detox_provider.dart';

class ScrollReflectionScreen extends StatelessWidget {
  const ScrollReflectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DetoxProvider>(
      builder: (context, detox, child) {
        final usage = detox.todayUsage;
        final totalMinutes = usage?.totalScrollTime ?? 0;
        final totalOpens = usage?.totalOpens ?? 0;
        
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Mindful Reflection",
                    style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.headlineLarge?.color),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "You've taken a step back. How do you feel?",
                    style: GoogleFonts.outfit(fontSize: 18, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 32),
                  DetoxCard(
                    child: Column(
                      children: [
                        _buildStatRow("Today's scroll time", "$totalMinutes mins"),
                        const Divider(height: 32),
                        _buildStatRow("App openings", "$totalOpens times"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  DetoxCard(
                    gradientColors: [Theme.of(context).primaryColor.withValues(alpha: 0.05), Theme.of(context).primaryColor.withValues(alpha: 0.02)],
                    child: Row(
                      children: [
                        const Icon(Icons.insights_rounded, color: Color(0xFFF39C12), size: 32),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Mindful Insight",
                                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF8A6D3B), fontSize: 18),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Breaking a scroll loop reduces dopamine fatigue and improves your focus for the next 2 hours.",
                                style: GoogleFonts.outfit(color: const Color(0xFFA68B5E), fontSize: 16, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.detoxPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text("Return home", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
        Text(value, style: GoogleFonts.outfit(color: AppColors.textMain, fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
