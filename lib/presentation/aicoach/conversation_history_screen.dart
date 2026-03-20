import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import 'ai_coach_provider.dart';
import 'ai_chat_screen.dart';
import '../auth/auth_provider.dart';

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
        context.read<AICoachProvider>().loadConversations(userId);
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
          // Note: In the actual implementation, the provider would have a list of historical sessions.
          // For now, we'll show a "No history yet" placeholder or a mock list.
          
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded, size: 64, color: Colors.white.withOpacity(0.1)),
                const SizedBox(height: 16),
                Text(
                  "Your coaching history will appear here.",
                  style: GoogleFonts.outfit(color: Colors.white30, fontSize: 16),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.detoxPrimary.withOpacity(0.1),
                    side: BorderSide(color: AppColors.detoxPrimary.withOpacity(0.3)),
                  ),
                  child: Text("Go Back", style: GoogleFonts.outfit(color: AppColors.detoxPrimary)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
