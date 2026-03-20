import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirebaseSeeder {
  static Future<void> seedData() async {
    final firestore = FirebaseFirestore.instance;

    try {
      // 1. Categories for Meditations & Visuals
      final categories = ['Meditation', 'Sleep', 'Stress Relief', 'Visuals', 'Focus', 'Anxiety'];
      final teachers = ['Emma Wilson', 'David Chen', 'Sarah J.', 'Rain Guide', 'Zen Master'];
      
      final List<String> audioUrls = [
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
      ];

      final List<Map<String, String>> newAudioContent = [
        {'title': 'Sleep Music Vol. 17', 'cat': 'Sleep', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731439/relaxingtime-sleep-music-vol17-195423_dhqy4a.mp3'},
        {'title': 'Waterfall Meditation', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731429/zehendrew-the-waterfall-meditation-271046_qdprse.mp3'},
        {'title': 'Sleep Music Vol. 16', 'cat': 'Sleep', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731424/relaxingtime-sleep-music-vol16-195422_kofgpk.mp3'},
        {'title': 'Night Slumber', 'cat': 'Sleep', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731417/relaxingtime-sleep-music-vol16-195422_1_uilbjn.mp3'},
        {'title': 'Deep Sleep Calming', 'cat': 'Sleep', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731367/oleg-mazur-calming-music-for-deep-sleep-457510_lle0iz.mp3'},
        {'title': 'Meditative Ambient', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731317/quietphase-meditative-ambient-485724_iqurkh.mp3'},
        {'title': 'Ambient Meditation', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731314/quietphase-ambient-meditation-485723_ficyop.mp3'},
        {'title': 'Relaxing Zen', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731273/danamusic-meditation-relaxing-music-293922_whztbb.mp3'},
        {'title': 'Inner Peace Ambient', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731256/quietphase-ambient-meditation-485723_1_w2vfgt.mp3'},
        {'title': 'Deep Relaxing Music', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731240/onetent-deep-relaxing-music-144008_y9kh1o.mp3'},
        {'title': 'Silent Stream', 'cat': 'Meditation', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731235/quietphase-ambient-meditation-485723_2_ivqsdx.mp3'},
        {'title': 'Soothing 432Hz Sleep', 'cat': 'Sleep', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731197/alaminhossain1989-soothing-deep-sleep-music-432-hz-191708_nhb5mr.mp3'},
        {'title': 'Infographic Focus', 'cat': 'Focus', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731191/floraphonic-infographic-pop-4-197870_yq88zy.mp3'},
        {'title': 'Short Ambient Sweep', 'cat': 'Ambient', 'url': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1772731187/brvhrtz-short-sweep-02-brvhrtz-224547_szivgs.mp3'},
      ];

      final List<String> videoUrls = [
        'https://assets.mixkit.co/videos/preview/mixkit-stars-in-the-night-sky-over-a-mountain-40040-large.mp4',
        'https://assets.mixkit.co/videos/preview/mixkit-tree-with-yellow-leaves-in-the-wind-1181-large.mp4',
        'https://assets.mixkit.co/videos/preview/mixkit-waves-coming-to-the-shore-4113-large.mp4',
        'https://assets.mixkit.co/videos/preview/mixkit-forest-stream-in-the-sunlight-529-large.mp4',
        'https://assets.mixkit.co/videos/preview/mixkit-abstract-form-of-blue-and-purple-ink-in-water-41225-large.mp4',
      ];

      final List<String> youtubeVisuals = [
        'https://www.youtube.com/watch?v=CPu8pZPClww',
        'https://www.youtube.com/watch?v=DXMQtonqrbU',
        'https://www.youtube.com/watch?v=HPTQvLRMXBI',
        'https://www.youtube.com/watch?v=6pKqv_JKKYo',
        'https://www.youtube.com/watch?v=wmy_Me2cjXY',
        'https://www.youtube.com/watch?v=tNkZsRW7h2c',
        'https://www.youtube.com/watch?v=6En8i8_84sc',
      ];

      final List<String> imageIds = [
        '1506126613408-eca07ce68773', '1441974231531-c6227db76b6e', '1499209974431-9dac3adaf471',
        '1505118380757-91f5f45d8de4', '1484480974693-6ca0a78fb36b', '1528319725582-ddc096101511',
        '1518199266791-bd372413e84f', '1507525428034-b723cf961d3e', '1519834785169-98be25ec3f84'
      ];

      for (var cat in categories) {
        for (int i = 1; i <= 5; i++) {
          final id = 'med_${cat.toLowerCase().replaceAll(' ', '_')}_$i';
          final isVisual = (cat == 'Visuals');
          
          final med = {
            'meditationId': id,
            'title': isVisual 
                ? (i == 1 ? 'Sacred Geometry Flow' : (i == 2 ? 'Fractal Universe' : (i == 3 ? 'Deep Space Visuals' : '$cat Session $i')))
                : '$cat Session $i',
            'description': isVisual 
                ? 'Immerse yourself in mesmerizing geometric patterns designed to calm the nervous system and induce deep focus.'
                : 'A professional $cat session designed to help you find peace and clarity in your daily life.',
            'category': cat,
            'thumbnailUrl': isVisual 
                ? 'https://img.youtube.com/vi/${youtubeVisuals[(i-1) % youtubeVisuals.length].split("v=")[1]}/maxresdefault.jpg'
                : 'https://images.unsplash.com/photo-${imageIds[(i + categories.indexOf(cat)) % imageIds.length]}?auto=format&fit=crop&w=800&q=80',
            'audioUrl': audioUrls[i % audioUrls.length],
            'videoUrl': isVisual ? youtubeVisuals[(i-1) % youtubeVisuals.length] : (i % 3 == 0 ? videoUrls[i % 4] : null),
            'duration': (5 + i) * 60,
            'teacherName': isVisual ? 'Visual Sensei' : teachers[i % teachers.length],
            'level': i < 2 ? 'Beginner' : (i < 4 ? 'Intermediate' : 'Advanced'),
            'createdAt': Timestamp.now(),
            'status': 'active'
          };
          
          await firestore.collection('meditations').doc(id).set(med);
        }
      }

      for (int i = 0; i < newAudioContent.length; i++) {
        final content = newAudioContent[i];
        final id = 'med_new_audio_$i';
        
        final med = {
          'meditationId': id,
          'title': content['title'],
          'description': 'A high-quality ${content['cat']?.toLowerCase()} session to enhance your mental well-being.',
          'category': content['cat'],
          'thumbnailUrl': 'https://images.unsplash.com/photo-${imageIds[(i + 5) % imageIds.length]}?auto=format&fit=crop&w=800&q=80',
          'audioUrl': content['url'],
          'duration': 600 + (i * 30),
          'teacherName': teachers[i % teachers.length],
          'level': i % 2 == 0 ? 'Beginner' : 'Intermediate',
          'createdAt': Timestamp.now(),
          'status': 'active'
        };
        
        await firestore.collection('meditations').doc(id).set(med);
      }

      // 2. Seed Courses
      for (int i = 1; i <= 3; i++) {
        final courseId = 'course_$i';
        await firestore.collection('courses').doc(courseId).set({
          'courseId': courseId,
          'title': i == 1 ? '7 Days of Mindfulness' : (i == 2 ? 'Deep Sleep Secrets' : 'Anxiety Management'),
          'description': 'A comprehensive course to master meditation for your mental well-being.',
          'imageUrl': 'https://images.unsplash.com/photo-${imageIds[(i + 4) % imageIds.length]}?auto=format&fit=crop&w=800&q=80',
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

      // 3. Seed ZenFlow (Short Feed Videos) - 5 per category
      final zenFlowCategories = ['slime', 'soap cutting', 'paint mixing', 'sand cutting', 'asmr', 'nature'];
      
      for (var cat in zenFlowCategories) {
        for (int i = 1; i <= 5; i++) {
          final id = 'zf_${cat.replaceAll(' ', '_')}_$i';
          final videoIndex = (zenFlowCategories.indexOf(cat) + i) % videoUrls.length;
          
          final video = {
            'id': id,
            'title': '${cat.toUpperCase()} Relax $i',
            'category': cat,
            'videoUrl': videoUrls[videoIndex],
            'thumbnailUrl': 'https://images.unsplash.com/photo-${imageIds[(videoIndex + i) % imageIds.length]}?auto=format&fit=crop&w=800&q=80',
            'duration': 15 + i,
          };
          
          await firestore.collection('zenflow_videos').doc(id).set(video);
        }
      }

      debugPrint("🚀 SEEDER: Starting database update with YouTube videos...");
      debugPrint("Successfully seeded updated dummy content into Firebase!");
    } catch (e) {
      debugPrint("Error seeding database: $e");
    }
  }
}
