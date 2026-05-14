import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../../core/theme/app_design_system.dart';
import 'ai_coach_provider.dart';
import '../auth/auth_provider.dart';
import '../../data/models/ai_coach_model.dart';

class UnifiedCoachScreen extends StatefulWidget {
  const UnifiedCoachScreen({super.key});

  @override
  State<UnifiedCoachScreen> createState() => _UnifiedCoachScreenState();
}

class _UnifiedCoachScreenState extends State<UnifiedCoachScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _orbController;
  late AnimationController _voiceTransitionController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _voiceTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userName = auth.currentUser?.email.split('@')[0] ?? "Friend";
      context.read<AICoachProvider>().initializeChat(userName);
      
      // If we entered in voice mode, sync the transition controller
      if (context.read<AICoachProvider>().isVoiceMode) {
        _voiceTransitionController.value = 1.0;
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _orbController.dispose();
    _voiceTransitionController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleVoiceToggle() {
    final coach = context.read<AICoachProvider>();
    final newMode = !coach.isVoiceMode;
    coach.setVoiceMode(newMode);
    
    if (newMode) {
      _voiceTransitionController.forward();
    } else {
      _voiceTransitionController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<AICoachProvider>();
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Deep Premium Navy
      body: Stack(
        children: [
          // Background Decor (Subtle flow)
          _buildBackground(),
          
          Column(
            children: [
              _buildAppBar(context, coach),
              Expanded(
                child: Stack(
                  children: [
                    // Chat History (Text Mode)
                    _buildChatList(coach),
                    
                    // Immersive Voice Overlay
                    _buildVoiceOverlay(coach),
                  ],
                ),
              ),
              _buildBottomBar(coach),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E1E3F),
              Color(0xFF0F172A),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AICoachProvider coach) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 16, left: 16, right: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            backgroundImage: coach.selectedPersona != null ? AssetImage(coach.selectedPersona!.imagePath) : null,
            backgroundColor: Colors.blue.withValues(alpha: 0.2),
            radius: 20,
            child: coach.selectedPersona == null ? const Icon(Icons.psychology_outlined, color: Colors.blue) : null,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                coach.selectedPersona?.name ?? "AI Coach",
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                coach.isLoading ? "Typing..." : "Online",
                style: GoogleFonts.outfit(color: Colors.blue.shade300, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          _buildVoiceToggleIcon(coach),
        ],
      ),
    );
  }

  Widget _buildVoiceToggleIcon(AICoachProvider coach) {
    return GestureDetector(
      onTap: _handleVoiceToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: coach.isVoiceMode ? Colors.blue : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: coach.isVoiceMode ? Colors.blue : Colors.white24),
        ),
        child: Row(
          children: [
            Icon(
              coach.isVoiceMode ? Icons.chat_bubble_rounded : Icons.graphic_eq_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              coach.isVoiceMode ? "CHAT" : "VOICE",
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList(AICoachProvider coach) {
    return FadeTransition(
      opacity: ReverseAnimation(_voiceTransitionController),
      child: IgnorePointer(
        ignoring: coach.isVoiceMode,
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          itemCount: coach.messages.length + (coach.isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == coach.messages.length) {
              return _buildTypingIndicator();
            }
            final message = coach.messages[index];
            return _buildMessageBubble(message);
          },
        ),
      ),
    );
  }

  Widget _buildVoiceOverlay(AICoachProvider coach) {
    return FadeTransition(
      opacity: _voiceTransitionController,
      child: IgnorePointer(
        ignoring: !coach.isVoiceMode,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            _buildOrbAnimation(coach),
            const SizedBox(height: 48),
            Text(
              coach.isRecording ? "Listening..." : (coach.isLoading ? "Thinking..." : "Listening for you..."),
              style: GoogleFonts.outfit(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                coach.lastAIResponse ?? "Tap and hold the mic to speak with your coach.",
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16, height: 1.5),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrbAnimation(AICoachProvider coach) {
    return AnimatedBuilder(
      animation: _orbController,
      builder: (context, child) {
        return Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.2),
                blurRadius: 100,
                spreadRadius: 20,
              ),
            ],
          ),
          child: CustomPaint(
            painter: OrbPainter(
              animationValue: _orbController.value,
              isRecording: coach.isRecording,
              isLoading: coach.isLoading,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          color: message.isUser ? Colors.blue.shade600 : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(message.isUser ? 20 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 20),
          ),
          border: Border.all(color: message.isUser ? Colors.blue.shade400 : Colors.white12),
        ),
        child: Text(
          message.text,
          style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, height: 1.4),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        "AI is thinking...",
        style: GoogleFonts.outfit(color: Colors.white38, fontSize: 13, fontStyle: FontStyle.italic),
      ),
    );
  }

  Widget _buildBottomBar(AICoachProvider coach) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: coach.isVoiceMode ? _buildVoiceControl(coach) : _buildChatInput(coach),
    );
  }

  Widget _buildChatInput(AICoachProvider coach) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white12),
            ),
            child: TextField(
              controller: _messageController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Message...",
                hintStyle: TextStyle(color: Colors.white38),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: _handleSend,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceControl(AICoachProvider coach) {
    return Center(
      child: GestureDetector(
        onLongPressStart: (_) => coach.startRecording(),
        onLongPressEnd: (_) => coach.stopRecording(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: coach.isRecording ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: coach.isRecording ? Colors.red.shade600 : Colors.blue.shade600,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (coach.isRecording ? Colors.red : Colors.blue).withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  coach.isRecording ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              coach.isRecording ? "Release to Send" : "Hold to Speak",
              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSend() {
    final text = _messageController.text;
    if (text.trim().isNotEmpty) {
      context.read<AICoachProvider>().sendMessage(text);
      _messageController.clear();
      _scrollToBottom();
    }
  }
}

class OrbPainter extends CustomPainter {
  final double animationValue;
  final bool isRecording;
  final bool isLoading;

  OrbPainter({
    required this.animationValue,
    required this.isRecording,
    required this.isLoading,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    final paint = Paint()..shader = const RadialGradient(
      colors: [Colors.blue, Colors.purple, Colors.transparent],
    ).createShader(Rect.fromCircle(center: center, radius: baseRadius * 2));

    for (int i = 0; i < 3; i++) {
      final waveValue = (animationValue + i / 3) % 1.0;
      final waveRadius = baseRadius + (isRecording ? 30 : 10) * math.sin(waveValue * 2 * math.pi);
      final opacity = (1.0 - waveValue) * 0.3;
      
      canvas.drawCircle(
        center,
        baseRadius + waveValue * 50,
        Paint()..color = Colors.blue.withValues(alpha: opacity)..style = PaintingStyle.stroke..strokeWidth = 2,
      );
    }

    // Main central orb
    final orbRadius = baseRadius + (isRecording ? 15 : 5) * math.sin(animationValue * 2 * math.pi);
    canvas.drawCircle(
      center,
      orbRadius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade300,
            Colors.purple.shade400,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: orbRadius))
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 10),
    );
  }

  @override
  bool shouldRepaint(covariant OrbPainter oldDelegate) => true;
}
