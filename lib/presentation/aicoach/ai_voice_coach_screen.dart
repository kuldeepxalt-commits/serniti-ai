import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'ai_coach_provider.dart';

class AIVoiceCoachScreen extends StatefulWidget {
  const AIVoiceCoachScreen({super.key});

  @override
  State<AIVoiceCoachScreen> createState() => _AIVoiceCoachScreenState();
}

class _AIVoiceCoachScreenState extends State<AIVoiceCoachScreen> with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _breatheAnimation;
  
  String _selectedLanguage = "English";
  String _selectedVoiceType = "Female";
  String _selectedVoiceName = "Luna";
  String _selectedTheme = "Mindfulness";

  final List<String> _themes = ["Mindfulness", "Anxiety", "Sleep", "Focus", "Energy"];
  final Map<String, List<String>> _voices = {
    "Female": ["Luna", "Serena", "Maya", "Aria", "Willow"],
    "Male": ["Kai", "Atlas", "Finn", "Zephyr", "River"],
  };
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _breatheAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<AICoachProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildBreathingAnimation(),
                        const SizedBox(height: 40),
                        _buildSettingsPanel(),
                        const SizedBox(height: 40),
                        Text(
                          coach.isRecording ? "Listening to your thoughts..." : "Tap and hold to consult your coach",
                          style: GoogleFonts.outfit(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildRecordButton(coach),
                        const SizedBox(height: 48),
                        if (coach.lastTranscript != null || coach.lastAIResponse != null)
                          _buildTranscriptSection(coach),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Text(
            "AI Voice Coach",
            style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.settings_voice_rounded, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLanguageToggle(),
          const SizedBox(height: 24),
          _buildVoiceSelector(),
          const SizedBox(height: 24),
          _buildThemeSelector(),
        ],
      ),
    );
  }

  Widget _buildLanguageToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Language", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: ["English", "Hindi"].map((lang) {
              bool selected = _selectedLanguage == lang;
              return GestureDetector(
                onTap: () => setState(() => _selectedLanguage = lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    lang,
                    style: GoogleFonts.outfit(
                      color: selected ? Colors.white : Colors.white38,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Coach Voice", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
            Row(
              children: ["Female", "Male"].map((type) {
                bool selected = _selectedVoiceType == type;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedVoiceType = type;
                    _selectedVoiceName = _voices[type]![0];
                  }),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      type,
                      style: GoogleFonts.outfit(
                        color: selected ? AppColors.primary : Colors.white24,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _voices[_selectedVoiceType]!.length,
            itemBuilder: (context, index) {
              final name = _voices[_selectedVoiceType]![index];
              bool selected = _selectedVoiceName == name;
              return GestureDetector(
                onTap: () => setState(() => _selectedVoiceName = name),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? AppColors.primary.withOpacity(0.5) : Colors.white10,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      name,
                      style: GoogleFonts.outfit(
                        color: selected ? Colors.white : Colors.white24,
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildThemeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Guidance Theme", style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _themes.length,
            itemBuilder: (context, index) {
              final theme = _themes[index];
              bool selected = _selectedTheme == theme;
              return GestureDetector(
                onTap: () => setState(() => _selectedTheme = theme),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white.withOpacity(0.05) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected ? Colors.white24 : Colors.white.withOpacity(0.05)),
                  ),
                  child: Center(
                    child: Text(
                      theme,
                      style: GoogleFonts.outfit(
                        color: selected ? Colors.white : Colors.white24,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBreathingAnimation() {
    return AnimatedBuilder(
      animation: _breatheAnimation,
      builder: (context, child) {
        return Container(
          width: 150 * _breatheAnimation.value,
          height: 150 * _breatheAnimation.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [
                Color(0xFF38BDF8),
                Color(0x0038BDF8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF38BDF8).withOpacity(0.3),
                blurRadius: 40,
                spreadRadius: 10 * _breatheAnimation.value,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFF38BDF8),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecordButton(AICoachProvider coach) {
    return GestureDetector(
      onLongPressStart: (_) => coach.startRecording(),
      onLongPressEnd: (_) => coach.stopRecording(),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: coach.isRecording ? Colors.redAccent : AppColors.detoxPrimary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (coach.isRecording ? Colors.redAccent : AppColors.detoxPrimary).withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Icon(
          coach.isRecording ? Icons.stop_rounded : Icons.mic_rounded,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }

  Widget _buildTranscriptSection(AICoachProvider coach) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            if (coach.lastTranscript != null) ...[
              Text(
                "YOU SAID",
                style: GoogleFonts.outfit(
                  color: Colors.white30,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "\"${coach.lastTranscript}\"",
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
              const Divider(color: Colors.white10, height: 32),
            ],
            if (coach.lastAIResponse != null) ...[
              Text(
                "COACH RESPONSE",
                style: GoogleFonts.outfit(
                  color: Colors.white30,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                coach.lastAIResponse!,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
