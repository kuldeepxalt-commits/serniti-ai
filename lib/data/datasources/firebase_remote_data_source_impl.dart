import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_remote_data_source.dart';
import '../models/user_model.dart';
import '../models/meditation_model.dart';
import '../models/course_model.dart';
import '../models/course_session_model.dart';
import '../models/progress_model.dart';
import '../models/mood_model.dart';
import '../models/detox_model.dart';
import 'package:email_otp/email_otp.dart';

class FirebaseRemoteDataSourceImpl implements FirebaseRemoteDataSource {
  final firebase_auth.FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final GoogleSignIn googleSignIn;

  FirebaseRemoteDataSourceImpl({
    required this.auth,
    required this.firestore,
    required this.googleSignIn,
  });

  final EmailOTP _emailOTP = EmailOTP();

  // Auth Implementations
  @override
  Stream<UserModel?> get authStateChanges {
    return auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        final doc = await firestore.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, doc.id);
        }
      } catch (_) {}
      // Fallback: build user from Firebase Auth data
      return UserModel(
        userId: user.uid,
        name: user.displayName ?? user.email?.split('@').first ?? 'User',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        subscriptionPlan: 'Free',
        createdAt: DateTime.now(),
      );
    });
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = auth.currentUser;
    if (user == null) return null;
    try {
      final doc = await firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (_) {}
    // Fallback: build user from Firebase Auth data
    return UserModel(
      userId: user.uid,
      name: user.displayName ?? user.email?.split('@').first ?? 'User',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      subscriptionPlan: 'Free',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    try {
      final doc = await firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (_) {}
    // Fallback: build user from Firebase Auth data
    return UserModel(
      userId: user.uid,
      name: user.displayName ?? email.split('@').first,
      email: email,
      subscriptionPlan: 'Free',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign in aborted');

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final firebase_auth.UserCredential userCredential = await auth.signInWithCredential(credential);
    final user = userCredential.user!;

    var doc = await firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      final newUser = UserModel(
        userId: user.uid,
        name: user.displayName ?? '',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        subscriptionPlan: 'Free',
        createdAt: DateTime.now(),
      );
      await firestore.collection('users').doc(user.uid).set(newUser.toMap());
      return newUser;
    }

    return UserModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<void> signOut() async {
    await googleSignIn.signOut();
    await auth.signOut();
  }

  @override
  Future<bool> sendOTP(String email) async {
    _emailOTP.setConfig(
      appEmail: "support@serenityai.com",
      appName: "Serenity AI",
      userEmail: email,
      otpLength: 6,
    );
    return await _emailOTP.sendOTP();
  }

  @override
  Future<bool> verifyOTP(String otp) async {
    return await _emailOTP.verifyOTP(otp: otp);
  }

  @override
  Future<UserModel> signUpWithEmail(String email, String password, String name) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      final newUser = UserModel(
        userId: credential.user!.uid,
        name: name,
        email: email,
        subscriptionPlan: 'Free',
        createdAt: DateTime.now(),
      );
      await firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(newUser.toMap());
      return newUser;
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error [${e.code}]: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Firestore write failed: $e');
      // If Firestore fails, we still have the user in Auth
      return UserModel(
        userId: credential.user!.uid,
        name: name,
        email: email,
        subscriptionPlan: 'Free',
        createdAt: DateTime.now(),
      );
    }
  }

  // Meditations
  @override
  Future<List<MeditationModel>> getDailyMeditations() async {
    final snapshot = await firestore.collection('meditations').where('status', isEqualTo: 'active').limit(5).get();
    return snapshot.docs.map((e) => MeditationModel.fromMap(e.data(), e.id)).toList();
  }

  @override
  Future<List<MeditationModel>> getFavorites(String userId) async {
    final favSnapshot = await firestore.collection('favorites').where('userId', isEqualTo: userId).get();
    List<MeditationModel> favorites = [];
    for (var doc in favSnapshot.docs) {
      final medId = doc.data()['meditationId'];
      final medDoc = await firestore.collection('meditations').doc(medId).get();
      if (medDoc.exists) {
        favorites.add(MeditationModel.fromMap(medDoc.data()!, medDoc.id));
      }
    }
    return favorites;
  }

  @override
  Future<List<MeditationModel>> getMeditationsByCategory(String category) async {
    final snapshot = await firestore.collection('meditations').where('category', isEqualTo: category).get();
    return snapshot.docs.map((e) => MeditationModel.fromMap(e.data(), e.id)).toList();
  }

  @override
  Future<List<MeditationModel>> getSleepSounds() async {
    final snapshot = await firestore.collection('meditations').where('category', isEqualTo: 'Sleep').get();
    return snapshot.docs.map((e) => MeditationModel.fromMap(e.data(), e.id)).toList();
  }

  @override
  Future<bool> isFavorite(String userId, String meditationId) async {
    final snapshot = await firestore.collection('favorites')
      .where('userId', isEqualTo: userId)
      .where('meditationId', isEqualTo: meditationId)
      .get();
    return snapshot.docs.isNotEmpty;
  }

  @override
  Future<void> toggleFavorite(String userId, String meditationId) async {
    final snapshot = await firestore.collection('favorites')
      .where('userId', isEqualTo: userId)
      .where('meditationId', isEqualTo: meditationId)
      .get();
    if (snapshot.docs.isNotEmpty) {
      await firestore.collection('favorites').doc(snapshot.docs.first.id).delete();
    } else {
      await firestore.collection('favorites').add({
        'userId': userId,
        'meditationId': meditationId,
      });
    }
  }

  // Courses Implementations
  @override
  Future<List<CourseModel>> getAllCourses() async {
     final snapshot = await firestore.collection('courses').get();
     return snapshot.docs.map((e) => CourseModel.fromMap(e.data(), e.id)).toList();
  }

  @override
  Future<CourseModel> getCourseById(String courseId) async {
    final doc = await firestore.collection('courses').doc(courseId).get();
    return CourseModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<List<CourseSessionModel>> getCourseSessions(String courseId) async {
     final snapshot = await firestore.collection('course_sessions')
      .where('courseId', isEqualTo: courseId)
      .orderBy('order')
      .get();
     return snapshot.docs.map((e) => CourseSessionModel.fromMap(e.data(), e.id)).toList();
  }

  // Progress Implementations
  @override
  Future<ProgressModel> getUserProgress(String userId) async {
    final doc = await firestore.collection('progress').doc(userId).get();
    if (doc.exists) {
      return ProgressModel.fromMap(doc.data()!, doc.id);
    }
    return ProgressModel(userId: userId, totalMinutes: 0, totalSessions: 0, streakDays: 0, lastSessionDate: DateTime.now());
  }

  @override
  Future<void> logMood(String userId, String mood) async {
     await firestore.collection('moods').add({
        'userId': userId,
        'mood': mood,
        'date': DateTime.now().toIso8601String(),
     });
  }

  @override
  Future<List<MoodModel>> getUserMoods(String userId) async {
    final snapshot = await firestore.collection('moods')
      .where('userId', isEqualTo: userId)
      .orderBy('date', descending: true)
      .get();
     return snapshot.docs.map((e) => MoodModel.fromMap(e.data())).toList();
  }

  @override
  Future<void> updateProgress(String userId, int minutesListened, bool completedSession) async {
     final docRef = firestore.collection('progress').doc(userId);
     await firestore.runTransaction((transaction) async {
       final doc = await transaction.get(docRef);
       if (!doc.exists) {
         transaction.set(docRef, {
           'userId': userId,
           'totalMinutes': minutesListened,
           'totalSessions': completedSession ? 1 : 0,
           'streakDays': 1,
           'lastSessionDate': DateTime.now().toIso8601String(),
         });
       } else {
         final currentProg = ProgressModel.fromMap(doc.data()!, doc.id);
         int newStreak = currentProg.streakDays;
         final now = DateTime.now();
         final lastDate = currentProg.lastSessionDate;
         
         if (now.difference(lastDate).inDays == 1) {
           newStreak++;
         } else if (now.difference(lastDate).inDays > 1) {
           newStreak = 1;
         }

         transaction.update(docRef, {
           'totalMinutes': currentProg.totalMinutes + minutesListened,
           'totalSessions': completedSession ? currentProg.totalSessions + 1 : currentProg.totalSessions,
           'streakDays': newStreak,
           'lastSessionDate': now.toIso8601String(),
         });
       }
     });
  }

  @override
  Future<void> updateDetoxUsage(String userId, AppUsageRecord record) async {
    final dateStr = record.date.toIso8601String().split('T').first;
    await firestore
        .collection('users')
        .doc(userId)
        .collection('detox_usage')
        .doc(dateStr)
        .set(record.toMap());

    // Update Overall Progress
    final docRef = firestore.collection('progress').doc(userId);
    await firestore.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (doc.exists) {
        // We just overwrite the total minutes saved or add them?
        // Let's say we track total minutes saved globally in Progress
        // or we just calculate it from usage history.
        // For simplicity, let's just log the save.
      }
    });
  }

  @override
  Future<DetoxSettings?> getDetoxSettings(String userId) async {
    final doc = await firestore.collection('users').doc(userId).collection('settings').doc('detox').get();
    if (doc.exists && doc.data() != null) {
      return DetoxSettings.fromMap(doc.data()!);
    }
    return null;
  }

  @override
  Future<void> saveDetoxSettings(DetoxSettings settings) async {
    await firestore
        .collection('users')
        .doc(settings.userId)
        .collection('settings')
        .doc('detox')
        .set(settings.toMap());
  }

  @override
  Future<List<AppUsageRecord>> getDetoxUsageHistory(String userId, int days) async {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    final startDateStr = startDate.toIso8601String().split('T').first;

    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('detox_usage')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: startDateStr)
        .get();

    return snapshot.docs.map((doc) => AppUsageRecord.fromMap(doc.data())).toList();
  }

  @override
  Future<void> saveDetoxHourlySnapshot(String userId, AppUsageRecord record) async {
    final dateStr = record.date.toIso8601String().split('T').first;
    final hourStr = DateFormat('HH').format(DateTime.now());
    
    await firestore
        .collection('users')
        .doc(userId)
        .collection('detox_usage')
        .doc(dateStr)
        .collection('hourly_snaps')
        .doc(hourStr)
        .set(record.toMap());
  }
  @override
  Future<String?> getIdToken() async {
    final user = auth.currentUser;
    if (user == null) return null;
    return await user.getIdToken();
  }
}
