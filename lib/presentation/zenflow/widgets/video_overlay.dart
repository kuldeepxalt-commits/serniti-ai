import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../domain/entities/video_entity.dart';
import '../../../domain/usecases/zenflow_usecases.dart';
import '../../../domain/usecases/auth_usecases.dart';
import '../../../core/utils/injection_container.dart';
import 'package:video_player/video_player.dart';

class VideoOverlay extends StatefulWidget {
  final VideoEntity video;
  final VideoPlayerController controller;

  const VideoOverlay({super.key, required this.video, required this.controller});

  @override
  State<VideoOverlay> createState() => _VideoOverlayState();
}

class _VideoOverlayState extends State<VideoOverlay> {
  final ZenFlowUseCases _zenFlowUseCases = sl<ZenFlowUseCases>();
  final AuthUseCases _authUseCases = sl<AuthUseCases>();
  bool _isLiked = false;
  bool _isSaved = false;
  bool _isMuted = false;

  void _handleLike() async {
    final user = await _authUseCases.getCurrentUser();
    if (user != null) {
      await _zenFlowUseCases.likeVideo(widget.video.id, user.userId);
      setState(() => _isLiked = !_isLiked);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isLiked ? 'Added to Liked' : 'Removed from Liked'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _handleSave() async {
    final user = await _authUseCases.getCurrentUser();
    if (user != null) {
      await _zenFlowUseCases.saveVideo(widget.video.id, user.userId);
      setState(() => _isSaved = !_isSaved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isSaved ? 'Added to Saved' : 'Removed from Saved'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _handleToggleSound() {
    setState(() {
      _isMuted = !_isMuted;
      widget.controller.setVolume(_isMuted ? 0 : 1.0);
    });
  }

  String _formatTitle(String title) {
    if (title.isEmpty || title.length > 50) {
      return "Nature Escape"; // Fallback for long technical IDs or empty strings
    }
    // Simple capitalization
    return title.split(' ').map((word) => word.isNotEmpty ? "${word[0].toUpperCase()}${word.substring(1)}" : "").join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // Subtle Overlays for readability
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
              ),
            ),
          ),
        ),
        
        // Video info (Title & Category)
        Positioned(
          bottom: 40 + bottomPadding,
          left: 20,
          right: 90,
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTitle(widget.video.title),
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: screenWidth < 360 ? 18 : 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Text(
                    "#${widget.video.category.toLowerCase()}",
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: screenWidth < 360 ? 11 : 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Side action buttons
        Positioned(
          right: 20,
          bottom: 40 + bottomPadding,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                _ActionButton(
                  icon: _isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                  label: 'Like',
                  color: _isLiked ? Colors.redAccent : Colors.white,
                  onTap: _handleLike,
                ),
                SizedBox(height: screenWidth < 360 ? 16 : 24),
                _ActionButton(
                  icon: _isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                  label: 'Save',
                  color: _isSaved ? Colors.amberAccent : Colors.white,
                  onTap: _handleSave,
                ),
                SizedBox(height: screenWidth < 360 ? 16 : 24),
                _ActionButton(
                  icon: _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  label: 'Sound',
                  onTap: _handleToggleSound,
                ),
                SizedBox(height: screenWidth < 360 ? 16 : 24),
                _ActionButton(
                  icon: Icons.ios_share_rounded,
                  label: 'Share',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.outfit(color: Colors.white.withValues(alpha: 0.9), fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
