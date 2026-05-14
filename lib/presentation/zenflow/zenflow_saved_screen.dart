import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/usecases/zenflow_usecases.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../core/utils/injection_container.dart';
import 'widgets/zen_video_player.dart';
import '../../core/constants/app_colors.dart';

class ZenFlowSavedScreen extends StatefulWidget {
  const ZenFlowSavedScreen({super.key});

  @override
  State<ZenFlowSavedScreen> createState() => _ZenFlowSavedScreenState();
}

class _ZenFlowSavedScreenState extends State<ZenFlowSavedScreen> {
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  final AuthUseCases _authUseCases = sl<AuthUseCases>();
  late Future<List<VideoEntity>> _savedVideosFuture;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _savedVideosFuture = _authUseCases.getCurrentUser().then((user) {
      if (user != null) {
        return _zenFlowUseCases.getSavedVideos(user.userId);
      }
      return [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Saved ZenFlows',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<VideoEntity>>(
        future: _savedVideosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white24));
          }

          final videos = snapshot.data ?? [];

          if (videos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), shape: BoxShape.circle),
                    child: Icon(Icons.bookmark_outline_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No saved videos yet.',
                    style: GoogleFonts.outfit(color: Colors.white54, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return ZenVideoPlayer(
                video: videos[index],
                isActive: index == _currentIndex,
              );
            },
          );
        },
      ),
    );
  }
}
