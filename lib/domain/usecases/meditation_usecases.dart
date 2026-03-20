import '../../domain/entities/meditation_entity.dart';
import '../../domain/repositories/meditation_repository.dart';

class MeditationUseCases {
  final MeditationRepository repository;

  MeditationUseCases(this.repository);

  Future<List<MeditationEntity>> getMeditationsByCategory(String category) => repository.getMeditationsByCategory(category);
  Future<List<MeditationEntity>> getDailyMeditations() => repository.getDailyMeditations();
  Future<List<MeditationEntity>> getSleepSounds() => repository.getSleepSounds();
  Future<List<MeditationEntity>> getFavorites(String userId) => repository.getFavorites(userId);
  Future<void> toggleFavorite(String userId, String medId) => repository.toggleFavorite(userId, medId);
  Future<bool> isFavorite(String userId, String medId) => repository.isFavorite(userId, medId);
}
