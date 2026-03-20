import '../entities/progress_entity.dart';
import '../entities/mood_entity.dart';
import '../../data/models/detox_model.dart';

abstract class ProgressRepository {
  Future<ProgressEntity> getUserProgress(String userId);
  Future<void> updateProgress(String userId, int minutesListened, bool completedSession);
  Future<void> logMood(String userId, String mood);
  Future<List<MoodEntity>> getUserMoods(String userId);
  
  // Detox
  Future<void> updateDetoxUsage(String userId, AppUsageRecord record);
  Future<DetoxSettings?> getDetoxSettings(String userId);
  Future<void> saveDetoxSettings(DetoxSettings settings);
  Future<List<AppUsageRecord>> getDetoxUsageHistory(String userId, int days);
  Future<void> saveDetoxHourlySnapshot(String userId, AppUsageRecord record);
}
