import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/meditation_model.dart';
import '../../data/models/video_model.dart';
import '../../data/models/course_model.dart';
import '../../data/models/course_session_model.dart';

class DatabaseSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> seedDatabase() async {
    print("Starting Database Seeding...");
    
    // 1. Seed Meditations (Audio contents)
    await _seedMeditations();
    
    // 2. Seed ZenFlow Videos
    await _seedZenFlowVideos();
    
    // 3. Seed Courses and Sessions
    await _seedCourses();

    print("Database Seeding Completed Successfully!");
  }

  static Future<void> _seedMeditations() async {
    final List<String> categories = ['Meditation', 'Sleep', 'Stress Relief', 'Visuals'];
    
    for (var cat in categories) {
      for (int i = 1; i <= 5; i++) {
        final docRef = _firestore.collection('meditations').doc();
        String level = 'Beginner';
        if (cat == 'Visuals') {
          if (i <= 2) level = 'Beginner';
          else if (i <= 4) level = 'Intermediate';
          else level = 'Advanced';
        } else {
          level = i % 2 == 0 ? 'Beginner' : 'Intermediate';
        }

        final model = MeditationModel(
          meditationId: docRef.id,
          title: cat == 'Visuals' ? 'Kaleidoscope Flow $i' : '$cat Session $i',
          description: cat == 'Visuals' ? 'Visual therapy for mental clarity.' : 'This is a guided $cat session designed for your inner peace. Focus on your breath and let go of all thoughts.',
          category: cat,
          thumbnailUrl: cat == 'Visuals' 
            ? 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?q=80&w=400' 
            : 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=400', // Unsplash Placeholder
          audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', // Dummy Audio
          videoUrl: cat == 'Visuals' ? 'https://assets.mixkit.co/videos/preview/mixkit-abstract-form-of-blue-and-purple-ink-in-water-41225-large.mp4' : null,
          duration: 300 + (i * 60),
          level: level,
          teacherName: cat == 'Visuals' ? 'Visual Master' : 'Master Zen $i',
          createdAt: DateTime.now(),
          status: 'active',
        );
        await docRef.set(model.toMap());
      }
    }
  }

  static Future<void> _seedZenFlowVideos() async {
    final List<String> categories = ['Nature', 'Abstract', 'City', 'Aerial'];
    
    for (var cat in categories) {
      for (int i = 1; i <= 5; i++) {
        final docRef = _firestore.collection('zenflow_videos').doc();
        final model = VideoModel(
          id: docRef.id,
          title: '$cat Vertical Session $i',
          category: cat,
          videoUrl: 'https://assets.mixkit.co/videos/preview/mixkit-waves-coming-to-the-shore-line-at-the-beach-4417-large.mp4', // Verticalish placeholder
          thumbnailUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=400',
          duration: 30 + (i * 5),
        );
        // Using set directly since VideoModel.toJson might not include ID if not careful
        Map<String, dynamic> data = model.toJson();
        data['id'] = docRef.id;
        await docRef.set(data);
      }
    }
  }

  static Future<void> _seedCourses() async {
    for (int i = 1; i <= 3; i++) {
      final courseRef = _firestore.collection('courses').doc();
      final course = CourseModel(
        courseId: courseRef.id,
        title: 'Mindfulness Level $i',
        description: 'A comprehensive $i-day course to master meditation techniques for daily life stabilization.',
        imageUrl: 'https://images.unsplash.com/photo-1518241353330-0f7941c2d9b5?q=80&w=600',
        sessionsCount: 5,
        createdAt: DateTime.now(),
      );
      await courseRef.set(course.toMap());

      // Add sessions for this course
      for (int j = 1; j <= 5; j++) {
        final sessionRef = _firestore.collection('course_sessions').doc();
        final session = CourseSessionModel(
          sessionId: sessionRef.id,
          courseId: courseRef.id,
          title: 'Day $j: Discovery',
          audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
          duration: 600,
          order: j,
        );
        await sessionRef.set(session.toMap());
      }
    }
  }
}
