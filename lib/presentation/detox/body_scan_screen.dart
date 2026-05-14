import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class BodyScanScreen extends StatefulWidget {
  const BodyScanScreen({super.key});

  @override
  State<BodyScanScreen> createState() => _BodyScanScreenState();
}

class _BodyScanScreenState extends State<BodyScanScreen> {
  int _activeStep = -1;

  final List<Map<String, String>> _steps = [
    {"title": "Lower Limbs", "desc": "Wiggle your toes. Feel the soles of your feet connecting with the ground. Release all weight."},
    {"title": "Core & Breath", "desc": "Expand your belly with every inhale. Notice the rise and fall without trying to control it."},
    {"title": "Upper Body", "desc": "Drop your shoulders away from your ears. Let your arms rest heavily at your sides."},
    {"title": "Face & Jaw", "desc": "Unclench your jaw. Soften the space between your eyebrows. Let your face be neutral."},
    {"title": "Whole Body", "desc": "Visualize a wave of calm light sinking from your head to your toes. You are completely present."},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text("Body Scan", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
              background: Container(
                color: AppColors.detoxPrimary.withValues(alpha: 0.05),
                child: const Center(child: Icon(Icons.accessibility_new_rounded, size: 60, color: AppColors.detoxPrimary)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Text(
                "Progressive Anchoring",
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.detoxPrimary, letterSpacing: 1),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildStepCard(index),
                childCount: _steps.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildStepCard(int index) {
    final step = _steps[index];
    final isActive = _activeStep == index;

    return GestureDetector(
      onTap: () => setState(() => _activeStep = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isActive ? AppColors.detoxPrimary.withValues(alpha: 0.05) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive ? AppColors.detoxPrimary.withValues(alpha: 0.3) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: AppColors.premiumShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isActive ? AppColors.detoxPrimary : AppColors.detoxPrimary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  "${index + 1}",
                  style: GoogleFonts.outfit(
                    color: isActive ? Colors.white : AppColors.detoxPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step['title']!,
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 8),
                    Text(
                      step['desc']!,
                      style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
