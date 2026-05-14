import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/usecases/zenflow_usecases.dart';
import '../../core/utils/injection_container.dart';
import 'widgets/zen_video_player.dart';

class QuickCalmScreen extends StatefulWidget {
  const QuickCalmScreen({super.key});

  @override
  State<QuickCalmScreen> createState() => _QuickCalmScreenState();
}

class _QuickCalmScreenState extends State<QuickCalmScreen> {
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  List<VideoEntity> _playlist = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  Timer? _timer;
  int _secondsRemaining = 60;

  @override
  void initState() {
    super.initState();
    _loadRandomVideos();
  }

  void _loadRandomVideos() async {
    final allVideos = await _zenFlowUseCases.getVideos();
    if (allVideos.isNotEmpty) {
      allVideos.shuffle();
      setState(() {
        _playlist = allVideos.take(3).toList();
        _isLoading = false;
      });
      _startSession();
    }
  }

  void _startSession() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
        
        // Auto-swipe every 20 seconds for 3 videos
        if (_secondsRemaining % 20 == 0 && _currentIndex < _playlist.length - 1) {
          setState(() {
            _currentIndex++;
          });
        }
      } else {
        _timer?.cancel();
        _showCompletionDialog();
      }
    });
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Feeling better?', style: TextStyle(color: Colors.white)),
        content: const Text('You just completed a 1-minute Zen session.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Exit Quick Calm
            },
            child: const Text('Done'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _secondsRemaining = 60;
                _currentIndex = 0;
                _loadRandomVideos();
              });
            },
            child: const Text('Continue Relaxing'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          ZenVideoPlayer(
            video: _playlist[_currentIndex],
            isActive: true,
          ),
          
          // Timer overlay
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'Quick Calm: $_secondsRemaining s',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          
          // Close button
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
