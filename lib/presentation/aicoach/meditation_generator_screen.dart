import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'ai_coach_provider.dart';
import '../../data/models/ai_coach_model.dart';

class MeditationGeneratorScreen extends StatefulWidget {
  const MeditationGeneratorScreen({super.key});

  @override
  State<MeditationGeneratorScreen> createState() => _MeditationGeneratorScreenState();
}

class _MeditationGeneratorScreenState extends State<MeditationGeneratorScreen> {
  String _selectedFocus = 'Stress Relief';
  int _selectedDuration = 5;
  MeditationResponse? _generatedMeditation;

  final List<String> _focusOptions = ['Stress Relief', 'Anxiety', 'Sleep', 'Focus', 'Self Compassion'];
  final List<int> _durationOptions = [5, 10, 20];

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<AICoachProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Guided Meditation",
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_generatedMeditation == null) ...[
              _buildSectionTitle("Focus"),
              const SizedBox(height: 16),
              _buildFocusChips(),
              const SizedBox(height: 32),
              _buildSectionTitle("Duration"),
              const SizedBox(height: 16),
              _buildDurationChips(),
              const SizedBox(height: 32),
              _buildVoiceSelection(coach),
              const SizedBox(height: 48),
              _buildGenerateButton(coach),
            ] else ...[
              _buildMeditationViewer(coach),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildFocusChips() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _focusOptions.map((focus) {
        bool isSelected = _selectedFocus == focus;
        return GestureDetector(
          onTap: () => setState(() => _selectedFocus = focus),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.detoxPrimary : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.1)),
            ),
            child: Text(
              focus,
              style: GoogleFonts.outfit(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDurationChips() {
    return Row(
      children: _durationOptions.map((duration) {
        bool isSelected = _selectedDuration == duration;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedDuration = duration),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.detoxPrimary : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.1)),
              ),
              child: Center(
                child: Text(
                  "$duration min",
                  style: GoogleFonts.outfit(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVoiceSelection(AICoachProvider coach) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Voice"),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: coach.selectedVoice,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
              items: coach.availableVoices.map((voice) {
                return DropdownMenuItem(
                  value: voice,
                  child: Text(
                    voice.split('_').map((e) => e[0].toUpperCase() + e.substring(1)).join(' '),
                    style: GoogleFonts.outfit(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) coach.setSelectedVoice(val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton(AICoachProvider coach) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: coach.isLoading ? null : () async {
          final res = await coach.generateMeditation(_selectedDuration, _selectedFocus);
          if (res != null) {
            setState(() => _generatedMeditation = res);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.detoxPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: coach.isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                "Generate Meditation",
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildMeditationViewer(AICoachProvider coach) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Text(
                "Meditation Text Viewer",
                style: GoogleFonts.outfit(color: Colors.white30, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Text(
                _generatedMeditation!.meditationText,
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        if (_generatedMeditation!.hasAudio)
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton.icon(
              onPressed: coach.isLoading ? null : () => coach.playMeditationAudio(_generatedMeditation!.meditationText),
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
              label: Text(
                coach.isLoading ? "Loading Audio..." : "Play Audio",
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.tealAccent.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                side: const BorderSide(color: Colors.tealAccent, width: 2),
              ),
            ),
          ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => setState(() => _generatedMeditation = null),
          child: Text("Generate Another", style: GoogleFonts.outfit(color: Colors.white70)),
        ),
      ],
    );
  }
}
