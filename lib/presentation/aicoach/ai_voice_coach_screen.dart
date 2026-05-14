import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'ai_coach_provider.dart';

class AIVoiceCoachScreen extends StatefulWidget {
  const AIVoiceCoachScreen({super.key});

  @override
  State<AIVoiceCoachScreen> createState() => _AIVoiceCoachScreenState();
}

class _AIVoiceCoachScreenState extends State<AIVoiceCoachScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getStatusText(AICoachProvider coach) {
    if (coach.isLoading) return "Coach is thinking...";
    if (coach.isRecording) return "Listening...";
    return "Connected";
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<AICoachProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Deep Slate
      body: Stack(
        children: [
          // Ambient background waves
          _buildAmbientWaves(),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                const Spacer(),
                _buildCoachAvatar(coach),
                const SizedBox(height: 32),
                _buildStatusText(coach),
                const Spacer(),
                _buildControls(coach, context),
                const SizedBox(height: 40),
              ],
            ),
          ),
          
          // Settings overlay trigger
          Positioned(
            top: 60,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.tune_rounded, color: Colors.white70),
              onPressed: () => _showSettings(context, coach),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmbientWaves() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              _circleWave(300 * _pulseAnimation.value, 0.05),
              _circleWave(450 * _pulseAnimation.value, 0.03),
              _circleWave(600 * _pulseAnimation.value, 0.01),
            ],
          );
        },
      ),
    );
  }

  Widget _circleWave(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blue.withValues(alpha: opacity), width: 2),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_rounded, color: Colors.white30, size: 12),
          const SizedBox(width: 8),
          Text(
            "END-TO-END ENCRYPTED",
            style: GoogleFonts.outfit(
              color: Colors.white30,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachAvatar(AICoachProvider coach) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
              border: Border.all(color: Colors.blue.withValues(alpha: 0.3), width: 2),
            ),
            child: ClipOval(
              child: coach.selectedPersona != null
                  ? Image.asset(
                      coach.selectedPersona!.imagePath,
                      fit: BoxFit.cover,
                    )
                  : CircleAvatar(
                      backgroundColor: Colors.blue.withValues(alpha: 0.1),
                      child: const Icon(Icons.psychology_rounded, color: Colors.blue, size: 70),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            coach.selectedPersona?.name ?? "Wellness Coach",
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (coach.selectedPersona != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Text(
                coach.selectedPersona!.specialization.toUpperCase(),
                style: GoogleFonts.outfit(
                  color: Colors.blue.shade300,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusText(AICoachProvider coach) {
    return Text(
      _getStatusText(coach),
      style: GoogleFonts.outfit(
        color: Colors.blue.shade300,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildControls(AICoachProvider coach, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildMinimalBtn(
            coach.isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            "Speaker",
            onTap: () => coach.toggleSpeaker(),
            isActive: coach.isSpeakerOn,
          ),
          _buildRecordButton(coach),
          _buildMinimalBtn(
            coach.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            "Mute",
            onTap: () => coach.toggleMute(),
            isActive: coach.isMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton(AICoachProvider coach) {
    return GestureDetector(
      onLongPressStart: (_) => coach.startRecording(),
      onLongPressEnd: (_) => coach.stopRecording(),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: coach.isRecording ? Colors.red.shade600 : Colors.blue.shade600,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (coach.isRecording ? Colors.red : Colors.blue).withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              coach.isRecording ? Icons.graphic_eq_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            coach.isRecording ? "Listening..." : "Hold to Speak",
            style: GoogleFonts.outfit(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalBtn(IconData icon, String label, {VoidCallback? onTap, bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isActive ? Colors.blue.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? Colors.blue.withValues(alpha: 0.3) : Colors.transparent,
              ),
            ),
            child: Icon(
              icon,
              color: isActive ? Colors.blue.shade300 : Colors.white70,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: isActive ? Colors.blue.shade300 : Colors.white30,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context, AICoachProvider coach) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Voice Settings", style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              _buildSettingRow("Language", ["en", "hi"], coach.selectedLanguage, (val) {
                coach.setSelectedLanguage(val);
                setModalState(() {});
              }),
              const SizedBox(height: 20),
              _buildSettingRow("Voice", coach.availableVoices, coach.selectedVoice, (val) {
                coach.setSelectedVoice(val);
                setModalState(() {});
              }),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue.shade300,
                    side: BorderSide(color: Colors.blue.shade600),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Close sheet
                    Navigator.pop(context); // Go back to Selection Screen
                  },
                  child: const Text("Switch Coach"),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingRow(String label, List<String> options, String current, Function(String) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.outfit(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: options.map((opt) {
            final isSelected = current == opt;
            return GestureDetector(
              onTap: () => onSelect(opt),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? Colors.blue : Colors.transparent),
                ),
                child: Text(
                  opt.toUpperCase(),
                  style: GoogleFonts.outfit(color: isSelected ? Colors.blue : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
