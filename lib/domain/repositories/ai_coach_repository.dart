import 'dart:io';
import '../../data/models/ai_coach_model.dart';

abstract class AICoachRepository {
  Future<Map<String, dynamic>> checkHealth();

  Future<Map<String, dynamic>> chat({
    required String message,
    String? conversationId,
    String? language,
    String? systemPrompt,
    Map<String, dynamic>? wellbeing,
  });

  Future<Map<String, dynamic>> voiceChat({
    required File audioFile,
    required String voice,
    String? conversationId,
    String? language,
    String? systemPrompt,
    Map<String, dynamic>? wellbeing,
  });

  Future<MeditationResponse> generateMeditation({
    required int duration,
    required String focus,
    required String voice,
  });

  Future<List<String>> getVoices();

  Future<List<ChatHistoryItem>> getConversations();

  Future<List<ChatMessage>> getConversationMessages(String conversationId);

  Future<List<int>> getMeditationAudio(String text, String voice);
}
