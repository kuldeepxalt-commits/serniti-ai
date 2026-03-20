import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../data/models/ai_coach_model.dart';
import '../../domain/repositories/ai_coach_repository.dart';

class AICoachRepositoryImpl implements AICoachRepository {
  final String baseUrl;
  final http.Client client;

  AICoachRepositoryImpl({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  @override
  Future<Map<String, dynamic>> chat({
    required String message,
    String? conversationId,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': message,
        'conversation_id': conversationId,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to send message: ${response.body}');
    }
  }

  @override
  Future<Map<String, dynamic>> voiceChat({
    required File audioFile,
    required String voice,
    String? conversationId,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/voice-chat'));
    request.fields['voice'] = voice;
    if (conversationId != null) {
      request.fields['conversation_id'] = conversationId;
    }
    request.files.add(
      await http.MultipartFile.fromPath('audio', audioFile.path),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      // In voice-chat, the MP3 is returned in the body, and data in headers
      return {
        'audio_bytes': response.bodyBytes,
        'transcribed_text': response.headers['x-transcribed-text'],
        'ai_response': response.headers['x-ai-response'],
        'conversation_id': response.headers['x-conversation-id'],
      };
    } else {
      throw Exception('Voice chat failed: ${response.body}');
    }
  }

  @override
  Future<MeditationResponse> generateMeditation({
    required int duration,
    required String focus,
    required String voice,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/meditation'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'duration': duration,
        'focus': focus,
        'voice': voice,
      }),
    );

    if (response.statusCode == 200) {
      return MeditationResponse.fromMap(jsonDecode(response.body));
    } else {
      throw Exception('Failed to generate meditation: ${response.body}');
    }
  }

  @override
  Future<List<String>> getVoices() async {
    final response = await client.get(Uri.parse('$baseUrl/voices'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<String>.from(data['voices'] ?? []);
    } else {
      throw Exception('Failed to fetch voices');
    }
  }

  @override
  Future<List<ChatHistoryItem>> getConversations(String userId) async {
    final response = await client.get(Uri.parse('$baseUrl/conversations?user_id=$userId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => ChatHistoryItem.fromMap(item)).toList();
    } else {
      throw Exception('Failed to fetch conversations');
    }
  }

  @override
  Future<List<int>> getMeditationAudio(String text, String voice) async {
    final response = await client.post(
      Uri.parse('$baseUrl/meditation/audio'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'voice': voice,
      }),
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to fetch meditation audio');
    }
  }
}
