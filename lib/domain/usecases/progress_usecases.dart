import '../../domain/entities/progress_entity.dart';
import '../../domain/entities/mood_entity.dart';
import '../../domain/repositories/progress_repository.dart';

class ProgressUseCases {
  final ProgressRepository repository;

  ProgressUseCases(this.repository);

  Future<ProgressEntity> getUserProgress(String userId) => repository.getUserProgress(userId);
  Future<void> updateProgress(String userId, int minutes, bool completed) => repository.updateProgress(userId, minutes, completed);
  Future<void> logMood(String userId, String mood) => repository.logMood(userId, mood);
  Future<List<MoodEntity>> getUserMoods(String userId) => repository.getUserMoods(userId);
}
