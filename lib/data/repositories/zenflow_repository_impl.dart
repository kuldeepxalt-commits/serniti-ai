import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/video_model.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/repositories/zenflow_repository.dart';

class ZenFlowRepositoryImpl implements ZenFlowRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<VideoEntity>> getVideos() async {
    final snapshot = await _firestore.collection('zenflow_videos').get();
    return snapshot.docs.map((doc) => VideoModel.fromJson({...doc.data(), 'id': doc.id})).toList();
  }

  @override
  Future<List<VideoEntity>> getVideosByCategory(String category) async {
    final snapshot = await _firestore
        .collection('zenflow_videos')
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs.map((doc) => VideoModel.fromJson({...doc.data(), 'id': doc.id})).toList();
  }

  @override
  Future<void> likeVideo(String videoId, String userId) async {
    await _firestore.collection('user_likes').add({
      'userId': userId,
      'videoId': videoId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> saveVideo(String videoId, String userId) async {
    await _firestore.collection('user_saved_videos').add({
      'userId': userId,
      'videoId': videoId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> recordWatchHistory(String videoId, String userId, int duration) async {
    await _firestore.collection('watch_history').add({
      'userId': userId,
      'videoId': videoId,
      'watchTime': duration,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<VideoEntity>> getSavedVideos(String userId) async {
    final savedSnapshot = await _firestore
        .collection('user_saved_videos')
        .where('userId', isEqualTo: userId)
        .get();
    
    List<String> videoIds = savedSnapshot.docs.map((doc) => doc.data()['videoId'] as String).toList();
    
    if (videoIds.isEmpty) return [];

    // Firestore 'whereIn' supports up to 10 elements. For simplicity, fetching all and filtering or doing multiple queries.
    // For now, let's just fetch all videos and filter (not efficient but okay for dummy data).
    final videosSnapshot = await _firestore.collection('zenflow_videos').get();
    return videosSnapshot.docs
        .map((doc) => VideoModel.fromJson({...doc.data(), 'id': doc.id}))
        .where((v) => videoIds.contains(v.id))
        .toList();
  }
}
