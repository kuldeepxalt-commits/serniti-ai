import 'dart:async';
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
  State<ZenVideoPlayer> createState() => _ZenVideoPlayerState();
}

class _ZenVideoPlayerState extends State<ZenVideoPlayer> {
  late VideoPlayerController _controller;
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  final AuthUseCases _authUseCases = sl<AuthUseCases>();
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  late DateTime _startTime;
  bool _isInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _initializationTimer;

  static const int _timeoutSeconds = 15;

  String _optimizeUrl(String url) {
    if (url.contains('cloudinary.com') && url.contains('/video/upload/')) {
      // ULTRA SAFE GEOMETRY (704x1248):
      // Both 704 and 1248 are perfect multiples of 32.
      // This is the absolute safest resolution for Android hardware decoders
      // to avoid 'stride mismatch' (diagonal green lines) on all devices.
      // We also use h264:main:3.1 for broader hardware support.
      return url.replaceFirst('/video/upload/', '/video/upload/c_scale,w_704,h_1248,f_mp4,vc_h264:main:3.1,q_auto:best/');
    }
    return url;
  }

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _logVideoStart();
    _initializeController();
  }

  void _initializeController([String? customUrl]) {
    _initializationTimer?.cancel();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isInitialized = false;
    });

    final targetUrl = customUrl ?? _optimizeUrl(widget.video.videoUrl);
    
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(targetUrl),
      httpHeaders: {'Connection': 'keep-alive'},
    );

    // Set a timeout for initialization
    _initializationTimer = Timer(const Duration(seconds: _timeoutSeconds), () {
      if (!_isInitialized && mounted) {
        _handleInitializationError("Connection timed out. Please check your internet.", customUrl != null);
      }
    });

    _controller.initialize().then((_) {
      _initializationTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _isInitialized = true;
        _isLoading = false;
        _errorMessage = null;
      });
      if (widget.isActive) {
        _controller.play();
      }
    }).catchError((error) {
      _initializationTimer?.cancel();
      if (!mounted) return;
      _handleInitializationError(error.toString(), customUrl != null);
    });
    
    _controller.setLooping(true);
  }

  void _handleInitializationError(String error, bool isSecondAttempt) {
    if (!isSecondAttempt) {
      // Try again with original URL
      _initializeController(widget.video.videoUrl);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = "Unable to load video. Tap to retry.";
      });
    }
  }

  void _retry() {
    _controller.dispose();
    _initializeController();
  }

  @override
  void didUpdateWidget(ZenVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive) {
      if (_isInitialized && !_controller.value.isPlaying) _controller.play();
    } else {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    _initializationTimer?.cancel();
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
    return Container(
      color: Colors.black, // Dark background to blend with the video
      child: Stack(
        fit: StackFit.expand,
        children: [
          _isInitialized
              ? Container(
                  color: Colors.black,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: 480, // Absolute multiple of 16
                        height: 864, // Absolute multiple of 16
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(widget.video.thumbnailUrl, fit: BoxFit.cover),
                    Container(color: Colors.black45), // Subtle dim for better text visibility
                    Center(
                      child: _errorMessage != null
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.white, size: 48),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 32),
                                  child: Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: _retry,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white24,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  ),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text("Retry Loading"),
                                ),
                              ],
                            )
                          : const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    ),
                  ],
                ),
          VideoOverlay(video: widget.video, controller: _controller),
        ],
      ),
    );
  }
}
