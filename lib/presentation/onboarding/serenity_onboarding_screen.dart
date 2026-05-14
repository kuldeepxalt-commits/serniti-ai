import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../auth/login_screen.dart';

class SerenityOnboardingScreen extends StatefulWidget {
  const SerenityOnboardingScreen({super.key});

  @override
  State<SerenityOnboardingScreen> createState() => _SerenityOnboardingScreenState();
}

class _SerenityOnboardingScreenState extends State<SerenityOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final List<String> _selectedGoals = [];

  static const Color sageGreen = Color(0xFF4A7C59);
  static const Color warmWhite = Color(0xFFF5F0EB);
  static const Color darkSage = Color(0xFF2D4A3E);

  void _onNext() {
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              _PageWelcome(onStart: _onNext),
              const _PageDetox(),
              const _PageAICoach(),
              const _PageSleep(),
              const _PageExercises(),
              _PagePersonalization(
                selectedGoals: _selectedGoals,
                onToggle: (goal) {
                  setState(() {
                    if (_selectedGoals.contains(goal)) {
                      _selectedGoals.remove(goal);
                    } else {
                      _selectedGoals.add(goal);
                    }
                  });
                },
              ),
              _PageReady(onFinish: _finishOnboarding),
            ],
          ),
          // Top Nav
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildProgressDots(),
                if (_currentPage < 6)
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      "Skip",
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF2D4A3E).withOpacity(0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bottom CTA
          if (_currentPage > 0 && _currentPage < 6)
            Positioned(
              bottom: 40,
              left: 40,
              right: 40,
              child: _OnboardingButton(
                text: "Continue",
                onPressed: _onNext,
              ),
            ),
        ],
      ),
    );
}

  Widget _buildProgressDots() {
    return Row(
      children: List.generate(7, (index) {
        bool active = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(right: 6),
          height: 6,
          width: active ? 20 : 6,
          decoration: BoxDecoration(
            color: active 
                ? const Color(0xFF4A7C59) 
                : const Color(0xFF4A7C59).withOpacity(0.2),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// --- SCREEN 1: WELCOME ---
class _PageWelcome extends StatelessWidget {
  final VoidCallback onStart;
  const _PageWelcome({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const FeatureLogoAnimation(),
                const SizedBox(height: 60),
                Text(
                  "Welcome to Serenity",
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D4A3E),
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Your calm space starts here",
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    color: const Color(0xFF6B7B75),
                  ),
                ),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 60),
                  child: _OnboardingButton(
                    text: "Begin Your Journey",
                    onPressed: onStart,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- SCREEN 2: DETOX ---
class _PageDetox extends StatelessWidget {
  const _PageDetox();

  @override
  Widget build(BuildContext context) {
    return _OnboardingTemplate(
      animation: const DigitalShieldAnimation(),
      headline: "Digital Detox",
      subtext: "Track your screen time. Break the scroll cycle. Reclaim your focus.",
    );
  }
}

// --- SCREEN 3: AI COACH ---
class _PageAICoach extends StatelessWidget {
  const _PageAICoach();

  @override
  Widget build(BuildContext context) {
    return _OnboardingTemplate(
      animation: const AICoachMotionGraphic(),
      headline: "Your AI Wellness Coach",
      subtext: "Talk through stress, anxiety, or sleepless nights. Serenity understands.",
    );
  }
}

// --- SCREEN 4: SLEEP ---
class _PageSleep extends StatelessWidget {
  const _PageSleep();

  @override
  Widget build(BuildContext context) {
    return _OnboardingTemplate(
      animation: const _SleepTransformationGraphic(),
      headline: "Deep, Restful Sleep",
      subtext: "Calm a restless mind. Drift off effortlessly.",
    );
  }
}

// --- SCREEN 5: EXERCISES ---
class _PageExercises extends StatelessWidget {
  const _PageExercises();

  @override
  Widget build(BuildContext context) {
    return _OnboardingTemplate(
      animation: const _BodyScanBreathingGraphic(),
      headline: "Release Stress Instantly",
      subtext: "Master your nervous system.",
    );
  }
}

// --- SCREEN 6: PERSONALIZATION ---
class _PagePersonalization extends StatelessWidget {
  final List<String> selectedGoals;
  final Function(String) onToggle;

  const _PagePersonalization({required this.selectedGoals, required this.onToggle});

  final List<Map<String, dynamic>> _goals = const [
    {"label": "Better Sleep", "icon": Icons.nights_stay_rounded},
    {"label": "Stress Relief", "icon": Icons.spa_rounded},
    {"label": "Digital Detox", "icon": Icons.phonelink_erase_rounded},
    {"label": "Mindfulness", "icon": Icons.self_improvement_rounded},
    {"label": "Anxiety Support", "icon": Icons.favorite_rounded},
    {"label": "Focus & Productivity", "icon": Icons.track_changes_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "What brings you to Serenity?",
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D4A3E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Select all that apply to tailor your journey.",
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: const Color(0xFF2D4A3E).withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Selection Progress Bar
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A7C59).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: selectedGoals.isEmpty ? 0.05 : (selectedGoals.length / _goals.length),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4A7C59), Color(0xFF689F7D)],
                          ),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4A7C59).withOpacity(0.2),
                              blurRadius: 4,
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: _goals.length,
                    itemBuilder: (context, index) {
                      final goal = _goals[index];
                      final isSelected = selectedGoals.contains(goal['label']);
                      return _GoalCard(
                        label: goal['label'],
                        icon: goal['icon'],
                        isSelected: isSelected,
                        isLightBackground: true,
                        onTap: () => onToggle(goal['label']),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- SCREEN 7: READY ---
class _PageReady extends StatelessWidget {
  final VoidCallback onFinish;
  const _PageReady({required this.onFinish});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
              maxHeight: constraints.maxHeight,
            ),
            child: Stack(
              children: [
                const _CelebrationParticles(),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "You're all set!",
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D4A3E),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Your personalized calm\njourney is ready.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          color: const Color(0xFF6B7B75),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 64),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 60),
                        child: _OnboardingButton(
                          text: "Start My First Session",
                          onPressed: onFinish,
                          hasGlow: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- COMPONENTS ---

class _OnboardingTemplate extends StatelessWidget {
  final Widget animation;
  final String headline;
  final String subtext;

  const _OnboardingTemplate({
    required this.animation,
    required this.headline,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 400, child: animation),
                  const SizedBox(height: 32),
                  Text(
                    headline,
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D4A3E),
                      letterSpacing: -1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    subtext,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      color: const Color(0xFF6B7B75),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20), // Reduced bottom balance
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OnboardingButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool hasGlow;

  const _OnboardingButton({
    required this.text,
    required this.onPressed,
    this.hasGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: hasGlow ? [
          BoxShadow(
            color: Color(0xFF4A7C59).withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ] : null,
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF4A7C59),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: Text(
          text,
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _GoalCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isLightBackground;
  final VoidCallback onTap;

  const _GoalCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    this.isLightBackground = false,
    required this.onTap,
  });

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.05), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _controller.forward(from: 0);
        widget.onTap();
      },
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: widget.isSelected 
                ? const Color(0xFF4A7C59) 
                : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.isSelected 
                  ? const Color(0xFF4A7C59) 
                  : const Color(0xFF4A7C59).withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected 
                    ? const Color(0xFF4A7C59).withOpacity(0.2)
                    : Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Stack(
            children: [
              if (widget.isSelected)
                Positioned(
                  right: 12,
                  top: 12,
                  child: Icon(Icons.check_circle_rounded, color: Colors.white.withOpacity(0.9), size: 18),
                ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: widget.isSelected 
                            ? Colors.white.withOpacity(0.2)
                            : const Color(0xFF4A7C59).withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.icon,
                        size: 24,
                        color: widget.isSelected ? Colors.white : const Color(0xFF4A7C59),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.label,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: widget.isSelected ? Colors.white : const Color(0xFF2D4A3E),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- ANIMATIONS ---

class BreathingCircle extends StatefulWidget {
  const BreathingCircle({super.key});

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // 4s inhale, 2s hold, 4s exhale
    );

    _animation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.5, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40, // 4s inhale
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 20, // 2s hold
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.5).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40, // 4s exhale
      ),
    ]).animate(_controller);

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple Layers
                ...List.generate(3, (index) {
                  final double rippleVal = (_animation.value + (index * 0.2)) % 1.0;
                  return Container(
                    width: 300 * rippleVal,
                    height: 300 * rippleVal,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF4A7C59).withOpacity((1.0 - rippleVal) * 0.2),
                        width: 2,
                      ),
                    ),
                  );
                }),
                // Main Breathing Glow
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF4A7C59).withOpacity(0.3 * _animation.value),
                        const Color(0xFF4A7C59).withOpacity(0.1 * _animation.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                // Core Logo
                Container(
                  width: 150 * _animation.value,
                  height: 150 * _animation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF4A7C59).withOpacity(0.8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4A7C59).withOpacity(0.3),
                        blurRadius: 30 * _animation.value,
                        spreadRadius: 10 * _animation.value,
                      )
                    ],
                  ),
                  child: Center(
                    child: Opacity(
                      opacity: _animation.value.clamp(0.6, 1.0),
                      child: Image.asset(
                        'assets/logo_without_bg.png',
                        width: 90 * _animation.value,
                        height: 90 * _animation.value,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class FeatureLogoAnimation extends StatelessWidget {
  const FeatureLogoAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const BreathingCircle(),
          // Floating feature icons around the logo
          _FloatingFeatureIcon(
            icon: Icons.psychology_rounded, 
            label: "AI Coach", 
            angle: 0, 
            distance: 120,
            delayMs: 0,
          ),
          _FloatingFeatureIcon(
            icon: Icons.timer_rounded, 
            label: "Detox", 
            angle: 72, 
            distance: 125,
            delayMs: 500,
          ),
          _FloatingFeatureIcon(
            icon: Icons.nights_stay_rounded, 
            label: "Sleep", 
            angle: 144, 
            distance: 130,
            delayMs: 1000,
          ),
          _FloatingFeatureIcon(
            icon: Icons.spa_rounded, 
            label: "Meditate", 
            angle: 216, 
            distance: 125,
            delayMs: 1500,
          ),
          _FloatingFeatureIcon(
            icon: Icons.favorite_rounded, 
            label: "Health", 
            angle: 288, 
            distance: 120,
            delayMs: 2000,
          ),
        ],
      ),
    );
  }
}

class _FloatingFeatureIcon extends StatefulWidget {
  final IconData icon;
  final String label;
  final double angle; // In degrees
  final double distance;
  final int delayMs;

  const _FloatingFeatureIcon({
    required this.icon,
    required this.label,
    required this.angle,
    required this.distance,
    required this.delayMs,
  });

  @override
  State<_FloatingFeatureIcon> createState() => _FloatingFeatureIconState();
}

class _FloatingFeatureIconState extends State<_FloatingFeatureIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _floatAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 15.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 15.0, end: 0.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 50),
    ]).animate(_controller);

    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.repeat();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double rad = widget.angle * (math.pi / 180);
    
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (context, child) {
        final double currentDist = widget.distance + _floatAnim.value;
        return Transform.translate(
          offset: Offset(
            currentDist * math.cos(rad),
            currentDist * math.sin(rad),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A7C59).withOpacity(0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                  border: Border.all(color: const Color(0xFF4A7C59).withOpacity(0.1)),
                ),
                child: Icon(widget.icon, color: const Color(0xFF4A7C59), size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                widget.label,
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D4A3E).withOpacity(0.6),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DigitalShieldAnimation extends StatefulWidget {
  const DigitalShieldAnimation({super.key});

  @override
  State<DigitalShieldAnimation> createState() => _DigitalShieldAnimationState();
}

class _DigitalShieldAnimationState extends State<DigitalShieldAnimation> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _rotateController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Pulsating rings (The Shield)
          ...List.generate(3, (index) => _PulseRing(controller: _pulseController, index: index)),
          
          // 2. Distractions being pushed away
          _DistractionIcon(icon: Icons.camera_alt_rounded, angle: 30, controller: _pulseController),
          _DistractionIcon(icon: Icons.play_circle_fill_rounded, angle: 150, controller: _pulseController),
          _DistractionIcon(icon: Icons.message_rounded, angle: 270, controller: _pulseController),
          
          // 3. Central Stylized Phone
          Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(-0.1)
              ..rotateY(0.1),
            alignment: Alignment.center,
            child: Container(
              width: 80,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFF2D4A3E),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A7C59).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(10, 10),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.1),
                    blurRadius: 1,
                    offset: const Offset(-1, -1),
                  ),
                ],
                border: Border.all(color: Colors.white.withOpacity(0.1), width: 0.5),
              ),
              child: Center(
                child: Container(
                  width: 70,
                  height: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shield_rounded, color: const Color(0xFF4A7C59).withOpacity(0.5), size: 40),
                      const SizedBox(height: 8),
                      Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2))),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Orbital Guard Shard
          AnimatedBuilder(
            animation: _rotateController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotateController.value * 2 * math.pi,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: 250,
                    width: 250,
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 40,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A7C59).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF4A7C59), blurRadius: 10, spreadRadius: 2)
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          
          // 5. Particles (Representing digital noise clearing)
          const _ParticleEmitter(),
          
          // 6. Phased Label
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  String label = "Distraction";
                  if (_pulseController.value > 0.3) label = "Shielding";
                  if (_pulseController.value > 0.7) label = "Pure Focus";
                  
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A7C59).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF2D4A3E).withOpacity(0.5),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1.0,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  final AnimationController controller;
  final int index;
  const _PulseRing({required this.controller, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double progress = (controller.value + (index * 0.3)) % 1.0;
        return Container(
          width: 80 + (220 * progress),
          height: 80 + (220 * progress),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF4A7C59).withOpacity((1.0 - progress) * 0.25),
              width: 1.5,
            ),
            boxShadow: [
              if (progress < 0.5)
                BoxShadow(
                  color: const Color(0xFF4A7C59).withOpacity((1.0 - progress) * 0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
            ],
          ),
        );
      },
    );
  }
}

class _DistractionIcon extends StatelessWidget {
  final IconData icon;
  final double angle;
  final AnimationController controller;

  const _DistractionIcon({required this.icon, required this.angle, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double rad = angle * (math.pi / 180);
        // "Deflect" effect: icon moves towards center then bounces back
        double dist = 140.0;
        if (controller.value > 0.4 && controller.value < 0.8) {
          double p = (controller.value - 0.4) / 0.4;
          dist = 140.0 - (40 * math.sin(p * math.pi)); // Bounce
        }
        
        return Transform.translate(
          offset: Offset(dist * math.cos(rad), dist * math.sin(rad)),
          child: Opacity(
            opacity: 0.5,
            child: Icon(icon, color: const Color(0xFF2D4A3E).withOpacity(0.6), size: 28),
          ),
        );
      },
    );
  }
}

class _ParticleEmitter extends StatefulWidget {
  const _ParticleEmitter();

  @override
  State<_ParticleEmitter> createState() => _ParticleEmitterState();
}

class _ParticleEmitterState extends State<_ParticleEmitter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _controller.addListener(_updateParticles);
  }

  void _updateParticles() {
    if (_particles.length < 20 && _random.nextDouble() < 0.2) {
      _particles.add(_Particle(_random));
    }
    setState(() {
      _particles.removeWhere((p) => p.update());
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateParticles);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DetoxParticlePainter(_particles),
      size: Size.infinite,
    );
  }
}

class _Particle {
  late double x, y, vx, vy, life;
  final math.Random random;

  _Particle(this.random) {
    double angle = random.nextDouble() * 2 * math.pi;
    double speed = 1.0 + random.nextDouble() * 2.0;
    x = 0;
    y = 0;
    vx = math.cos(angle) * speed;
    vy = math.sin(angle) * speed;
    life = 1.0;
  }

  bool update() {
    x += vx;
    y += vy;
    life -= 0.02;
    return life <= 0;
  }
}

class _DetoxParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _DetoxParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4A7C59).withOpacity(0.5);
    for (var p in particles) {
      paint.color = const Color(0xFF4A7C59).withOpacity(p.life * 0.5);
      canvas.drawCircle(Offset(size.width / 2 + p.x, size.height / 2 + p.y), 2 * p.life, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AICoachMotionGraphic extends StatefulWidget {
  const AICoachMotionGraphic({super.key});

  @override
  State<AICoachMotionGraphic> createState() => _AICoachMotionGraphicState();
}

class _AICoachMotionGraphicState extends State<AICoachMotionGraphic> with TickerProviderStateMixin {
  late AnimationController _personaController;
  late AnimationController _chatController;

  @override
  void initState() {
    super.initState();
    _personaController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
    _chatController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _personaController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 420,
      width: double.infinity,
      child: Column(
        children: [
          const SizedBox(height: 30),
          // 1. Floating Profiles (Top)
          SizedBox(
            height: 90,
            child: _PersonaStream(controller: _personaController),
          ),
          
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 2. Central Premium Orb (Always present but subtle)
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CustomPaint(
                    painter: _OrbPainter(animationValue: _chatController.value),
                  ),
                ),
                
                // 3. Floating Chat Bubbles around the orb
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _AnimatedChatSnippet(controller: _chatController),
                ),
              ],
            ),
          ),
          
          // 4. Side-by-Side Premium Feature Buttons
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
            child: Row(
              children: [
                Expanded(
                  child: _FeaturePromoButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: "Text Chat",
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _FeaturePromoButton(
                    icon: Icons.graphic_eq_rounded,
                    label: "Voice Call",
                    color: const Color(0xFF4A7C59),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePromoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeaturePromoButton({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonaStream extends StatelessWidget {
  final AnimationController controller;
  const _PersonaStream({required this.controller});

  @override
  Widget build(BuildContext context) {
    final List<String> personas = [
      'assets/personas/elena.png',
      'assets/personas/liam.png',
      'assets/personas/ananya.png',
      'assets/personas/aarav.png',
      'assets/personas/priya.png',
      'assets/personas/sophie.png',
    ];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: List.generate(personas.length, (index) {
            final double basePos = (index / (personas.length - 1)) * 2 - 1; // -1 to 1
            final double horizontalOffset = basePos * 150;
            
            // vertical variance for "floating" effect
            final double verticalOffset = 15 * math.sin((controller.value * 2 * math.pi) + (index * 0.8));
            final double scale = 0.8 + 0.2 * math.cos((controller.value * 2 * math.pi) + (index * 0.8));
            
            return Transform.translate(
              offset: Offset(horizontalOffset, verticalOffset),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF4A7C59).withOpacity(0.4), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4A7C59).withOpacity(0.15), 
                        blurRadius: 12,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      personas[index], 
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFF4A7C59).withOpacity(0.1),
                        child: const Icon(Icons.person, color: Color(0xFF4A7C59), size: 24),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}



class _AnimatedChatSnippet extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedChatSnippet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double val = controller.value;
        return Column(
          children: [
            _SnippetBubble(
              text: "I'm having trouble sleeping...",
              isUser: true,
              visible: val > 0.1,
            ),
            const SizedBox(height: 12),
            _SnippetBubble(
              text: "Let's explore that center of calm together. Take a breath.",
              isUser: false,
              visible: val > 0.5,
            ),
          ],
        );
      },
    );
  }
}

class _SnippetBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final bool visible;

  const _SnippetBubble({required this.text, required this.isUser, required this.visible});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      opacity: visible ? 1.0 : 0.0,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: visible ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        builder: (context, val, child) {
          return Transform.scale(
            scale: 0.8 + (0.2 * val),
            child: Transform.translate(
              offset: Offset(0, 20 * (1.0 - val)),
              child: child,
            ),
          );
        },
        child: Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF4A7C59) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 4))
              ],
              border: Border.all(color: const Color(0xFF4A7C59).withOpacity(isUser ? 0 : 0.15)),
            ),
            child: Text(
              text,
              style: GoogleFonts.outfit(
                color: isUser ? Colors.white : const Color(0xFF2D4A3E),
                fontSize: 13,
                fontWeight: isUser ? FontWeight.normal : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractionPreview extends StatelessWidget {
  const _InteractionPreview();

  @override
  Widget build(BuildContext context) {
    return Container(); // Replaced by side-by-side buttons in main stack
  }
}

class _OrbPainter extends CustomPainter {
  final double animationValue;
  _OrbPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3.5;

    // Background Glow/Halo
    final haloPaint = Paint()
      ..color = const Color(0xFF4A7C59).withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, baseRadius + 20, haloPaint);

    for (int i = 0; i < 3; i++) {
      final p = (animationValue + (i * 0.33)) % 1.0;
      canvas.drawCircle(
        center,
        baseRadius + (p * 50),
        Paint()..color = const Color(0xFF4A7C59).withOpacity((1.0 - p) * 0.15)..style = PaintingStyle.stroke..strokeWidth = 1.5,
      );
    }

    // Gradient Orb
    final orbRadius = baseRadius + 6 * math.sin(animationValue * 2 * math.pi);
    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF4A7C59), Color(0xFF2D4A3E)],
          stops: [0.3, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: orbRadius))
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 12),
    );

    // Inner Glow
    canvas.drawCircle(
      center,
      orbRadius * 0.6,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withOpacity(0.4), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: orbRadius * 0.6)),
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class _SleepTransformationGraphic extends StatefulWidget {
  const _SleepTransformationGraphic();

  @override
  State<_SleepTransformationGraphic> createState() => _SleepTransformationGraphicState();
}

class _SleepTransformationGraphicState extends State<_SleepTransformationGraphic> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          // Background Glow (Dawn Palette)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.5,
                    colors: [
                      const Color(0xFFFFE4D6).withOpacity(0.4), // Soft Peach
                      const Color(0xFFE0F2FE).withOpacity(0.2), // Light Blue
                    ],
                    stops: [0.0, 1.0 - (_controller.value * 0.5)],
                  ),
                ),
              );
            },
          ),
          
          // Transformation Particles
          CustomPaint(
            painter: _SleepTransformationPainter(_controller),
            size: Size.infinite,
          ),
          
          // Result: The Moon (Enhanced)
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                double val = _controller.value;
                double moonAlpha = (val > 0.6) ? ((val - 0.6) / 0.4) : 0.0;
                double auraPulse = 1.0 + 0.1 * math.sin(val * 2 * math.pi * 2);
                
                return Opacity(
                  opacity: moonAlpha,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Moon Aura
                      Container(
                        width: 130 * auraPulse,
                        height: 130 * auraPulse,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFEF3C7).withOpacity(0.15 * moonAlpha),
                              blurRadius: 40,
                              spreadRadius: 20,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.1 * moonAlpha),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Phased Labels
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  String label = "Restless Mind";
                  if (_controller.value > 0.3) label = "Slowing Down";
                  if (_controller.value > 0.7) label = "Deep Recovery";
                  
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D4A3E).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF2D4A3E).withOpacity(0.5),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepTransformationPainter extends CustomPainter {
  final Animation<double> animation;
  _SleepTransformationPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final random = math.Random(42);
    final center = Offset(size.width / 2, size.height / 2);

    // Deep Sleep Stars
    if (t > 0.6) {
      final starAlpha = (t - 0.6) / 0.4;
      final starPaint = Paint()..color = const Color(0xFFFEF3C7).withOpacity(starAlpha * 0.4);
      for (int i = 0; i < 25; i++) {
        final x = (random.nextDouble() * size.width);
        final y = (random.nextDouble() * size.height * 0.6); // Stars in upper part
        final twinkle = 0.5 + 0.5 * math.sin(t * 12 + i);
        canvas.drawCircle(Offset(x, y), 1.2 * twinkle, starPaint);
      }
    }

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 40; i++) {
      double x, y, opacity;
      
      if (t < 0.6) {
        // Phase 1: Restless (Chaotic floating)
        final p = t / 0.6;
        final seed = i * 137.5;
        final xBase = (seed % 100) / 100 * size.width;
        final yBase = (seed * 11 % 100) / 100 * size.height;
        x = xBase + 20 * math.sin(p * 15 + i);
        y = yBase + 20 * math.cos(p * 15 + i);
        opacity = 0.5 * (1.0 - p * 0.3);
      } else {
        // Phase 2 & 3: Settling into Wave
        final p = (t - 0.6) / 0.4;
        final targetX = (i / 40) * size.width;
        // Rhythmic breathing wave
        final targetY = size.height - 100 + 15 * math.sin(t * 4 + (i * 0.4));
        
        // Start position for interpolation (end of phase 1)
        final seed = i * 137.5;
        final startX = ((seed % 100) / 100 * size.width) + 20 * math.sin(15 + i);
        final startY = ((seed * 11 % 100) / 100 * size.height) + 20 * math.cos(15 + i);
        
        x = startX + (targetX - startX) * p;
        y = startY + (targetY - startY) * p;
        opacity = 0.35 + (p * 0.35);
      }

      paint.color = Color.lerp(
        const Color(0xFF4A7C59).withOpacity(0.5),
        const Color(0xFFFEF3C7).withOpacity(0.8),
        t,
      )!.withOpacity(opacity);

      canvas.drawCircle(Offset(x, y), (i % 3 == 0 ? 3.0 : 1.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _BodyScanBreathingGraphic extends StatefulWidget {
  const _BodyScanBreathingGraphic();

  @override
  State<_BodyScanBreathingGraphic> createState() => _BodyScanBreathingGraphicState();
}

class _BodyScanBreathingGraphicState extends State<_BodyScanBreathingGraphic> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_EnergyParticle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _initParticles();
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < 150; i++) {
      _particles.add(_EnergyParticle(_random));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getInstruction(double val) {
    if (val < 0.2) return "Prepare Your Mind";
    if (val < 0.5) return "Inhale Awareness";
    if (val < 0.8) return "Exhale Tension";
    return "Complete Regulation";
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double val = _controller.value;
          double scanY = (val * 1.4 - 0.2); // Overshoot for smooth entry/exit
          double bodyPulse = 1.0 + 0.03 * math.sin(val * 2 * math.pi);

          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. Aurora Energy Background (Enhanced)
              CustomPaint(
                painter: _EnergyFieldPainter(val),
                size: Size.infinite,
              ),

              // 2. Holographic Body and Particles
              Transform.scale(
                scale: bodyPulse,
                child: CustomPaint(
                  painter: _HolographicBodyPainter(
                    particles: _particles,
                    scanY: scanY,
                    pulse: bodyPulse,
                  ),
                  size: const Size(220, 360),
                ),
              ),

              // 3. Central Heart/Core Pulse
              Positioned(
                top: 140,
                child: Container(
                  width: 15 * bodyPulse,
                  height: 15 * bodyPulse,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4A7C59).withOpacity(0.8),
                        blurRadius: 15 * bodyPulse,
                        spreadRadius: 5 * bodyPulse,
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Breathing Guide (Outer Expanding Circle)
              Container(
                width: 250 * bodyPulse,
                height: 250 * bodyPulse,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF4A7C59).withOpacity(0.15),
                    width: 2,
                  ),
                ),
              ),

              // 5. Instruction Label
              Positioned(
                top: 30,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    _getInstruction(val),
                    key: ValueKey(_getInstruction(val)),
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF2D4A3E),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              // 4. Progress Pulse (Bottom Indicator)
              Positioned(
                bottom: 30,
                child: Container(
                  height: 4,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: val,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A7C59),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF4A7C59).withOpacity(0.5), blurRadius: 4)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EnergyParticle {
  final double x; // Relative -0.5 to 0.5
  final double y; // Relative 0.0 to 1.0
  final double size;
  bool isCalmed = false;

  _EnergyParticle(math.Random rand)
      : x = rand.nextDouble() - 0.5,
        y = rand.nextDouble(),
        size = 1.0 + rand.nextDouble() * 2.0;
}

class _HolographicBodyPainter extends CustomPainter {
  final List<_EnergyParticle> particles;
  final double scanY;
  final double pulse;

  _HolographicBodyPainter({
    required this.particles,
    required this.scanY,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF2D4A3E).withOpacity(0.15);

    // Human Silhouette Sketch (Simplified Path)
    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.05); // Head top
    path.addOval(Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.12),
      width: size.width * 0.25,
      height: size.height * 0.15,
    ));
    
    // Torso
    path.moveTo(size.width * 0.5, size.height * 0.2);
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.25, size.width * 0.25, size.height * 0.5); // Left arm/side
    path.lineTo(size.width * 0.35, size.height * 0.95); // Left leg
    path.moveTo(size.width * 0.65, size.height * 0.95); // Right leg
    path.lineTo(size.width * 0.75, size.height * 0.5); 
    path.quadraticBezierTo(size.width * 0.8, size.height * 0.25, size.width * 0.5, size.height * 0.2); // Right side

    canvas.drawPath(path, bodyPaint);

    // Particles
    final stressPaint = Paint();
    final calmPaint = Paint();

    for (var p in particles) {
      double px = size.width / 2 + (p.x * size.width * 0.6);
      double py = p.y * size.height;

      // Determine state based on scan position
      // The scan "clears" stress. If scanY > p.y, then it's calm.
      bool currentlyCalmed = scanY > p.y;
      
      if (currentlyCalmed) {
        calmPaint.color = const Color(0xFF4A7C59).withOpacity(0.7); // Emerald
        canvas.drawCircle(Offset(px, py), p.size, calmPaint);
      } else {
        stressPaint.color = Colors.orange.withOpacity(0.25); // Soft stress
        canvas.drawCircle(Offset(px, py), p.size, stressPaint);
      }
    }

    // Scan Line
    if (scanY > 0 && scanY < 1) {
      final linePaint = Paint()
        ..shader = LinearGradient(
          colors: [Colors.transparent, const Color(0xFF4A7C59).withOpacity(0.5), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, size.height * scanY - 2, size.width, 4));
      
      canvas.drawRect(Rect.fromLTWH(0, size.height * scanY - 1, size.width, 2), linePaint);

      // Glow under scan line (Sage glow)
      final glowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF4A7C59).withOpacity(0.2), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, size.height * scanY, size.width, 40));
      
      canvas.drawRect(Rect.fromLTWH(size.width * 0.1, size.height * scanY, size.width * 0.8, 20), glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HolographicBodyPainter oldDelegate) => true;
}

class _EnergyFieldPainter extends CustomPainter {
  final double anim;
  _EnergyFieldPainter(this.anim);

  @override
  void paint(Canvas canvas, Size size) {
    final auraPaint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    
    final Rect rect = Offset.zero & size;
    final h = size.height;
    final w = size.width;

    // Layered Aurora Waves
    for (int i = 0; i < 3; i++) {
        final double p = (anim + (i * 0.33)) % 1.0;
        final double waveW = w * (0.8 + 0.4 * math.sin(p * 2 * math.pi));
        
        auraPaint.shader = LinearGradient(
          colors: [
            const Color(0xFF4A7C59).withOpacity(0.0),
            const Color(0xFF4A7C59).withOpacity(0.15 * (1.0 - p)),
            const Color(0xFF2D4A3E).withOpacity(0.1 * (1.0 - p)),
            const Color(0xFF4A7C59).withOpacity(0.0),
          ],
          stops: const [0.0, 0.4, 0.6, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect);

        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5 + 40 * math.sin(anim * 2 * math.pi + i), h * 0.5),
            width: waveW,
            height: h * 0.7,
          ),
          auraPaint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CelebrationParticles extends StatefulWidget {
  const _CelebrationParticles();

  @override
  State<_CelebrationParticles> createState() => _CelebrationParticlesState();
}

class _CelebrationParticlesState extends State<_CelebrationParticles> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CelebrationParticlePainter(_controller),
      size: Size.infinite,
    );
  }
}

class _CelebrationParticlePainter extends CustomPainter {
  final Animation<double> animation;
  _CelebrationParticlePainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4A7C59).withOpacity(0.4);
    for (int i = 0; i < 20; i++) {
      double x = (i * 555 % 100) / 100 * size.width;
      double y = ((i * 777 + animation.value * 200) % 100) / 100 * size.height;
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
