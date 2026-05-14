import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/glass_card.dart';

class HarmonicHearthScreen extends StatefulWidget {
  const HarmonicHearthScreen({super.key});

  @override
  State<HarmonicHearthScreen> createState() => _HarmonicHearthScreenState();
}

class _HarmonicHearthScreenState extends State<HarmonicHearthScreen> with TickerProviderStateMixin {
  late AudioPlayer _hearthPlayer;
  late AudioPlayer _wavePlayer;
  
  double _hearthVolume = 0.5;
  double _waveVolume = 0.3;
  double _frequency = 528.0; // Solfeggio frequency
  bool _isPlaying = false;
  
  late AnimationController _waveController;
  late AnimationController _glowController;

  final List<Map<String, dynamic>> _presets = [
    {'name': 'Delta (Deep Sleep)', 'freq': 174.0, 'color': Colors.indigo},
    {'name': 'Theta (Meditation)', 'freq': 417.0, 'color': Colors.blue},
    {'name': 'Alpha (Relaxation)', 'freq': 432.0, 'color': Colors.teal},
    {'name': 'Binary (Focus)', 'freq': 528.0, 'color': Colors.amber},
    {'name': 'Gamma (Insight)', 'freq': 639.0, 'color': Colors.deepOrange},
  ];

  @override
  void initState() {
    super.initState();
    _hearthPlayer = AudioPlayer();
    _wavePlayer = AudioPlayer();
    
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _initAudio();
  }

  void _initAudio() async {
    try {
      // Placeholder URLs for high-quality loops
      await _hearthPlayer.setUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3'); // Fire crackling
      await _wavePlayer.setUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'); // Deep hum / Binaural base
      
      _hearthPlayer.setLoopMode(LoopMode.one);
      _wavePlayer.setLoopMode(LoopMode.one);
      
      _hearthPlayer.setVolume(_hearthVolume);
      _wavePlayer.setVolume(_waveVolume);
    } catch (e) {
      debugPrint("Audio Error: $e");
    }
  }

  @override
  void dispose() {
    _hearthPlayer.dispose();
    _wavePlayer.dispose();
    _waveController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _hearthPlayer.play();
      _wavePlayer.play();
    } else {
      _hearthPlayer.pause();
      _wavePlayer.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF020617),
        ),
        child: Stack(
          children: [
            // Background Animation
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.5,
                        colors: [
                          const Color(0xFF1E1B4B).withValues(alpha: 0.3 * _glowController.value),
                          const Color(0xFF020617),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // The Hearth (Visual Core)
            const Positioned(
              top: -100,
              right: -100,
              child: _HearthGlow(color: Color(0xFFFF7E33)),
            ),

            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  const Spacer(),
                  _buildWaveVisualizer(),
                  const Spacer(),
                  _buildControls(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Harmonic Hearth",
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                "Solfeggio Frequency Therapy",
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.white38,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildPlayButton(),
        ],
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: _togglePlay,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isPlaying ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          boxShadow: _isPlaying ? [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 2),
          ] : [],
        ),
        child: Icon(
          _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildWaveVisualizer() {
    return SizedBox(
      height: 200,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _waveController,
        builder: (context, child) {
          return CustomPaint(
            painter: _WavePainter(
              animationValue: _waveController.value,
              frequency: _frequency,
              isPlaying: _isPlaying,
            ),
          );
        },
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildFrequencyControl(),
            const Divider(height: 48, color: Colors.white10),
            _buildMixerControls(),
            const SizedBox(height: 32),
            _buildPresets(),
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencyControl() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Resonant Frequency", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16)),
            Text("${_frequency.toStringAsFixed(2)} Hz", style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _freqButton(-10),
            _freqButton(-1),
            Expanded(
              child: Slider(
                value: _frequency,
                min: 100,
                max: 1000,
                activeColor: AppColors.primary,
                inactiveColor: Colors.white10,
                onChanged: (val) => setState(() => _frequency = val),
              ),
            ),
            _freqButton(1),
            _freqButton(10),
          ],
        ),
      ],
    );
  }

  Widget _freqButton(double step) {
    return IconButton(
      icon: Icon(step.abs() > 5 ? (step > 0 ? Icons.double_arrow_rounded : Icons.keyboard_double_arrow_left_rounded) : (step > 0 ? Icons.add_rounded : Icons.remove_rounded)),
      color: Colors.white38,
      onPressed: () => setState(() => _frequency = (_frequency + step).clamp(100.0, 1000.0)),
    );
  }

  Widget _buildMixerControls() {
    return Row(
      children: [
        Expanded(child: _mixerSlider("Hearth", _hearthVolume, (v) {
          setState(() => _hearthVolume = v);
          _hearthPlayer.setVolume(v);
        }, Icons.fireplace_rounded)),
        const SizedBox(width: 24),
        Expanded(child: _mixerSlider("Waves", _waveVolume, (v) {
          setState(() => _waveVolume = v);
          _wavePlayer.setVolume(v);
        }, Icons.waves_rounded)),
      ],
    );
  }

  Widget _mixerSlider(String label, double value, Function(double) onChanged, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white38, size: 16),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
        Slider(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white70,
          inactiveColor: Colors.white10,
        ),
      ],
    );
  }

  Widget _buildPresets() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _presets.length,
        itemBuilder: (context, index) {
          final p = _presets[index];
          final bool selected = _frequency == p['freq'];
          return GestureDetector(
            onTap: () => setState(() => _frequency = p['freq']),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? Colors.white30 : Colors.transparent),
              ),
              child: Center(
                child: Text(
                  p['name'],
                  style: GoogleFonts.outfit(
                    color: selected ? Colors.white : Colors.white38,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double animationValue;
  final double frequency;
  final bool isPlaying;

  _WavePainter({required this.animationValue, required this.frequency, required this.isPlaying});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final double midY = size.height / 2;
    final double amplitude = isPlaying ? 30.0 : 5.0;
    
    // Draw 3 layers of waves for "high quality" look
    _drawWave(canvas, size, midY, amplitude * 1.0, animationValue, AppColors.primary.withValues(alpha: 0.5), 1.0);
    _drawWave(canvas, size, midY, amplitude * 0.7, animationValue + 0.5, const Color(0xFF6366F1).withValues(alpha: 0.3), 1.5);
    _drawWave(canvas, size, midY, amplitude * 0.4, animationValue + 1.2, const Color(0xFFA5B4FC).withValues(alpha: 0.2), 2.0);
  }

  void _drawWave(Canvas canvas, Size size, double midY, double amp, double phase, Color color, double speedMult) {
    final path = Path();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

    path.moveTo(0, midY);
    
    for (double x = 0; x <= size.width; x++) {
      // Scale frequency to something visible. freq/100 gives a good wave count.
      final double normalizedFreq = (frequency / 200.0);
      final double y = midY + amp * math.sin((x / size.width * normalizedFreq * 2 * math.pi) + (phase * 2 * math.pi * speedMult));
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

class _HearthGlow extends StatelessWidget {
  final Color color;
  const _HearthGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.4),
            color.withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
