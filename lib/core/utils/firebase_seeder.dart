import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'seed_data_constants.dart';

class FirebaseSeeder {
  static Future<void> seedData() async {
    final firestore = FirebaseFirestore.instance;

    try {
      debugPrint("🚀 SEEDER: Starting database update with CSV data...");

      // 1. Seed Nature Sounds (Meditations, Sleep, Healing)
      for (var item in SeedDataConstants.natureSoundsData) {
        final id = item['meditationId'] ?? 'med_${DateTime.now().millisecondsSinceEpoch}';
        
        // Convert string duration to int
        int duration = 600;
        try {
          duration = int.parse(item['duration']);
        } catch (_) {}

        final med = {
          'meditationId': id,
          'title': item['title'],
          'description': item['description'],
          'category': item['category'],
          'thumbnailUrl': item['thumbnailUrl'],
          'audioUrl': item['audioUrl'],
          'duration': duration,
          'teacherName': item['teacherName'] ?? 'Serenity AI',
          'level': item['level'] ?? 'Beginner',
          'createdAt': Timestamp.now(),
          'status': 'active'
        };
        
        await firestore.collection('meditations').doc(id).set(med);
      }

      // 2. Seed ZenFlow (Calm Reels)
      for (var item in SeedDataConstants.calmReelsData) {
        final id = item['id'];
        if (id == null) continue;

        int duration = 30;
        try {
          duration = int.parse(item['duration']);
        } catch (_) {}

        final video = {
          'id': id,
          'title': item['title'],
          'category': item['category'],
          'videoUrl': item['videoUrl'],
          'thumbnailUrl': item['thumbnailUrl'],
          'duration': duration,
          'createdAt': Timestamp.now(),
        };
        
        await firestore.collection('zenflow_videos').doc(id).set(video);
      }

      // 3. Seed Courses (Keep original logic for structured learning)
      final List<String> audioUrls = [
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      ];
      final List<String> imageIds = ['1506126613408-eca07ce68773', '1441974231531-c6227db76b6e', '1499209974431-9dac3adaf471'];

      for (int i = 1; i <= 3; i++) {
        final courseId = 'course_$i';
        await firestore.collection('courses').doc(courseId).set({
          'courseId': courseId,
          'title': i == 1 ? '7 Days of Mindfulness' : (i == 2 ? 'Deep Sleep Secrets' : 'Anxiety Management'),
          'description': 'A comprehensive course to master meditation for your mental well-being.',
          'imageUrl': 'https://images.unsplash.com/photo-${imageIds[i-1]}?auto=format&fit=crop&w=800&q=80',
          'sessionsCount': 5,
          'createdAt': Timestamp.now(),
        });

        for (int s = 1; s <= 5; s++) {
          final sessId = 'sess_${i}_$s';
          await firestore.collection('course_sessions').doc(sessId).set({
            'sessionId': sessId,
            'courseId': courseId,
            'title': 'Day $s: Foundation',
            'audioUrl': audioUrls[s % audioUrls.length],
            'duration': 600,
            'order': s,
          });
        }
      }

      debugPrint("Successfully seeded 239+ items from CSV into Firebase!");
    } catch (e) {
      debugPrint("Error seeding database: $e");
    }
  }
}
