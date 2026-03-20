import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/glass_card.dart';

class SoundLibraryScreen extends StatefulWidget {
  const SoundLibraryScreen({super.key});

  @override
  State<SoundLibraryScreen> createState() => _SoundLibraryScreenState();
}

class _SoundLibraryScreenState extends State<SoundLibraryScreen> {
  final Map<String, AudioPlayer> _players = {};
  final Map<String, double> _volumes = {
    'Rain': 0.0,
    'Ocean': 0.0,
    'Forest': 0.0,
    'Cicadas': 0.0,
    'Tibetan Bowl': 0.0,
  };

  final Map<String, IconData> _icons = {
    'Rain': Icons.water_drop_rounded,
    'Ocean': Icons.waves_rounded,
    'Forest': Icons.forest_rounded,
    'Cicadas': Icons.bug_report_rounded,
    'Tibetan Bowl': Icons.album_rounded,
  };

  final Map<String, String> _urls = {
    'Rain': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', // Future: Use real ambient loops
    'Ocean': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'Forest': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'Cicadas': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    'Tibetan Bowl': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
  };

  @override
  void initState() {
    super.initState();
    _initPlayers();
  }

  void _initPlayers() async {
    for (var entry in _urls.entries) {
      final player = AudioPlayer();
      _players[entry.key] = player;
      try {
        await player.setUrl(entry.value);
        player.setLoopMode(LoopMode.one);
      } catch (e) {
        debugPrint("Error loading ${entry.key}: $e");
      }
    }
  }

  @override
  void dispose() {
    for (var player in _players.values) {
      player.dispose();
    }
    super.dispose();
  }

  void _updateVolume(String name, double val) {
    setState(() => _volumes[name] = val);
    final player = _players[name];
    if (player != null) {
      player.setVolume(val);
      if (val > 0 && !player.playing) {
        player.play();
      } else if (val == 0 && player.playing) {
        player.pause();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E293B),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      "Sound Mixer",
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  itemCount: _volumes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final name = _volumes.keys.elementAt(index);
                    return _buildSoundTile(name);
                  },
                ),
              ),
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoundTile(String name) {
    final double volume = _volumes[name]!;
    final bool isActive = volume > 0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icons[name],
                  color: isActive ? AppColors.primary : Colors.white38,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      isActive ? "Playing" : "Silent",
                      style: TextStyle(
                        color: isActive ? AppColors.primary : Colors.white24,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "${(volume * 100).toInt()}%",
                style: GoogleFonts.outfit(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: Colors.white10,
              thumbColor: Colors.white,
              overlayColor: AppColors.primary.withOpacity(0.2),
            ),
            child: Slider(
              value: volume,
              onChanged: (val) => _updateVolume(name, val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    bool hasAnySound = _volumes.values.any((v) => v > 0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Personalized Mix",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                hasAnySound ? "Create your perfect atmosphere" : "Mix sounds to begin",
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: hasAnySound ? () {
              for (var name in _volumes.keys) {
                _updateVolume(name, 0);
              }
            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white10,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text("Reset All"),
          ),
        ],
      ),
    );
  }
}
