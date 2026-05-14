
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'] ?? '',
      isUser: map['isUser'] ?? false,
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}

class ChatHistoryItem {
  final String conversationId;
  final String title;
  final String lastMessage;
  final DateTime timestamp;

  ChatHistoryItem({
    required this.conversationId,
    required this.title,
    required this.lastMessage,
    required this.timestamp,
  });

  factory ChatHistoryItem.fromMap(Map<String, dynamic> map) {
    return ChatHistoryItem(
      conversationId: map['conversation_id'] ?? '',
      title: map['title'] ?? 'New Conversation',
      lastMessage: map['last_message'] ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}

class MeditationResponse {
  final String meditationText;
  final int duration;
  final String focus;
  final bool hasAudio;

  MeditationResponse({
    required this.meditationText,
    required this.duration,
    required this.focus,
    required this.hasAudio,
  });

  factory MeditationResponse.fromMap(Map<String, dynamic> map) {
    return MeditationResponse(
      meditationText: map['meditation_text'] ?? '',
      duration: map['duration'] ?? 10,
      focus: map['focus'] ?? 'general',
      hasAudio: map['has_audio'] ?? false,
    );
  }
}

class VoicePreset {
  final String id;
  final String label;

  VoicePreset({
    required this.id,
    required this.label,
  });

  factory VoicePreset.fromMap(String id) {
    // Simple mapping for display labels if needed
    String label = id.split('_').map((e) => e[0].toUpperCase() + e.substring(1)).join(' ');
    return VoicePreset(id: id, label: label);
  }
}

enum SessionType { chat, voice }

class CoachingSession {
  final String id;
  final String personaId;
  final String personaName;
  final String lastMessage;
  final DateTime timestamp;
  final SessionType type;
  final int durationMinutes;

  CoachingSession({
    required this.id,
    required this.personaId,
    required this.personaName,
    required this.lastMessage,
    required this.timestamp,
    required this.type,
    this.durationMinutes = 0,
  });
}
