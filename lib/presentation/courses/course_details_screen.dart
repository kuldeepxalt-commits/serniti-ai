import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/course_session_entity.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../domain/usecases/course_usecases.dart';
import '../../core/utils/injection_container.dart' as di;
import '../player/audio_provider.dart';
import '../player/player_screen.dart';

class CourseDetailsScreen extends StatefulWidget {
  final CourseEntity course;

  const CourseDetailsScreen({
    super.key,
    required this.course,
  });

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  late Future<List<CourseSessionEntity>> _sessions;

  @override
  void initState() {
    super.initState();
    _sessions = di.sl<CourseUseCases>().getCourseSessions(widget.course.courseId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                   Image.network(
                    widget.course.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ],
              ),
              title: Text(
                widget.course.title,
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "About This Course",
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.course.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Sessions",
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMain,
                        ),
                      ),
                      Text(
                        "${widget.course.sessionsCount} Sessions",
                        style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<CourseSessionEntity>>(
                    future: _sessions,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(child: Text("No sessions found for this course."));
                      }
                      return Column(
                        children: snapshot.data!.map((session) => _buildSessionTile(session)).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionTile(CourseSessionEntity session) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            "${session.order}",
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      title: Text(
        session.title,
        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain),
      ),
      subtitle: Text(
        "${(session.duration / 60).round()} mins • Audio",
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.play_circle_fill, color: AppColors.primary, size: 32),
      onTap: () {
        // Map session to MeditationEntity for the common player
        final meditation = MeditationEntity(
          meditationId: session.sessionId,
          title: session.title,
          description: widget.course.description,
          category: "Course",
          thumbnailUrl: widget.course.imageUrl,
          audioUrl: session.audioUrl,
          duration: session.duration,
          level: "Beginner",
          teacherName: "Serenity Guide",
          createdAt: DateTime.now(),
          status: "active",
        );
        
        context.read<AudioProvider>().playMeditation(meditation);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
        );
      },
    );
  }
}
