import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../core/services/audio_voiceover_service.dart';
import '../../core/utils/injection_container.dart' as di;
import 'package:google_fonts/google_fonts.dart';

class KaleidoscopePlayerScreen extends StatefulWidget {
  final MeditationEntity video;

  const KaleidoscopePlayerScreen({super.key, required this.video});

  @override
  State<KaleidoscopePlayerScreen> createState() => _KaleidoscopePlayerScreenState();
}

class _KaleidoscopePlayerScreenState extends State<KaleidoscopePlayerScreen> {
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  final _voiceService = di.sl<AudioVoiceoverService>();
  bool _isInitialized = false;
  bool _isYoutube = false;
  String? _errorMessage;
  Timer? _initializationTimer;
  static const int _timeoutSeconds = 20;

  @override
  void initState() {
    super.initState();
    _checkVideoType();
    _initializePlayer();
  }

  void _checkVideoType() {
    final url = widget.video.videoUrl ?? "";
    _isYoutube = url.contains("youtube.com") || url.contains("youtu.be");
  }

  Future<void> _initializePlayer() async {
    _initializationTimer?.cancel();
    setState(() {
      _isInitialized = false;
      _errorMessage = null;
    });

    final url = widget.video.videoUrl;
    if (url == null || url.isEmpty) {
      setState(() => _errorMessage = "No video content available");
      return;
    }

    // Set a timeout for initialization
    _initializationTimer = Timer(const Duration(seconds: _timeoutSeconds), () {
      if (!_isInitialized && mounted) {
        setState(() {
          _errorMessage = "Connection timed out. Tap to retry.";
        });
      }
    });

    if (_isYoutube) {
      final videoId = YoutubePlayer.convertUrlToId(url);
      if (videoId != null) {
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: true,
            mute: false,
            loop: true,
            hideControls: true,
            disableDragSeek: true,
            forceHD: true,
          ),
        );
        // Initialization for Youtube is handled by the builder/controller combo
        _initializationTimer?.cancel();
        setState(() => _isInitialized = true);
        _startInstructionRoutine();
      } else {
        _initializationTimer?.cancel();
        setState(() => _errorMessage = "Invalid YouTube URL");
      }
    } else {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
        ..initialize().then((_) {
          _initializationTimer?.cancel();
          if (mounted) {
            setState(() {
              _isInitialized = true;
              _errorMessage = null;
            });
            _videoController!.play();
            _videoController!.setLooping(true);
            _startInstructionRoutine();
          }
        }).catchError((error) {
          _initializationTimer?.cancel();
          if (mounted) {
            setState(() => _errorMessage = "Failed to load video: $error");
          }
        });
    }
  }

  void _retry() {
    _videoController?.dispose();
    _youtubeController?.dispose();
    _videoController = null;
    _youtubeController = null;
    _initializePlayer();
  }

  void _startInstructionRoutine() async {
    if (!mounted) return;
    
    // Initial Instruction
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    _voiceService.playVoiceCue('kaleidoscope_intro');

    // Periodic Instructions
    while (mounted && _isPlaying()) {
      await Future.delayed(const Duration(seconds: 45));
      if (!mounted) break;
      _voiceService.playVoiceCue('kaleidoscope_focus');
      
      await Future.delayed(const Duration(seconds: 45));
      if (!mounted) break;
      _voiceService.playVoiceCue('kaleidoscope_breathe');
    }
  }

  bool _isPlaying() {
    if (_isYoutube) {
      return _youtubeController?.value.isPlaying ?? false;
    } else {
      return _videoController?.value.isPlaying ?? false;
    }
  }

  @override
  void dispose() {
    _initializationTimer?.cancel();
    _videoController?.dispose();
    _youtubeController?.dispose();
    _voiceService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isYoutube
        ? YoutubePlayerBuilder(
            player: YoutubePlayer(
              controller: _youtubeController!,
              showVideoProgressIndicator: false,
              onReady: () {
                setState(() => _isInitialized = true);
              },
            ),
            builder: (context, player) => _buildPlayerLayout(
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: 1280, // High res base for aspect scaling
                    height: 720,
                    child: player,
                  ),
                ),
              ),
            ),
          )
        : _buildPlayerLayout(
            _isInitialized
                ? Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _videoController!.value.size.width,
                        height: _videoController!.value.size.height,
                        child: VideoPlayer(_videoController!),
                      ),
                    ),
                  )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Colors.white, size: 48),
                      const SizedBox(height: 16),
                      Text(_errorMessage!, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _retry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.withValues(alpha: 0.3),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                )
              : const Center(child: CircularProgressIndicator(color: Colors.purpleAccent)),
          );
  }

  Widget _buildPlayerLayout(Widget playerWidget) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          playerWidget,

          // Top Controls
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ),
          ),

          // Bottom Info Overlay
          Positioned(
            bottom: 40 + MediaQuery.of(context).padding.bottom,
            left: 20,
            right: 20,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.video.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: MediaQuery.of(context).size.width < 360 ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      shadows: [const Shadow(color: Colors.black, blurRadius: 10)],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Visual Therapy in Progress",
                    style: GoogleFonts.outfit(
                      color: Colors.white70,
                      fontSize: MediaQuery.of(context).size.width < 360 ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
