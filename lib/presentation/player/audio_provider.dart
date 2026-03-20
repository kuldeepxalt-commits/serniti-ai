import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../domain/entities/meditation_entity.dart';
import '../../domain/usecases/meditation_usecases.dart';
import '../../domain/usecases/progress_usecases.dart';
import '../../core/utils/injection_container.dart' as di;

class AudioProvider extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  MeditationEntity? _currentMeditation;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isFavorite = false;
  String _userId = "";
  Duration? _sleepTimerDuration;
  Stopwatch? _sleepTimerStopwatch;
  int? _sleepTimerInMinutes;

  final _meditationUseCases = di.sl<MeditationUseCases>();
  final _progressUseCases = di.sl<ProgressUseCases>();

  MeditationEntity? get currentMeditation => _currentMeditation;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isFavorite => _isFavorite;
  AudioPlayer get player => _audioPlayer;
  int? get sleepTimerInMinutes => _sleepTimerInMinutes;
  
  Duration? get remainingSleepTime {
    if (_sleepTimerDuration == null || _sleepTimerStopwatch == null) return null;
    final remaining = _sleepTimerDuration! - _sleepTimerStopwatch!.elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  AudioProvider() {
    _initSubscribers();
  }

  void update(String userId) {
    if (_userId != userId) {
      _userId = userId;
      if (_currentMeditation != null) {
        _checkIsFavorite(_currentMeditation!.meditationId);
      }
    }
  }

  void _initSubscribers() {
    _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });

    _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
  }

  Future<void> playMeditation(MeditationEntity meditation) async {
    _currentMeditation = meditation;
    _checkIsFavorite(meditation.meditationId);
    notifyListeners();

    try {
      await _audioPlayer.setUrl(meditation.audioUrl);
      _audioPlayer.play();
      
      // Update progress in background
      if (_userId.isNotEmpty) {
        _progressUseCases.updateProgress(_userId, meditation.duration ~/ 60, false);
      }
    } catch (e) {
      debugPrint("Error loading audio source: \$e");
    }
  }

  Future<void> _checkIsFavorite(String meditationId) async {
    if (_userId.isEmpty) return;
    _isFavorite = await _meditationUseCases.isFavorite(_userId, meditationId);
    notifyListeners();
  }

  Future<void> toggleFavorite() async {
    if (_currentMeditation == null || _userId.isEmpty) return;
    
    final medId = _currentMeditation!.meditationId;
    await _meditationUseCases.toggleFavorite(_userId, medId);
    _isFavorite = !_isFavorite;
    notifyListeners();
  }

  void playPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void seek(Duration position) {
    _audioPlayer.seek(position);
  }

  void setSleepTimer(int? minutes) {
    _sleepTimerInMinutes = minutes;
    if (minutes == null) {
      _sleepTimerDuration = null;
      _sleepTimerStopwatch?.stop();
      _sleepTimerStopwatch = null;
    } else {
      _sleepTimerDuration = Duration(minutes: minutes);
      _sleepTimerStopwatch = Stopwatch()..start();
      
      // Check every second
      Stream.periodic(const Duration(seconds: 1)).takeWhile((_) => _sleepTimerStopwatch != null).listen((_) {
        if (remainingSleepTime != null && remainingSleepTime! <= Duration.zero) {
          _audioPlayer.pause();
          setSleepTimer(null);
        }
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
