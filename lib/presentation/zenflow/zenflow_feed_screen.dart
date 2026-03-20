import 'package:flutter/material.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/usecases/zenflow_usecases.dart';
import '../../core/utils/injection_container.dart';
import 'widgets/zen_video_player.dart';

class ZenFlowFeedScreen extends StatefulWidget {
  final String? category;

  const ZenFlowFeedScreen({super.key, this.category});

  @override
  State<ZenFlowFeedScreen> createState() => _ZenFlowFeedScreenState();
}

class _ZenFlowFeedScreenState extends State<ZenFlowFeedScreen> {
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  late Future<List<VideoEntity>> _videosFuture;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  void _loadVideos() {
    if (widget.category != null) {
      _videosFuture = _zenFlowUseCases.getVideosByCategory(widget.category!);
    } else {
      _videosFuture = _zenFlowUseCases.getVideos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<List<VideoEntity>>(
        future: _videosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final videos = snapshot.data ?? [];

          if (videos.isEmpty) {
            return const Center(
              child: Text(
                'No relaxing videos found.',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          return Stack(
            children: [
              PageView.builder(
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
              ),
              Positioned(
                top: 48,
                left: 20,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
