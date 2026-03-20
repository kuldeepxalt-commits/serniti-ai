import '../entities/video_entity.dart';
import '../repositories/zenflow_repository.dart';

class ZenFlowUseCases {
  final ZenFlowRepository repository;

  ZenFlowUseCases(this.repository);

  Future<List<VideoEntity>> getVideos() => repository.getVideos();
  Future<List<VideoEntity>> getVideosByCategory(String category) => repository.getVideosByCategory(category);
  Future<void> likeVideo(String videoId, String userId) => repository.likeVideo(videoId, userId);
  Future<void> saveVideo(String videoId, String userId) => repository.saveVideo(videoId, userId);
  Future<void> recordWatchHistory(String videoId, String userId, int duration) => repository.recordWatchHistory(videoId, userId, duration);
  Future<List<VideoEntity>> getSavedVideos(String userId) => repository.getSavedVideos(userId);
}
