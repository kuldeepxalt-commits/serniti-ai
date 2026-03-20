import '../../domain/entities/meditation_entity.dart';
import '../../domain/repositories/meditation_repository.dart';
import '../datasources/firebase_remote_data_source.dart';

class MeditationRepositoryImpl implements MeditationRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  MeditationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<MeditationEntity>> getDailyMeditations() async {
    return await remoteDataSource.getDailyMeditations();
  }

  @override
  Future<List<MeditationEntity>> getFavorites(String userId) async {
    return await remoteDataSource.getFavorites(userId);
  }

  @override
  Future<List<MeditationEntity>> getMeditationsByCategory(String category) async {
    return await remoteDataSource.getMeditationsByCategory(category);
  }

  @override
  Future<List<MeditationEntity>> getSleepSounds() async {
    return await remoteDataSource.getSleepSounds();
  }

  @override
  Future<bool> isFavorite(String userId, String meditationId) async {
    return await remoteDataSource.isFavorite(userId, meditationId);
  }

  @override
  Future<void> toggleFavorite(String userId, String meditationId) async {
    return await remoteDataSource.toggleFavorite(userId, meditationId);
  }
}
