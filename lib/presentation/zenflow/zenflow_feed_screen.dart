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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 64),
                  const SizedBox(height: 24),
                  Text(
                    'Failed to load videos',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _loadVideos()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text("Try Again"),
                  ),
                ],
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
                allowImplicitScrolling: true, // Preloads next and previous pages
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
                top: 0,
                left: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      ),
                    ),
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
