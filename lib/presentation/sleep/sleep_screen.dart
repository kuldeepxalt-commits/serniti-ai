import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_design_system.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../domain/usecases/meditation_usecases.dart';
import '../../core/utils/injection_container.dart' as di;
import '../player/audio_provider.dart';
import '../player/player_screen.dart';
import '../widgets/glass_card.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> with SingleTickerProviderStateMixin {
  late Future<List<MeditationEntity>> _sleepMeditations;
  final _meditationUseCases = di.sl<MeditationUseCases>();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
    _sleepMeditations = _meditationUseCases.getMeditationsByCategory("Sleep");
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).primaryColor.withValues(alpha: 0.05),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.kSpace24, vertical: AppDesignSystem.kSpace16),
                      child: _buildHeader(),
                    ),
                    const SizedBox(height: AppDesignSystem.kSpace16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.kSpace24),
                      child: _buildQuickActions(context),
                    ),
                    const SizedBox(height: AppDesignSystem.kSpace32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.kSpace24),
                      child: TabBar(
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.label,
                        labelColor: Theme.of(context).primaryColor,
                        unselectedLabelColor: AppColors.textSecondary,
                        labelStyle: AppDesignSystem.bodyLarge(context).copyWith(fontWeight: FontWeight.bold),
                        unselectedLabelStyle: AppDesignSystem.bodyLarge(context),
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(width: 3, color: Theme.of(context).primaryColor),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        tabs: const [
                          Tab(text: "Meditations"),
                          Tab(text: "Sounds"),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDesignSystem.kSpace24),
                    Expanded(
                      child: TabBarView(
                        children: [
                          SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.kSpace24),
                            child: Column(
                              children: [
                                _buildSectionHeader("Sleep Series"),
                                const SizedBox(height: AppDesignSystem.kSpace20),
                                _buildMeditationsGrid(),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                          SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.kSpace24),
                            child: Column(
                              children: [
                                _buildSectionHeader("Calming Sounds"),
                                const SizedBox(height: AppDesignSystem.kSpace20),
                                _buildSleepSoundsList(),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Mini Player
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: _buildMiniPlayer(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Restful Sleep",
          style: AppDesignSystem.h1(context),
        ),
        const SizedBox(height: AppDesignSystem.kSpace8),
        Text(
          "Better sleep for a better tomorrow.",
          style: AppDesignSystem.bodyMedium(context).copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            "Sleep Timer",
            Icons.timer_rounded,
            const Color(0xFF5C6BC0),
            () => _showSleepTimerDialog(context),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionCard(
            "Wind Down",
            Icons.nights_stay_rounded,
            const Color(0xFF9575CD),
            () {
              // Navigation to Wind Down logic
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.outfit(
                color: Theme.of(context).textTheme.titleMedium?.color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppDesignSystem.h3(context),
      ),
    );
  }

  Widget _buildSleepSoundsList() {
    return FutureBuilder<List<MeditationEntity>>(
      future: _sleepMeditations,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor.withValues(alpha: 0.3))),
          );
        }
        
        final list = snapshot.data!;
        if (list.isEmpty) return const SizedBox.shrink();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
              final med = list[index];
              return GestureDetector(
                onTap: () {
                  context.read<AudioProvider>().playMeditation(med);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen()));
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusSmall),
                    image: DecorationImage(
                      image: NetworkImage(med.thumbnailUrl),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.3),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(AppDesignSystem.kSpace16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          med.title,
                          style: AppDesignSystem.bodyLarge(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          med.teacherName,
                          style: AppDesignSystem.caption(context).copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

  Widget _buildMeditationsGrid() {
    return FutureBuilder<List<MeditationEntity>>(
      future: _sleepMeditations,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)));
        }
        
        final list = snapshot.data!;
        if (list.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Center(
              child: Text(
                "No sleep meditations found.",
                style: GoogleFonts.outfit(color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.5), fontSize: 16),
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length > 5 ? 5 : list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final med = list[index];
            return GestureDetector(
              onTap: () {
                context.read<AudioProvider>().playMeditation(med);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(AppDesignSystem.kSpace16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusSmall),
                  border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(med.thumbnailUrl, width: 64, height: 64, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: AppDesignSystem.kSpace16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            med.title,
                            style: AppDesignSystem.bodyLarge(context).copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${med.duration ~/ 60} min • ${med.teacherName}",
                            style: AppDesignSystem.caption(context).copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.play_arrow_rounded, color: Theme.of(context).primaryColor, size: 20),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMiniPlayer(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audio, child) {
        if (audio.currentMeditation == null) return const SizedBox.shrink();
        
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen())),
          child: GlassCard(
            borderRadius: 32,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(audio.currentMeditation!.thumbnailUrl, width: 44, height: 44, fit: BoxFit.cover),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        audio.currentMeditation!.title,
                        style: AppDesignSystem.bodyLarge(context).copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "Playing now",
                        style: AppDesignSystem.caption(context).copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    audio.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                    color: Theme.of(context).primaryColor,
                    size: 40,
                  ),
                  onPressed: audio.playPause,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          ),
          padding: const EdgeInsets.fromLTRB(32, 16, 32, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(color: Theme.of(context).dividerColor.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2.5)),
              ),
              const SizedBox(height: 40),
              Text(
                "Sleep Timer",
                style: AppDesignSystem.h2(context),
              ),
              const SizedBox(height: AppDesignSystem.kSpace8),
              Text(
                "Naturally fade out your audio",
                style: AppDesignSystem.bodyMedium(context).copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _buildTimerOption(context, 15),
                  _buildTimerOption(context, 30),
                  _buildTimerOption(context, 45),
                  _buildTimerOption(context, 60),
                  _buildTimerOption(context, 90),
                  _buildTimerOption(context, null, label: "Off"),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimerOption(BuildContext context, int? minutes, {String? label}) {
    final audio = context.watch<AudioProvider>();
    final isSelected = audio.sleepTimerInMinutes == minutes;

    return GestureDetector(
      onTap: () {
        context.read<AudioProvider>().setSleepTimer(minutes);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(minutes == null ? "Timer disabled" : "Timer set for $minutes minutes"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.primary,
          ),
        );
      },
      child: Container(
        width: 100,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
          boxShadow: isSelected ? [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: 0.3), blurRadius: 15)] : [],
        ),
        child: Center(
          child: Text(
            label ?? "$minutes m",
            style: GoogleFonts.outfit(
              color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
