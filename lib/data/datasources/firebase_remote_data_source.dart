import '../models/user_model.dart';
import '../models/meditation_model.dart';
import '../models/course_model.dart';
import '../models/course_session_model.dart';
import '../models/progress_model.dart';
import '../models/mood_model.dart';
import '../models/detox_model.dart';

abstract class FirebaseRemoteDataSource {
  // Auth
  Future<UserModel?> getCurrentUser();
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String email, String password, String name);
  Future<UserModel> signInWithGoogle();
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<bool> sendOTP(String email);
  Future<bool> verifyOTP(String otp);
  Stream<UserModel?> get authStateChanges;
  Future<String?> getIdToken();

  // Meditations
  Future<List<MeditationModel>> getMeditationsByCategory(String category);
  Future<List<MeditationModel>> getDailyMeditations();
  Future<List<MeditationModel>> getSleepSounds();
  Future<List<MeditationModel>> getFavorites(String userId);
  Future<void> toggleFavorite(String userId, String meditationId);
  Future<bool> isFavorite(String userId, String meditationId);

  // Courses
  Future<List<CourseModel>> getAllCourses();
  Future<CourseModel> getCourseById(String courseId);
  Future<List<CourseSessionModel>> getCourseSessions(String courseId);

  // Progress & Mood
  Future<ProgressModel> getUserProgress(String userId);
  Future<void> updateProgress(String userId, int minutesListened, bool completedSession);
  Future<void> logMood(String userId, String mood);
  Future<List<MoodModel>> getUserMoods(String userId);
  
  // Detox Methods
  Future<void> updateDetoxUsage(String userId, AppUsageRecord record);
  Future<DetoxSettings?> getDetoxSettings(String userId);
  Future<void> saveDetoxSettings(DetoxSettings settings);
  Future<List<AppUsageRecord>> getDetoxUsageHistory(String userId, int days);
  Future<void> saveDetoxHourlySnapshot(String userId, AppUsageRecord record);
}
