import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../core/services/audio_voiceover_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/gemini_service.dart';
import '../../data/datasources/firebase_remote_data_source.dart';
import '../../data/datasources/firebase_remote_data_source_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/course_repository_impl.dart';
import '../../data/repositories/meditation_repository_impl.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../data/repositories/zenflow_repository_impl.dart';
import '../../data/repositories/ai_coach_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/course_repository.dart';
import '../../domain/repositories/meditation_repository.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/repositories/zenflow_repository.dart';
import '../../domain/repositories/ai_coach_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/course_usecases.dart';
import '../../domain/usecases/meditation_usecases.dart';
import '../../domain/usecases/progress_usecases.dart';
import '../../domain/usecases/zenflow_usecases.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Firebase Instances
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => GoogleSignIn());

  // Data Sources
  sl.registerLazySingleton<FirebaseRemoteDataSource>(
    () => FirebaseRemoteDataSourceImpl(
      auth: sl(),
      firestore: sl(),
      googleSignIn: sl(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<MeditationRepository>(() => MeditationRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<CourseRepository>(() => CourseRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<ProgressRepository>(() => ProgressRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<ZenFlowRepository>(() => ZenFlowRepositoryImpl());
  
  sl.registerLazySingleton<AICoachRepository>(() {
    String backendUrl = dotenv.env['BACKEND_BASE_URL'] ?? 'http://localhost:8000';
    if (Platform.isAndroid && (backendUrl.contains('localhost') || backendUrl.contains('0.0.0.0'))) {
      backendUrl = backendUrl.replaceFirst('localhost', '10.0.2.2').replaceFirst('0.0.0.0', '10.0.2.2');
    }
    debugPrint('InjectionContainer: Final Backend URL: $backendUrl');
    return AICoachRepositoryImpl(baseUrl: backendUrl);
  });

  // Use Cases
  sl.registerLazySingleton(() => AuthUseCases(sl()));
  sl.registerLazySingleton(() => MeditationUseCases(sl()));
  sl.registerLazySingleton(() => CourseUseCases(sl()));
  sl.registerLazySingleton(() => ProgressUseCases(sl()));
  sl.registerLazySingleton(() => ZenFlowUseCases(sl()));

  // Services
  sl.registerLazySingleton(() => AudioVoiceoverService());
  sl.registerLazySingleton<NotificationService>(() => NotificationService());
  sl.registerLazySingleton<GeminiService>(() => GeminiService());
}
