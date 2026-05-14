import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../data/models/ai_persona_model.dart';
import 'ai_coach_provider.dart';
import 'ai_voice_coach_screen.dart';

class PersonaSelectionScreen extends StatefulWidget {
  const PersonaSelectionScreen({super.key});

  @override
  State<PersonaSelectionScreen> createState() => _PersonaSelectionScreenState();
}

class _PersonaSelectionScreenState extends State<PersonaSelectionScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final coach = Provider.of<AICoachProvider>(context, listen: false);
    final initialIndex = coach.availablePersonas.indexWhere((p) => p.id == coach.selectedPersona?.id);
    _pageController = PageController(initialPage: initialIndex != -1 ? initialIndex : 0);
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<AICoachProvider>();
    final personas = coach.availablePersonas;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full Screen PageView (Stories)
          PageView.builder(
            controller: _pageController,
            itemCount: personas.length,
            onPageChanged: (index) {
              coach.selectPersona(personas[index]);
            },
            itemBuilder: (context, index) {
              final persona = personas[index];
              return _buildPersonaStory(context, persona);
            },
          ),

          // Header (Back button)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          // Bottom Mini Scroller for quick navigation
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: _buildMiniScroller(context, coach, personas),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonaStory(BuildContext context, AiPersona persona) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Full background image
        Image.asset(
          persona.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[900],
            child: const Center(
              child: Icon(Icons.image_not_supported_outlined, color: Colors.white24, size: 50),
            ),
          ),
        ),
        
        // Gradient for readability
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.3),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
                Colors.black,
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        ),

        // Info Overlay
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                persona.name,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Text(
                  persona.specialization.toUpperCase(),
                  style: GoogleFonts.outfit(
                    color: Colors.blue.shade300,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                persona.description,
                style: GoogleFonts.outfit(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              
              // Action Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 10,
                    shadowColor: Colors.white.withValues(alpha: 0.3),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AIVoiceCoachScreen(),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bolt_rounded),
                      const SizedBox(width: 12),
                      Text(
                        "START VOICE SESSION",
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 120), // Leave space for mini scroller
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniScroller(BuildContext context, AICoachProvider coach, List<AiPersona> personas) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: personas.length,
        itemBuilder: (context, index) {
          final persona = personas[index];
          final isActive = coach.selectedPersona?.id == persona.id;
          
          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12),
              width: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? Colors.white : Colors.white24,
                  width: isActive ? 3 : 1,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  persona.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white10,
                    child: const Icon(Icons.person, color: Colors.white24, size: 20),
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
