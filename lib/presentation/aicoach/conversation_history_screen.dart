import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'ai_coach_provider.dart';
import '../../data/models/ai_coach_model.dart';
import '../auth/auth_provider.dart';
import 'ai_chat_screen.dart';
import 'ai_voice_coach_screen.dart';

class ConversationHistoryScreen extends StatefulWidget {
  const ConversationHistoryScreen({super.key});

  @override
  State<ConversationHistoryScreen> createState() => _ConversationHistoryScreenState();
}

class _ConversationHistoryScreenState extends State<ConversationHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.userId;
      if (userId != null) {
        context.read<AICoachProvider>().loadConversations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Conversation History",
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<AICoachProvider>(
        builder: (context, coach, child) {
          final history = coach.history;

          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 64, color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 16),
                  Text(
                    "Your coaching history will appear here.",
                    style: GoogleFonts.outfit(color: Colors.white30, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final session = history[index];
              final persona = coach.availablePersonas.firstWhere((p) => p.id == session.personaId, orElse: () => coach.availablePersonas.first);
              
              return GestureDetector(
                onTap: () async {
                  await coach.openConversation(session);
                  if (!context.mounted) return;
                  
                  if (session.type == SessionType.voice) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AIVoiceCoachScreen()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AIChatScreen()),
                    );
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            persona.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  session.personaName,
                                  style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                Icon(
                                  session.type == SessionType.voice ? Icons.graphic_eq_rounded : Icons.chat_bubble_outline_rounded,
                                  color: session.type == SessionType.voice ? const Color(0xFF818CF8) : const Color(0xFF34D399),
                                  size: 16,
                                ),
                              ],
                            ),
                            Text(
                              persona.specialization,
                              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              session.lastMessage,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14, height: 1.3),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 12, color: Colors.white24),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDate(session.timestamp),
                                  style: GoogleFonts.outfit(color: Colors.white24, fontSize: 11),
                                ),
                                if (session.type == SessionType.voice) ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.timer_outlined, size: 12, color: Colors.white24),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${session.durationMinutes} mins session",
                                    style: GoogleFonts.outfit(color: Colors.white24, fontSize: 11),
                                  ),
                                ],
                              ],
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
        },
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    if (diff.inDays < 7) return "${diff.inDays}d ago";
    return "${dt.day}/${dt.month}/${dt.year}";
  }
}
