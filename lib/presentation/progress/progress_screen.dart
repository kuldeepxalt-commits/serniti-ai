import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/progress_entity.dart';
import '../../domain/usecases/progress_usecases.dart';
import '../../core/utils/injection_container.dart' as di;
import '../auth/auth_provider.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String? _selectedMood;
  late Future<ProgressEntity> _progress;

  final List<Map<String, String>> _moods = [
    {"label": "Happy", "emoji": "😊"},
    {"label": "Calm", "emoji": "😌"},
    {"label": "Stressed", "emoji": "😫"},
    {"label": "Anxious", "emoji": "😰"},
  ];

  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthProvider>().currentUser?.userId ?? "";
    _progress = di.sl<ProgressUseCases>().getUserProgress(userId);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().currentUser?.userId ?? "";

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final userId = context.read<AuthProvider>().currentUser?.userId ?? "";
            setState(() {
              _progress = di.sl<ProgressUseCases>().getUserProgress(userId);
            });
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Your Journey",
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Every breath counts. You are doing great.",
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 32),
                FutureBuilder<ProgressEntity>(
                  future: _progress,
                  builder: (context, snapshot) {
                    final data = snapshot.data;
                    final isLoading = snapshot.connectionState == ConnectionState.waiting;
                  
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildModernStatCard(
                              "Sessions",
                              isLoading ? "..." : "${data?.totalSessions ?? 0}",
                              Icons.spa,
                              const [Color(0xFF6DAEA0), Color(0xFF4A7C6B)],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildModernStatCard(
                              "Minutes",
                              isLoading ? "..." : "${data?.totalMinutes ?? 0}",
                              Icons.timer_outlined,
                              const [Color(0xFF8BA9C7), Color(0xFF5B7A99)],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildModernStatCard(
                        "Current Streak",
                        isLoading ? "..." : "${data?.streakDays ?? 0} Days",
                        Icons.local_fire_department,
                        const [Color(0xFFFF9A8B), Color(0xFFFF6A88)],
                        isWide: true,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 48),
              _buildModernMoodTracker(userId),
              const SizedBox(height: 48),
              _buildInspirationalCard(),
                ],
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildModernStatCard(String title, String value, IconData icon, List<Color> colors, {bool isWide = false}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors[0].withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernMoodTracker(String userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "How do you feel?",
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textMain,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _moods.map((mood) {
            final isSelected = _selectedMood == mood["label"];
            return GestureDetector(
              onTap: () async {
                setState(() => _selectedMood = mood["label"]);
                if (userId.isNotEmpty) {
                  await di.sl<ProgressUseCases>().logMood(userId, mood["label"]!);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Mood '${mood['label']}' saved. Keep manifesting peace."),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                }
              },
              child: Column(
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        mood["emoji"]!,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    mood["label"]!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textMain,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInspirationalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wb_sunny_outlined, color: Colors.orangeAccent),
          const SizedBox(height: 16),
          Text(
            "\"Peace is not the absence of storm, but the calm within it.\"",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: AppColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
