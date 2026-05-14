import 'package:flutter/material.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../domain/usecases/meditation_usecases.dart';
import '../../core/utils/injection_container.dart' as di;
import '../../core/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../player/audio_provider.dart';
import '../player/player_screen.dart';
import '../player/video_player_screen.dart';

class CategoryMeditationsScreen extends StatefulWidget {
  final String category;

  const CategoryMeditationsScreen({super.key, required this.category});

  @override
  State<CategoryMeditationsScreen> createState() => _CategoryMeditationsScreenState();
}

class _CategoryMeditationsScreenState extends State<CategoryMeditationsScreen> with SingleTickerProviderStateMixin {
  late Future<List<MeditationEntity>> _meditations;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
    _meditations = di.sl<MeditationUseCases>().getMeditationsByCategory(widget.category);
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
      appBar: AppBar(
        title: Text(
          widget.category,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color, fontSize: 22),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: FutureBuilder<List<MeditationEntity>>(
          future: _meditations,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), shape: BoxShape.circle),
                      child: Icon(Icons.spa_rounded, size: 64, color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "No sessions found in \n'${widget.category}'",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
                    ),
                  ],
                ),
              );
            }

            final list = snapshot.data!;
            return ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildMeditationTile(list[index]);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMeditationTile(MeditationEntity med) {
    final isVideo = med.videoUrl != null && med.videoUrl!.isNotEmpty;
    
    return GestureDetector(
      onTap: () {
        if (isVideo) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(meditation: med)));
        } else {
          context.read<AudioProvider>().playMeditation(med);
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerScreen()));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(28),
          boxShadow: Theme.of(context).brightness == Brightness.light ? AppColors.premiumShadow : [],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    med.thumbnailUrl,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 72,
                      height: 72,
                      color: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.music_note_rounded, color: AppColors.primary),
                    ),
                  ),
                ),
                if (isVideo)
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.videocam_rounded, color: Colors.white, size: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.title,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleMedium?.color, fontSize: 17),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${med.duration ~/ 60} min • ${med.teacherName}",
                    style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isVideo ? Colors.red.withValues(alpha: 0.05) : AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isVideo ? Icons.play_arrow_rounded : Icons.play_arrow_rounded,
                color: isVideo ? Colors.red : AppColors.primary,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
