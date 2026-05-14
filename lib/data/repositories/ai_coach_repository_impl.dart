import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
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

  Map<String, String> _getHeaders() {
    return {'Content-Type': 'application/json'};
  }

  @override
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'status': 'unhealthy'};
    } catch (_) {
      return {'status': 'offline'};
    }
  }

  @override
  Future<Map<String, dynamic>> chat({
    required String message,
    String? conversationId,
    String? language,
    String? systemPrompt,
    Map<String, dynamic>? wellbeing,
  }) async {
    debugPrint('AICoachRepository: POST to $baseUrl/chat');
    final body = {
      'message': message,
      'conversation_id': conversationId,
      'language': language,
      'system_prompt': systemPrompt,
      'wellbeing': wellbeing,
    }..removeWhere((key, value) => value == null);

    final response = await client.post(
      Uri.parse('$baseUrl/chat'),
      headers: _getHeaders(),
      body: jsonEncode(body),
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
    String? language,
    String? systemPrompt,
    Map<String, dynamic>? wellbeing,
  }) async {
    debugPrint('AICoachRepository: POST to $baseUrl/voice-chat');
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/voice-chat'));

    request.fields['voice'] = voice;
    if (conversationId != null) {
      request.fields['conversation_id'] = conversationId;
    }
    if (language != null) {
      request.fields['language'] = language;
    }
    if (systemPrompt != null) {
      request.fields['system_prompt'] = systemPrompt;
    }
    if (wellbeing != null) {
      request.fields['wellbeing_json'] = jsonEncode(wellbeing);
    }

    request.files.add(
      await http.MultipartFile.fromPath('audio', audioFile.path),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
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
      headers: _getHeaders(),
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
      final List<dynamic> voices = data['voices'] ?? [];
      return voices.map((v) => v['preset_id'].toString()).toList();
    } else {
      throw Exception('Failed to fetch voices');
    }
  }

  @override
  Future<List<ChatHistoryItem>> getConversations() async {
    final response = await client.get(
      Uri.parse('$baseUrl/conversations'),
      headers: _getHeaders(),
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      List<dynamic> data;
      if (decoded is Map && decoded.containsKey('conversations')) {
        data = decoded['conversations'];
      } else if (decoded is List) {
        data = decoded;
      } else {
        data = [];
      }
      return data.map((item) => ChatHistoryItem.fromMap(item)).toList();
    } else {
      throw Exception('Failed to fetch conversations');
    }
  }

  @override
  Future<List<ChatMessage>> getConversationMessages(String conversationId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/conversations/$conversationId/messages'),
      headers: _getHeaders(),
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      List<dynamic> data;
      if (decoded is Map && decoded.containsKey('messages')) {
        data = decoded['messages'];
      } else if (decoded is List) {
        data = decoded;
      } else {
        data = [];
      }
      return data.map((item) => ChatMessage.fromMap(item)).toList();
    } else {
      throw Exception('Failed to fetch conversation messages');
    }
  }

  @override
  Future<List<int>> getMeditationAudio(String text, String voice) async {
    final response = await client.post(
      Uri.parse('$baseUrl/meditation/audio'),
      headers: _getHeaders(),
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
