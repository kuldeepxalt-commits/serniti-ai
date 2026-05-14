import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/detox_widgets.dart';

class DetoxChallengeScreen extends StatelessWidget {
  const DetoxChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Detox Challenges", style: GoogleFonts.outfit(color: AppColors.textMain, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildChallengeCard(
              "7 Day No Reels",
              "Level 1: Focus Foundation",
              "Day 3 of 7",
              0.42,
              Icons.stars_rounded,
            ),
            const SizedBox(height: 20),
            _buildChallengeCard(
              "Morning Mindful",
              "No social media before 10 AM",
              "Completed today",
              1.0,
              Icons.wb_sunny_rounded,
            ),
            const SizedBox(height: 20),
            _buildChallengeCard(
              "Night Owl Rest",
              "No scrolling after 10 PM",
              "Day 5 of 5",
              0.85,
              Icons.nightlight_round,
            ),
            const SizedBox(height: 32),
            _buildBadgeSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeCard(String title, String subtitle, String progressText, double percent, IconData icon) {
    return DetoxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.detoxPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: AppColors.detoxPrimary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textMain)),
                    Text(subtitle, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Progress", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              Text(progressText, style: GoogleFonts.outfit(color: AppColors.detoxPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              backgroundColor: AppColors.detoxPrimary.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation<Color>(percent >= 1.0 ? AppColors.detoxAccent : AppColors.detoxPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Your Badges", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBadge("Mindful", Icons.psychology_rounded, true),
            _buildBadge("Zen", Icons.self_improvement_rounded, true),
            _buildBadge("Focus", Icons.center_focus_strong_rounded, false),
            _buildBadge("Master", Icons.workspace_premium_rounded, false),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(String label, IconData icon, bool unlocked) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: unlocked ? AppColors.detoxAccent.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
          ),
          child: Icon(icon, color: unlocked ? AppColors.detoxAccent : Colors.grey, size: 32),
        ),
        const SizedBox(height: 8),
        Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: unlocked ? AppColors.textMain : Colors.grey)),
      ],
    );
  }
}
