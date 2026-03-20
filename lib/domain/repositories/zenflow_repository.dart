import '../entities/video_entity.dart';

abstract class ZenFlowRepository {
  Future<List<VideoEntity>> getVideos();
  Future<List<VideoEntity>> getVideosByCategory(String category);
  Future<void> likeVideo(String videoId, String userId);
  Future<void> saveVideo(String videoId, String userId);
  Future<void> recordWatchHistory(String videoId, String userId, int duration);
  Future<List<VideoEntity>> getSavedVideos(String userId);
}
