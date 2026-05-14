import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import '../../core/constants/app_colors.dart';
import 'audio_provider.dart';

import '../widgets/glass_card.dart';
import '../widgets/breathing_animation.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioProvider>();
    final meditation = provider.currentMeditation;

    if (meditation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Player")),
        body: const Center(child: Text("No audio selected")),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withValues(alpha: 0.05),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context, provider),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          if (provider.isPlaying)
                            BreathingAnimation(
                              child: Container(
                                width: 280,
                                height: 280,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                          Hero(
                            tag: 'album_art_${meditation.meditationId}',
                            child: Container(
                              height: 300,
                              width: 300,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(40),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                                image: DecorationImage(
                                  image: NetworkImage(meditation.thumbnailUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 60),
                      Text(
                        meditation.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.headlineMedium?.color,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        meditation.teacherName.isNotEmpty ? meditation.teacherName : "Serenity Guide",
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 60),
                      _buildProgressSlider(provider),
                      _buildTimeIndicators(provider),
                      const SizedBox(height: 40),
                      _buildControls(provider),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AudioProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.keyboard_arrow_down_rounded, size: 36, color: Theme.of(context).iconTheme.color),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  provider.isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                  color: provider.isFavorite ? AppColors.error : AppColors.textMain,
                ),
                onPressed: () => provider.toggleFavorite(),
              ),
              IconButton(
                icon: Icon(Icons.more_horiz_rounded, color: Theme.of(context).iconTheme.color),
                onPressed: () => _showMoreOptions(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSlider(AudioProvider provider) {
    final position = provider.position.inMilliseconds.toDouble();
    final duration = provider.duration.inMilliseconds.toDouble();
    double value = math.min(position, duration);
    if (value < 0.0) value = 0.0;
    
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: AppColors.primary.withValues(alpha: 0.1),
        thumbColor: AppColors.primary,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayColor: AppColors.primary.withValues(alpha: 0.1),
        trackShape: const RoundedRectSliderTrackShape(),
      ),
      child: Slider(
        value: duration > 0 ? value : 0.0,
        max: duration > 0 ? duration : 1.0,
        onChanged: (val) => provider.seek(Duration(milliseconds: val.toInt())),
      ),
    );
  }

  Widget _buildTimeIndicators(AudioProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDuration(provider.position),
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          Text(
            _formatDuration(provider.duration),
            style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(AudioProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.replay_10_rounded, size: 36),
          color: AppColors.primary,
          onPressed: () {
            final newPos = provider.position - const Duration(seconds: 10);
            provider.seek(newPos.isNegative ? Duration.zero : newPos);
          },
        ),
        const SizedBox(width: 32),
        GestureDetector(
          onTap: () => provider.playPause(),
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              provider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 48,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 32),
        IconButton(
          icon: const Icon(Icons.forward_10_rounded, size: 36),
          color: AppColors.primary,
          onPressed: () {
            final newPos = provider.position + const Duration(seconds: 10);
            provider.seek(newPos > provider.duration ? provider.duration : newPos);
          },
        ),
      ],
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 40,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 60, height: 6, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 32),
            _buildOptionTile(context, Icons.timer_outlined, "Sleep Timer", "Set a timer to stop music", () {
               Navigator.pop(context);
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Coming soon!")));
            }),
            _buildOptionTile(context, Icons.download_outlined, "Save Offline", "Listen without internet", () {
               Navigator.pop(context);
            }),
            _buildOptionTile(context, Icons.share_rounded, "Share Session", "Send peace to others", () {
               Navigator.pop(context);
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      onTap: onTap,
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
