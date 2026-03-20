import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/glass_card.dart';
import 'breathing_screen.dart';
import 'kaleidoscope_screen.dart';
import 'sound_library_screen.dart';
import 'harmonic_hearth_screen.dart';
import '../home/category_meditations_screen.dart';

class CalmScreen extends StatelessWidget {
  const CalmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    "Find Your Calm",
                    style: GoogleFonts.outfit(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.headlineLarge?.color,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Choose a therapy to reset your mind and find inner peace.",
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary, 
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  _buildCalmTile(
                    context,
                    "Breathing Therapy",
                    "Master your breath, master your life.",
                    Icons.air_rounded,
                    const Color(0xFF0D9488),
                    const Color(0xFFF0FDFA),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BreathingScreen())),
                  ),
                  const SizedBox(height: 20),
                  _buildCalmTile(
                    context,
                    "Visual Reset",
                    "Kaleidoscope therapy for an overactive mind.",
                    Icons.auto_awesome_mosaic_rounded,
                    const Color(0xFF7C3AED),
                    const Color(0xFFF5F3FF),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KaleidoscopeScreen())),
                  ),
                  const SizedBox(height: 20),
                  _buildCalmTile(
                    context,
                    "Guided Sessions",
                    "Personalized meditations for every mood.",
                    Icons.self_improvement_rounded,
                    const Color(0xFF059669),
                    const Color(0xFFECFDF5),
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CategoryMeditationsScreen(
                            category: "Stress Relief",
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildCalmTile(
                    context,
                    "Harmonic Hearth",
                    "Binaural waves for deep scientific relaxation.",
                    Icons.fireplace_rounded,
                    const Color(0xFFF97316),
                    const Color(0xFFFFF7ED),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HarmonicHearthScreen())),
                  ),
                  const SizedBox(height: 20),
                  _buildCalmTile(
                    context,
                    "Ambient Sounds",
                    "Create your own peaceful soundscapes.",
                    Icons.tune_rounded,
                    const Color(0xFFD97706),
                    const Color(0xFFFFFBEB),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SoundLibraryScreen())),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalmTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(32),
          boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary.withOpacity(0.7), 
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textSecondary.withOpacity(0.2), size: 16),
          ],
        ),
      ),
    );
  }
}
