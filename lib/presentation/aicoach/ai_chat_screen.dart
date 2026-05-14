import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_design_system.dart';
import 'ai_coach_provider.dart';
import '../auth/auth_provider.dart';
import '../../data/models/ai_coach_model.dart';
import '../calm/breathing_screen.dart';
import '../calm/kaleidoscope_screen.dart';
import '../calm/sound_library_screen.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background Decor
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).primaryColor.withValues(alpha: 0.05),
                    Theme.of(context).scaffoldBackgroundColor,
                    Theme.of(context).primaryColor.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              ),
            ),
          ),
          
          Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: Consumer<AICoachProvider>(
                  builder: (context, coach, child) {
                    final messages = coach.messages;
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      itemCount: messages.length + (coach.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          return _buildTypingIndicator();
                        }
                        final message = messages[index];
                        return _buildMessageBubble(message);
                      },
                    );
                  },
                ),
              ),
              _buildSuggestionChips(),
              _buildInputArea(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final coach = context.watch<AICoachProvider>();
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 16, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.8),
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.7), size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          coach.selectedPersona != null
              ? CircleAvatar(
                  backgroundImage: AssetImage(coach.selectedPersona!.imagePath),
                  radius: 18,
                )
              : CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                  radius: 18,
                  child: Icon(Icons.psychology_rounded, color: Theme.of(context).primaryColor, size: 20),
                ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                coach.selectedPersona?.name ?? "Wellness Coach",
                style: AppDesignSystem.h3(context),
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: coach.isServerOnline ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    coach.isServerOnline ? "Service Online" : "Service Offline",
                    style: AppDesignSystem.caption(context).copyWith(
                      color: coach.isServerOnline ? Colors.green : Colors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // Language Toggle
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildLangBtn("en", "EN", coach),
                _buildLangBtn("hi", "HI", coach),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLangBtn(String code, String label, AICoachProvider coach) {
    final isSelected = coach.selectedLanguage == code;
    return GestureDetector(
      onTap: () => coach.setSelectedLanguage(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.4),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final coach = context.read<AICoachProvider>();
    return Column(
      crossAxisAlignment: message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            message.isUser ? "You" : (coach.selectedPersona?.name ?? "Serenity Coach"),
            style: GoogleFonts.outfit(
              color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: AppDesignSystem.kSpace24),
          padding: const EdgeInsets.all(AppDesignSystem.kSpace16),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
          decoration: BoxDecoration(
            color: message.isUser 
                ? Theme.of(context).primaryColor
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(message.isUser ? 20 : 4),
              bottomRight: Radius.circular(message.isUser ? 4 : 20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: message.isUser 
                  ? Theme.of(context).primaryColor.withValues(alpha: 0.1) 
                  : Theme.of(context).primaryColor.withValues(alpha: 0.05),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormattedText(message.text, message.isUser),
              if (!message.isUser && _shouldShowActions(message.text)) ...[
                const SizedBox(height: 16),
                _buildActionButtons(message.text),
              ],
            ],
          ),
        ),
      ],
    );
  }

  bool _shouldShowActions(String text) {
    final lower = text.toLowerCase();
    return lower.contains("breathing") || lower.contains("kaleidoscope") || lower.contains("frequency");
  }

  Widget _buildActionButtons(String text) {
    final lower = text.toLowerCase();
    return Wrap(
      spacing: 8,
      children: [
        if (lower.contains("breathing"))
          _buildTinyAction("Start Breathing", Icons.air_rounded, () {
            // Navigation to breathing screen is handled in detox dashboard logic usually
            // For now, use the same logic if possible or direct import
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BreathingScreen()));
          }),
        if (lower.contains("kaleidoscope"))
          _buildTinyAction("Kaleidoscope", Icons.blur_on_rounded, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const KaleidoscopeScreen()));
          }),
        if (lower.contains("frequency"))
          _buildTinyAction("Healing Sounds", Icons.music_note_rounded, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SoundLibraryScreen()));
          }),
      ],
    );
  }

  Widget _buildTinyAction(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).primaryColor, size: 14),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.outfit(color: Theme.of(context).primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "AI is thinking...",
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormattedText(String text, bool isUser) {
    // Simple bold and bullet point handling
    final style = GoogleFonts.outfit(
      color: isUser ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
      fontSize: 15,
      height: 1.5,
    );

    // If no bold or bullets, just return normal Text
    if (!text.contains('**') && !text.contains('\n-')) {
      return Text(text, style: style);
    }

    final children = <TextSpan>[];
    final parts = text.split('**');
    
    for (var i = 0; i < parts.length; i++) {
      if (i % 2 == 1) {
        children.add(TextSpan(
          text: parts[i],
          style: style.copyWith(fontWeight: FontWeight.bold),
        ));
      } else {
        children.add(TextSpan(text: parts[i], style: style));
      }
    }

    return RichText(
      text: TextSpan(children: children, style: style),
    );
  }

  Widget _buildSuggestionChips() {
    final chips = [
      {"label": "5-min reset", "icon": Icons.timer_outlined},
      {"label": "I'm feeling anxious", "icon": Icons.sentiment_dissatisfied},
      {"label": "Help me sleep", "icon": Icons.bedtime_outlined},
      {"label": "Digital detox tips", "icon": Icons.phonelink_erase},
    ];

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: chips.length,
        itemBuilder: (context, index) {
          final chip = chips[index];
          return GestureDetector(
            onTap: () {
              _messageController.text = chip['label'] as String;
              _handleSend();
            },
            child: Container(
              margin: const EdgeInsets.only(right: AppDesignSystem.kSpace8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppDesignSystem.kRadiusCircular),
                border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  Icon(chip['icon'] as IconData, size: 14, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    chip['label'] as String,
                    style: AppDesignSystem.bodyMedium(context).copyWith(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: AppDesignSystem.kSpace20,
        right: AppDesignSystem.kSpace20,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppDesignSystem.kSpace24,
        top: AppDesignSystem.kSpace12,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.05))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.1)),
              ),
              child: TextField(
                controller: _messageController,
                style: GoogleFonts.outfit(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: "Ask Serenity anything...",
                  hintStyle: GoogleFonts.outfit(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.4),
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _handleSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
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

  @override
  void initState() {
    super.initState();
    // Initialize chat with user name
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userName = auth.currentUser?.email.split('@')[0] ?? "Friend";
      context.read<AICoachProvider>().initializeChat(userName);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
