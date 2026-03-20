import 'package:flutter/material.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'detox_provider.dart';
import 'detox_onboarding_screen.dart';
import 'detox_analytics_screen.dart';
import '../widgets/glass_card.dart';
import '../calm/breathing_screen.dart';
import '../calm/kaleidoscope_screen.dart';
import '../calm/sound_library_screen.dart';
import '../calm/harmonic_hearth_screen.dart';

import 'widgets/detox_widgets.dart';
import '../../data/models/detox_model.dart';
import '../../domain/entities/video_entity.dart';
import 'neural_reset_screen.dart';
import '../../core/services/smart_detox_engine.dart';
import 'ai_insight_screen.dart';
import 'challenge_screen.dart';
import 'scroll_score_screen.dart';
import 'shield_mode_screen.dart';
import '../auth/auth_provider.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../domain/usecases/meditation_usecases.dart';
import '../../domain/usecases/zenflow_usecases.dart';
import '../../core/utils/injection_container.dart' as di;
import '../player/audio_provider.dart';
import '../player/player_screen.dart';
import '../player/video_player_screen.dart';
import '../home/widgets/mood_tracker_widget.dart';
import '../home/widgets/daily_routine_widget.dart';
import '../home/widgets/quick_calm_widget.dart';
import '../widgets/glass_card.dart';
import '../zenflow/zenflow_feed_screen.dart';

class DetoxDashboardScreen extends StatefulWidget {
  const DetoxDashboardScreen({super.key});

  @override
  State<DetoxDashboardScreen> createState() => _DetoxDashboardScreenState();
}

class _DetoxDashboardScreenState extends State<DetoxDashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Future<List<MeditationEntity>> _dailyMeditations;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetoxProvider>().refreshRealTimeUsage();
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        context.read<DetoxProvider>().initialize(user.userId);
      }
    });

    _dailyMeditations = di.sl<MeditationUseCases>().getDailyMeditations();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: null, 
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded, color: AppColors.textMain),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetoxAnalyticsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.psychology_rounded, color: AppColors.textMain),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetoxAIInsightScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.detoxPrimary.withOpacity(0.05),
              ),
            ),
          ),
          Consumer<DetoxProvider>(
        builder: (context, detox, child) {
          final settings = detox.settings;
          final usage = detox.todayUsage;

          if (settings == null || !settings.isActive) {
            return _buildEmptyState(context);
          }

          final progress = detox.progress;
          final totalMinutes = usage?.totalScrollTime ?? 0;
          final energyLevel = (1.0 - progress).clamp(0.0, 1.0);

          return FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              onRefresh: () => detox.refreshRealTimeUsage(),
              color: AppColors.detoxPrimary,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 100, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreetingHeader(context),
                    const SizedBox(height: 24),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      gradient: LinearGradient(
                        colors: AppColors.detoxGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      child: _buildScrollSummaryContent(totalMinutes, settings.dailyLimitMinutes, progress),
                    ),
                    const SizedBox(height: 32),
                    _buildGlassSection("Wellness Vitals", _buildDigitalVitals(detox, usage)),
                    const SizedBox(height: 24),
                    _buildGlassSection("AI Wellness Insight", _buildLiveAIInsights(detox)),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionHeader("Mindful Reels"),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ZenFlowFeedScreen())),
                          child: Text("Explore All", style: GoogleFonts.outfit(color: AppColors.detoxPrimary, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildMindfulReelsSection(),
                    const SizedBox(height: 32),
                    _buildSectionHeader("Mindful Actions"),
                    const SizedBox(height: 16),
                    _buildResetToolsGrid(context),
                    const SizedBox(height: 32),
                    _buildGlassSection("Mental Energy Meter", _buildMentalEnergyMeter(energyLevel, progress)),
                    const SizedBox(height: 32),
                    _buildSectionHeader("Mood & Insights"),
                    const SizedBox(height: 16),
                    const GlassCard(padding: EdgeInsets.all(20), child: MoodTrackerWidget()),
                    const SizedBox(height: 32),
                    _buildSectionHeader("Daily Routine"),
                    const SizedBox(height: 16),
                    const GlassCard(padding: EdgeInsets.all(20), child: DailyRoutineWidget()),
                    const SizedBox(height: 24),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: _buildMentalStateInsightContent(detox, usage),
                    ),
                    const SizedBox(height: 32),
                    _buildGlassSection("Usage Analytics", Column(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ScrollScoreScreen())),
                          child: _buildScoreSmallCard(detox),
                        ),
                        const SizedBox(height: 16),
                        _buildTopAppsSection(usage),
                      ],
                    )),
                    const SizedBox(height: 32),
                    _buildSectionHeader("Settings & Goals"),
                    const SizedBox(height: 16),
                    _buildNotificationToggle(detox),
                    const SizedBox(height: 16),
                    _buildMeditationReminderCard(detox),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetoxChallengeScreen())),
                      child: _buildDetoxProgress(detox, usage),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ],
  ),
);
}

  Widget _buildGlassSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: content,
        ),
      ],
    );
  }

  Widget _buildGreetingHeader(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final hour = DateTime.now().hour;
    String greeting = "Good Evening";
    if (hour < 12) greeting = "Good Morning";
    else if (hour < 17) greeting = "Good Afternoon";

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: GoogleFonts.outfit(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
            Text(
              user?.name ?? "Guest",
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain, letterSpacing: -0.5),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.detoxPrimary.withOpacity(0.2), width: 2),
          ),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.detoxPrimary.withOpacity(0.1),
            backgroundImage: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty) 
                ? NetworkImage(user.photoUrl!) 
                : null,
            onBackgroundImageError: (exception, stackTrace) {
              // Silently handle image load errors
            },
            child: (user?.photoUrl == null || user!.photoUrl!.isEmpty) 
                ? const Icon(Icons.person_rounded, color: AppColors.detoxPrimary) 
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildMindfulReelsSection() {
    return FutureBuilder<List<VideoEntity>>(
      future: di.sl<ZenFlowUseCases>().getVideos(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()));
        }
        final videos = snapshot.data!.take(5).toList();
        return SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ZenFlowFeedScreen())),
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white.withOpacity(0.05),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          video.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.detoxPrimary.withOpacity(0.1),
                              child: const Icon(Icons.movie_filter_rounded, color: AppColors.detoxPrimary, size: 40),
                            );
                          },
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.7)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 12,
                        right: 12,
                        child: Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Center(child: Icon(Icons.play_circle_outline, color: Colors.white, size: 32)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openMeditation(MeditationEntity meditation) {
    if (meditation.videoUrl != null && meditation.videoUrl!.isNotEmpty) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(meditation: meditation)));
    } else {
      context.read<AudioProvider>().playMeditation(meditation);
      Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen()));
    }
  }

  Widget _buildScoreSmallCard(DetoxProvider detox) {
    return DetoxCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.detoxAccent.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.speed_rounded, color: AppColors.detoxAccent, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Focus Score", style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                Text("${detox.focusScore} - ${detox.focusLabel}", style: GoogleFonts.outfit(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textSecondary, size: 14),
        ],
      ),
    );
  }

  Widget _buildScrollSummaryContent(int totalMinutes, int limit, double progress) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Scroll Time",
                style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    const Icon(Icons.timer_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      "Daily Limit",
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "${totalMinutes ~/ 60}h ${totalMinutes % 60}m",
            style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -1),
          ),
          const SizedBox(height: 32),
          DetoxProgressBar(
            progress: progress,
            currentMinutes: totalMinutes,
            limitMinutes: limit,
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetoxAnalyticsScreen())),
              icon: const Icon(Icons.analytics_rounded, color: Colors.white, size: 16),
              label: Text(
                "View Full Report",
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      );
  }

  Widget _buildMentalEnergyMeter(double energyLevel, double scrollProgress) {
    return Column(
        children: [
          MentalEnergyGauge(energy: energyLevel),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.detoxWarning, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Reels consumed ${(scrollProgress * 100).toInt()}% of your focus today",
                  style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => _navigateToRecommendedDetox(context, SmartDetoxEngine.getDetoxScreenRoute(SmartDetoxEngine.classifyState(
              sessionMinutes: 0, // Placeholder as we don't have per-app session here
              openFrequency: 0,
              timeOfDay: DateTime.now(),
              totalDailyMinutes: (energyLevel * 60).toInt(), // Approximation
            ))),
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.detoxPrimary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  "Recover Energy",
                  style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      );
  }

  void _navigateToRecommendedDetox(BuildContext context, String route) {
    Widget target;
    if (route == '/kaleidoscope') target = const KaleidoscopeScreen();
    else if (route == '/breathing') target = const BreathingScreen();
    else if (route == '/sound-mixer') target = const SoundLibraryScreen();
    else target = const NeuralResetScreen();
    
    Navigator.push(context, MaterialPageRoute(builder: (_) => target));
  }

  Widget _buildResetToolsGrid(BuildContext context) {
    final tools = [
      {'title': 'Harmonic Hearth', 'icon': Icons.spa_rounded, 'color': const Color(0xFF4CAF50), 'screen':  const HarmonicHearthScreen()},
      {'title': 'Breathing', 'icon': Icons.air_rounded, 'color': const Color(0xFF2196F3), 'screen':  const BreathingScreen()},
      {'title': 'Kaleidoscope', 'icon': Icons.auto_awesome_mosaic_rounded, 'color': const Color(0xFF9C27B0), 'screen':  const KaleidoscopeScreen()},
      {'title': 'Sound Mixer', 'icon': Icons.waves_rounded, 'color': const Color(0xFFFF5722), 'screen':  const SoundLibraryScreen()},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => tool['screen'] as Widget)),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.premiumShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(tool['icon'] as IconData, color: tool['color'] as Color, size: 28),
                Text(
                  tool['title'] as String,
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textMain),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetoxProgress(DetoxProvider detox, AppUsageRecord? usage) {
    return DetoxCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Detox Streak",
                  style: GoogleFonts.outfit(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  "${detox.streakDays} days",
                  style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.detoxAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.emoji_events_rounded, color: AppColors.detoxAccent, size: 20),
                const SizedBox(width: 8),
                Text(
                  _getStreakLevel(detox.streakDays),
                  style: GoogleFonts.outfit(color: AppColors.detoxAccent, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStreakLevel(int days) {
    if (days >= 30) return "Zen Master";
    if (days >= 14) return "Mindful Sage";
    if (days >= 7) return "Focus Warrior";
    if (days >= 3) return "Consistent";
    return "Starting Bright";
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.detoxPrimary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 80, color: AppColors.detoxPrimary),
            ),
            const SizedBox(height: 32),
            Text(
              "Reclaim Your Focus",
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
            ),
            const SizedBox(height: 16),
            Text(
              "Stop mindlessly scrolling and protect your peace. Our AI-driven Digital Detox helps you build better habits.",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 48),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetoxOnboardingScreen())),
              child: Container(
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.detoxPrimary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: AppColors.detoxPrimary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                ),
                child: Center(
                  child: Text(
                    "Enable Detox Modes",
                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 22, 
          fontWeight: FontWeight.bold, 
          color: AppColors.textMain.withOpacity(0.9), 
          letterSpacing: -0.5
        ),
      ),
    );
  }
  Widget _buildNotificationToggle(DetoxProvider detox) {
    final enabled = detox.settings?.notificationsEnabled ?? true;
    return DetoxCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.detoxPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              enabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
              color: AppColors.detoxPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Usage Alerts",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textMain),
                ),
                Text(
                  enabled ? "Alerts enabled" : "Alerts disabled",
                  style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            activeColor: AppColors.detoxAccent,
            onChanged: (val) => detox.toggleNotifications(val),
          ),
        ],
      ),
    );
  }
  Widget _buildMeditationReminderCard(DetoxProvider detox) {
    final meditationTime = detox.settings?.meditationTime;
    final bool hasReminder = meditationTime != null && meditationTime.isNotEmpty;

    return DetoxCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.self_improvement_rounded, color: Color(0xFF7C3AED), size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Meditation Reminder", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textMain)),
                    Text(hasReminder ? "Daily at $meditationTime" : "Not set", style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: hasReminder
                        ? TimeOfDay(hour: int.tryParse(meditationTime.split(':')[0]) ?? 8, minute: int.tryParse(meditationTime.split(':')[1]) ?? 0)
                        : const TimeOfDay(hour: 8, minute: 0),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFF7C3AED), surface: Color(0xFF1E293B), onSurface: Colors.white)),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    final timeStr = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
                    detox.setMeditationTime(timeStr);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF7C3AED).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(hasReminder ? "Change" : "Set Time", style: GoogleFonts.outfit(color: const Color(0xFF7C3AED), fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
          if (hasReminder) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => detox.setMeditationTime(null),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.cancel_outlined, color: Colors.red.withOpacity(0.6), size: 14),
                  const SizedBox(width: 4),
                  Text("Remove Reminder", style: GoogleFonts.outfit(color: Colors.red.withOpacity(0.6), fontSize: 12)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMentalStateInsightContent(DetoxProvider detox, AppUsageRecord? usage) {
    final state = detox.currentState;
    String recommendation = SmartDetoxEngine.getRecommendedActivity(state);
    String reason = SmartDetoxEngine.getStateExplanation(
      state,
      openFrequency: usage?.totalOpens,
      totalDailyMinutes: usage?.totalScrollTime,
      hour: DateTime.now().hour,
    );
    
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_alt_rounded, color: AppColors.detoxAccent, size: 24),
              const SizedBox(width: 12),
              Text(
                "Current Mental State",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textMain),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "Our AI detected a state of ${_formatStateName(state)} due to $reason Focus on a $recommendation to restore your mental clarity.",
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14, height: 1.5),
          ),
        ],
      );
  }

  Widget _buildPermissionWarning(BuildContext context, DetoxProvider detox) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Usage Access Missing",
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red.shade900),
                    ),
                    Text(
                      "We can't track your scroll time without permission.",
                      style: GoogleFonts.outfit(fontSize: 13, color: Colors.red.shade800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetoxOnboardingScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text("Fix Permission"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalVitals(DetoxProvider detox, AppUsageRecord? usage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildVitalItem(
                "Screen Time",
                "${usage?.totalScreenTime ?? 0}m",
                Icons.phonelink_setup_rounded,
                Colors.indigo,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildVitalItem(
                "App Opens",
                "${usage?.totalOpens ?? 0}",
                Icons.touch_app_rounded,
                Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildVitalItem(
          "Inferred Sleep Window",
          usage?.sleepWindow ?? "Analyzing...",
          Icons.bedtime_rounded,
          Colors.indigo,
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildVitalItem(String label, String value, IconData icon, Color color, {bool isFullWidth = false}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 12),
        Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
        Text(label, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildTopAppsSection(AppUsageRecord? usage) {
    if (usage == null || usage.appUsageMinutes.isEmpty) return const SizedBox.shrink();

    final sortedApps = usage.appUsageMinutes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final displayApps = sortedApps.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Top Apps Today"),
        const SizedBox(height: 16),
        ...displayApps.map((entry) {
          final percentage = usage.totalScrollTime > 0 ? entry.value / usage.totalScrollTime : 0.0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: AppColors.premiumShadow),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.detoxPrimary.withOpacity(0.1), shape: BoxShape.circle),
                  child: Text(entry.key.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.detoxPrimary)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.key, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textMain)),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: Colors.grey.shade100,
                        color: AppColors.detoxPrimary,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text("${entry.value}m", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textMain)),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildLiveAIInsights(DetoxProvider detox) {
    final insight = detox.latestInsight;
    final isAnalyzing = detox.isAnalyzing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (insight != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: isAnalyzing ? null : () => detox.runAIAnalysis(),
              icon: isAnalyzing 
                ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.detoxPrimary))
                : const Icon(Icons.refresh_rounded, size: 14),
              label: Text(isAnalyzing ? "Analyzing..." : "Refresh", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        const SizedBox(height: 16),
        if (insight == null)
          DetoxCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.detoxPrimary, size: 40),
                const SizedBox(height: 16),
                Text(
                  "Get Your Live Wellness Report",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain),
                ),
                const SizedBox(height: 8),
                Text(
                  "Gemini will analyze your behavior patterns to predict stress and sleep quality.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isAnalyzing ? null : () => detox.runAIAnalysis(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.detoxPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: isAnalyzing 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Analyze Now"),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              _buildInsightSummaryCard(insight),
              const SizedBox(height: 16),
              if (insight['suggestions'] != null && (insight['suggestions'] as List).isNotEmpty)
                _buildInsightSuggestion(insight['suggestions'][0]),
            ],
          ),
      ],
    );
  }

  Widget _buildInsightSummaryCard(Map<String, dynamic> insight) {
    final sleep = insight['sleepPrediction'] ?? {};
    final wellbeing = insight['digitalWellbeing'] ?? {};
    
    return DetoxCard(
      padding: const EdgeInsets.all(20),
      gradientColors: AppColors.detoxGradient,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Overall Wellbeing", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12)),
                  Text(wellbeing['label'] ?? "Analyzing", style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                child: Text("${wellbeing['overallScore'] ?? 0}", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallInsightItem(Icons.bedtime_rounded, "Sleep Qual.", sleep['sleepQualityLabel'] ?? "N/A"),
              _buildSmallInsightItem(Icons.psychology_rounded, "Stress", insight['stressLabel'] ?? "N/A"),
              _buildSmallInsightItem(Icons.trending_up_rounded, "Trend", insight['weeklyTrend'] ?? "Stable"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallInsightItem(IconData icon, String label, String val) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.outfit(color: Colors.white60, fontSize: 10)),
        Text(val, style: GoogleFonts.outfit(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInsightSuggestion(dynamic suggestion) {
    return DetoxCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: AppColors.detoxAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              suggestion['description'] ?? "",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textSecondary, size: 12),
        ],
      ),
    );
  }

  String _formatStateName(MentalState state) {
    switch (state) {
      case MentalState.boredom: return "Loop Seeking (Boredom)";
      case MentalState.dopamineOverload: return "Dopamine Overload";
      case MentalState.mentalFatigue: return "Mental Fatigue";
      case MentalState.stress: return "Stress/Late-night Fatigue";
      default: return "Stable and Alert";
    }
  }
}
