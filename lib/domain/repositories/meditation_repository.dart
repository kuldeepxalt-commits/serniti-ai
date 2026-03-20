import '../entities/meditation_entity.dart';

abstract class MeditationRepository {
  Future<List<MeditationEntity>> getMeditationsByCategory(String category);
  Future<List<MeditationEntity>> getDailyMeditations();
  Future<List<MeditationEntity>> getSleepSounds();
  Future<List<MeditationEntity>> getFavorites(String userId);
  Future<void> toggleFavorite(String userId, String meditationId);
  Future<bool> isFavorite(String userId, String meditationId);
}
