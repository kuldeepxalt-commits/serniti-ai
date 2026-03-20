import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/ai_coach_model.dart';
import '../../domain/repositories/ai_coach_repository.dart';

class AICoachProvider with ChangeNotifier {
  final AICoachRepository _repository;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();

  AICoachProvider({required AICoachRepository repository}) : _repository = repository;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  String? _conversationId;
  String? get conversationId => _conversationId;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _selectedVoice = 'female_default';
  String get selectedVoice => _selectedVoice;

  List<String> _availableVoices = ['female_default', 'male_soft', 'female_warm', 'male_calm'];
  List<String> get availableVoices => _availableVoices;

  String? _lastTranscript;
  String? get lastTranscript => _lastTranscript;

  String? _lastAIResponse;
  String? get lastAIResponse => _lastAIResponse;

  void setSelectedVoice(String voice) {
    _selectedVoice = voice;
    notifyListeners();
  }

  void updateUserId(String? userId) {
    if (userId != null) {
      loadConversations(userId);
    }
  }

  Future<void> fetchVoices() async {
    try {
      _availableVoices = await _repository.getVoices();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching voices: $e");
    }
  }

  Future<void> loadConversations(String userId) async {
    // This could update a historical list in the UI
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(text: text, isUser: true, timestamp: DateTime.now());
    _messages.add(userMessage);
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _repository.chat(message: text, conversationId: _conversationId);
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

      final Uint8List audioBytes = response['audio_bytes'];
      if (audioBytes.isNotEmpty) {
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
    _audioPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }
}
