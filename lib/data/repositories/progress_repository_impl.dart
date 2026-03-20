import '../../domain/entities/mood_entity.dart';
import '../../domain/entities/progress_entity.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/firebase_remote_data_source.dart';
import '../models/detox_model.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  ProgressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProgressEntity> getUserProgress(String userId) async {
    return await remoteDataSource.getUserProgress(userId);
  }

  @override
  Future<List<MoodEntity>> getUserMoods(String userId) async {
    return await remoteDataSource.getUserMoods(userId);
  }

  @override
  Future<void> logMood(String userId, String mood) async {
    return await remoteDataSource.logMood(userId, mood);
  }

  @override
  Future<void> updateProgress(String userId, int minutesListened, bool completedSession) async {
    return await remoteDataSource.updateProgress(userId, minutesListened, completedSession);
  }

  @override
  Future<void> updateDetoxUsage(String userId, AppUsageRecord record) async {
    return await remoteDataSource.updateDetoxUsage(userId, record);
  }

  @override
  Future<DetoxSettings?> getDetoxSettings(String userId) async {
    return await remoteDataSource.getDetoxSettings(userId);
  }

  @override
  Future<void> saveDetoxSettings(DetoxSettings settings) async {
    return await remoteDataSource.saveDetoxSettings(settings);
  }

  @override
  Future<List<AppUsageRecord>> getDetoxUsageHistory(String userId, int days) async {
    return await remoteDataSource.getDetoxUsageHistory(userId, days);
  }

  @override
  Future<void> saveDetoxHourlySnapshot(String userId, AppUsageRecord record) async {
    return await remoteDataSource.saveDetoxHourlySnapshot(userId, record);
  }
}
