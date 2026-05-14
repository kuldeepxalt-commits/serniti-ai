import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class WimHofBreathingScreen extends StatefulWidget {
  const WimHofBreathingScreen({super.key});

  @override
  State<WimHofBreathingScreen> createState() => _WimHofBreathingScreenState();
}

class _WimHofBreathingScreenState extends State<WimHofBreathingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _breathCount = 0;
  String _phase = "PREPARE";
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.forward) {
        setState(() {
          _phase = "IN";
          _breathCount++;
          if (_breathCount > 30) {
            _isRunning = false;
            _controller.stop();
            _phase = "HOLD";
          }
        });
        HapticFeedback.lightImpact();
      } else if (status == AnimationStatus.reverse) {
        setState(() => _phase = "OUT");
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _breathCount = 0;
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _phase = "PAUSED";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          _buildBackgroundGradient(),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildBreathCounter(),
                      const SizedBox(height: 60),
                      _buildBreathingCircle(),
                      const SizedBox(height: 60),
                      _buildInstructions(),
                    ],
                  ),
                ),
                _buildStartButton(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Text("OXYGENATE", style: GoogleFonts.outfit(color: Colors.blueAccent.withValues(alpha: 0.5), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 4)),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  Widget _buildBackgroundGradient() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
      ),
    );
  }

  Widget _buildBreathCounter() {
    return Column(
      children: [
        Text(
          _phase == "HOLD" ? "RETAINING" : "ACTIVE BREATHS",
          style: GoogleFonts.outfit(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        const SizedBox(height: 8),
        Text(
          _phase == "HOLD" ? "1:30" : "$_breathCount / 30",
          style: GoogleFonts.outfit(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildBreathingCircle() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.4);
        final opacity = 0.2 + (_controller.value * 0.3);
        
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220 * scale,
              height: 220 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withValues(alpha: opacity),
              ),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Colors.lightBlueAccent, Colors.blueAccent]),
                boxShadow: [
                  BoxShadow(color: Colors.blueAccent.withValues(alpha: 0.5), blurRadius: 40, spreadRadius: 10),
                ],
              ),
              child: Center(
                child: Text(
                  _phase,
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInstructions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Text(
        "Fully in, let it go. Create a wave-like motion from belly up to chest.",
        textAlign: TextAlign.center,
        style: GoogleFonts.outfit(color: Colors.white38, fontSize: 13, height: 1.5),
      ),
    );
  }

  Widget _buildStartButton() {
    return GestureDetector(
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 20),
        decoration: BoxDecoration(
          color: _isRunning ? Colors.white.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Text(
          _isRunning ? "STOP SESSION" : "START SESSION",
          style: GoogleFonts.outfit(
            color: _isRunning ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
