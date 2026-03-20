import 'package:video_player/video_player.dart';
import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../../../domain/entities/video_entity.dart';
import '../../../domain/usecases/zenflow_usecases.dart';
import '../../../domain/usecases/auth_usecases.dart';
import '../../../core/utils/injection_container.dart';
import 'video_overlay.dart';

class ZenVideoPlayer extends StatefulWidget {
  final VideoEntity video;
  final bool isActive;

  const ZenVideoPlayer({super.key, required this.video, this.isActive = false});

  @override
  _ZenVideoPlayerState createState() => _ZenVideoPlayerState();
}

class _ZenVideoPlayerState extends State<ZenVideoPlayer> {
  late VideoPlayerController _controller;
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  final AuthUseCases _authUseCases = sl<AuthUseCases>();
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  late DateTime _startTime;
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _logVideoStart();

    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.videoUrl))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {
          _isInitialized = true;
          _errorMessage = null;
        });
        if (widget.isActive) {
          _controller.play();
        }
      }).catchError((error) {
        if (!mounted) return;
        setState(() {
          _errorMessage = "Video failed to load";
          debugPrint("Video error: $error");
        });
      })
      ..setLooping(true);
  }

  @override
  void didUpdateWidget(ZenVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive) {
      _controller.play();
    } else {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    _logVideoEnd();
    _controller.dispose();
    super.dispose();
  }

  void _logVideoStart() {
    _analytics.logEvent(
      name: "zenflow_video_watch",
      parameters: {"video_id": widget.video.id, "title": widget.video.title},
    );
  }

  void _logVideoEnd() async {
    final user = await _authUseCases.getCurrentUser();
    if (user != null) {
      final watchDuration = DateTime.now().difference(_startTime).inSeconds;
      if (watchDuration > 0) {
        await _zenFlowUseCases.recordWatchHistory(
          widget.video.id,
          user.userId,
          watchDuration,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox.expand(
          child: _isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(widget.video.thumbnailUrl, fit: BoxFit.cover),
                    Center(
                      child: _errorMessage != null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.white, size: 48),
                                const SizedBox(height: 16),
                                Text(_errorMessage!, style: const TextStyle(color: Colors.white)),
                              ],
                            )
                          : const CircularProgressIndicator(color: Colors.white),
                    ),
                  ],
                ),
        ),
        VideoOverlay(video: widget.video, controller: _controller),
      ],
    );
  }
}
