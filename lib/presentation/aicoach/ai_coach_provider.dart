import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/ai_coach_model.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import '../auth/auth_provider.dart';
import '../detox/detox_provider.dart';
import '../../data/models/ai_persona_model.dart';

class AICoachProvider with ChangeNotifier {
  final AICoachRepository _repository;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();

  AICoachProvider({required AICoachRepository repository}) : _repository = repository {
    _startHealthCheckTimer();
  }

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  List<CoachingSession> _history = [];
  List<CoachingSession> get history => _history;
  
  bool _initialized = false;
  DetoxProvider? _detoxProvider;

  String? _conversationId;
  String? get conversationId => _conversationId;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isServerOnline = false;
  bool get isServerOnline => _isServerOnline;

  String _selectedLanguage = 'en';
  String get selectedLanguage => _selectedLanguage;

  String _selectedVoice = 'female_default';
  String get selectedVoice => _selectedVoice;

  List<String> _availableVoices = ['female_default', 'male_soft', 'female_warm', 'male_calm'];
  List<String> get availableVoices => _availableVoices;

  String? _lastTranscript;
  String? get lastTranscript => _lastTranscript;

  String? _lastAIResponse;
  String? get lastAIResponse => _lastAIResponse;

  bool _isSpeakerOn = true;
  bool get isSpeakerOn => _isSpeakerOn;

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  bool _isVoiceMode = false;
  bool get isVoiceMode => _isVoiceMode;

  AiPersona? _selectedPersona;
  AiPersona? get selectedPersona => _selectedPersona ?? defaultPersonas.first;

  List<AiPersona> get availablePersonas => defaultPersonas;

  void selectPersona(AiPersona persona) {
    _selectedPersona = persona;
    _selectedVoice = persona.voiceId;
    _selectedLanguage = persona.languageCode.split('-').first;
    notifyListeners();
  }

  void setVoiceMode(bool value) {
    _isVoiceMode = value;
    notifyListeners();
  }

  Timer? _healthCheckTimer;

  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    _audioPlayer.setVolume(_isSpeakerOn ? 1.0 : 0.0);
    notifyListeners();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  void setSelectedVoice(String voice) {
    _selectedVoice = voice;
    notifyListeners();
  }

  void setSelectedLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void updateDependencies(AuthProvider auth, DetoxProvider detox) {
    _detoxProvider = detox;
    if (auth.currentUser != null) {
      loadConversations();
    }
  }

  void _startHealthCheckTimer() {
    _healthCheckTimer?.cancel();
    checkServerHealth();
    _healthCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) => checkServerHealth());
  }

  Future<void> checkServerHealth() async {
    try {
      final health = await _repository.checkHealth();
      _isServerOnline = health['status'] == 'healthy';
    } catch (_) {
      _isServerOnline = false;
    }
    notifyListeners();
  }

  Future<void> initializeChat(String userName) async {
    if (_initialized) return;
    _initialized = true;
    _messages.add(ChatMessage(
      text: "Hello $userName! I'm your Personal AI Wellness Coach. How are you feeling today? I'm here to support your mental wellbeing and help you stay mindful.",
      isUser: false,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> fetchVoices() async {
    try {
      _availableVoices = await _repository.getVoices();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching voices: $e");
    }
  }

  Future<void> loadConversations() async {
    try {
      final items = await _repository.getConversations();
      
      _history = items.map((item) {
        // Try to find persona by name in the session title
        final persona = availablePersonas.firstWhere(
          (p) => item.title.contains(p.name),
          orElse: () => availablePersonas.first,
        );

        return CoachingSession(
          id: item.conversationId,
          personaId: persona.id,
          personaName: persona.name,
          lastMessage: item.lastMessage,
          timestamp: item.timestamp,
          // Infer type from title if possible, default to chat
          type: item.title.toLowerCase().contains('voice') ? SessionType.voice : SessionType.chat,
        );
      }).toList();

      if (_history.isEmpty) {
        // Fallback to sample data for first-time experience
        _history = [
          CoachingSession(
            id: 'sample_1',
            personaId: 'aarav',
            personaName: 'Aarav',
            lastMessage: 'Let\'s focus on your breath and release the workplace tension.',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            type: SessionType.voice,
            durationMinutes: 12,
          ),
          CoachingSession(
            id: 'sample_2',
            personaId: 'ananya',
            personaName: 'Ananya',
            lastMessage: 'You showed great emotional resilience today. How are you feeling now?',
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            type: SessionType.chat,
          ),
        ];
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading conversations: $e");
    }
  }

  Future<void> openConversation(CoachingSession session) async {
    _conversationId = session.id;
    _selectedPersona = availablePersonas.firstWhere(
      (p) => p.id == session.personaId,
      orElse: () => availablePersonas.first,
    );
    _isLoading = true;
    _messages = [];
    notifyListeners();

    try {
      final historyMessages = await _repository.getConversationMessages(session.id);
      _messages = historyMessages;
    } catch (e) {
      debugPrint("Error opening conversation: $e");
      // Add a fallback message if loading fails
      _messages = [
        ChatMessage(
          text: "I remember our previous conversation about: ${session.lastMessage}",
          isUser: false,
          timestamp: session.timestamp,
        )
      ];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic>? _getWellbeingContext() {
    if (_detoxProvider == null || _detoxProvider!.todayUsage == null) return null;
    final usage = _detoxProvider!.todayUsage!;
    return {
      'screen_time_minutes_today': usage.totalScreenTime,
      'app_usage_breakdown': usage.appUsageMinutes,
      'last_updated': usage.date.toIso8601String(),
    };
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(text: text, isUser: true, timestamp: DateTime.now());
    _messages.add(userMessage);
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _repository.chat(
        message: text,
        conversationId: _conversationId,
        language: _selectedLanguage,
        systemPrompt: _selectedPersona?.systemPrompt,
        wellbeing: _getWellbeingContext(),
      );
      
      _conversationId = response['conversation_id'];
      final aiMessage = ChatMessage(
        text: response['response'] ?? '',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(aiMessage);
    } catch (e) {
      _messages.add(ChatMessage(text: "Error: Could not connect to AI Coach.", isUser: false, timestamp: DateTime.now()));
      debugPrint("Chat error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startRecording() async {
    if (_isMuted) return;
    try {
      if (await _recorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/recording.m4a';
        
        const config = RecordConfig();
        await _recorder.start(config, path: path);
        _isRecording = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Recording start error: $e");
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      notifyListeners();

      if (path != null) {
        await _sendVoiceMessage(File(path));
      }
    } catch (e) {
      debugPrint("Recording stop error: $e");
    }
  }

  Future<void> _sendVoiceMessage(File audioFile) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _repository.voiceChat(
        audioFile: audioFile,
        voice: _selectedVoice,
        conversationId: _conversationId,
        language: _selectedLanguage,
        systemPrompt: _selectedPersona?.systemPrompt,
        wellbeing: _getWellbeingContext(),
      );

      _conversationId = response['conversation_id'];
      _lastTranscript = response['transcribed_text'];
      _lastAIResponse = response['ai_response'];

      if (_lastTranscript != null) {
        _messages.add(ChatMessage(text: _lastTranscript!, isUser: true, timestamp: DateTime.now()));
      }
      if (_lastAIResponse != null) {
        _messages.add(ChatMessage(text: _lastAIResponse!, isUser: false, timestamp: DateTime.now()));
      }

      final Uint8List? audioBytes = response['audio_bytes'];
      if (audioBytes != null && audioBytes.isNotEmpty) {
        await _playAudioBytes(audioBytes);
      }
    } catch (e) {
      debugPrint("Voice chat error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _playAudioBytes(Uint8List bytes) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/ai_response.mp3');
      await file.writeAsBytes(bytes);
      await _audioPlayer.setFilePath(file.path);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint("Playback error: $e");
    }
  }

  Future<MeditationResponse?> generateMeditation(int duration, String focus) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _repository.generateMeditation(
        duration: duration,
        focus: focus,
        voice: _selectedVoice,
      );
      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint("Meditation generation error: $e");
      return null;
    }
  }

  Future<void> playMeditationAudio(String text) async {
    _isLoading = true;
    notifyListeners();
    try {
      final bytes = await _repository.getMeditationAudio(text, _selectedVoice);
      await _playAudioBytes(Uint8List.fromList(bytes));
    } catch (e) {
      debugPrint("Meditation audio error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    _audioPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }
}
