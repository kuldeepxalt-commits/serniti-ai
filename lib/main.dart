import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/injection_container.dart' as di;
import 'firebase_options.dart';
import 'presentation/splash/splash_screen.dart';

// Please ensure you have added google-services.json for Android
// and GoogleService-Info.plist for iOS to connect to your Firebase project.

import 'presentation/auth/auth_provider.dart';
import 'presentation/player/audio_provider.dart';
import 'core/theme/theme_provider.dart';
import 'presentation/detox/detox_provider.dart';
import 'presentation/subscription/subscription_provider.dart';
import 'domain/repositories/progress_repository.dart';
import 'core/services/notification_service.dart';
import 'core/services/ad_service.dart';
import 'presentation/aicoach/ai_coach_provider.dart';
import 'domain/repositories/ai_coach_repository.dart';
import 'core/services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully.');
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  await dotenv.load(fileName: '.env');
  debugPrint('DotEnv loaded. BACKEND_BASE_URL: ${dotenv.env['BACKEND_BASE_URL']}');
  await di.init();
  await NotificationService().init();
  await AdService.init();
  
  final bgService = BackgroundMonitorService();
  await bgService.init();
  await bgService.registerPeriodicTask();
  
  runApp(const SerenityApp());
}

class SerenityApp extends StatelessWidget {
  const SerenityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(authUseCases: di.sl())),
        ChangeNotifierProxyProvider<AuthProvider, AudioProvider>(
          create: (_) => AudioProvider(),
          update: (_, auth, audio) => audio!..update(auth.currentUser?.userId ?? ""),
        ),
        ChangeNotifierProxyProvider<AuthProvider, DetoxProvider>(
          create: (_) => DetoxProvider(
            progressRepository: di.sl<ProgressRepository>(),
            notificationService: di.sl<NotificationService>(),
          ),
          update: (_, auth, detox) => detox!..update(auth.currentUser?.userId ?? ""),
        ),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProxyProvider2<AuthProvider, DetoxProvider, AICoachProvider>(
          create: (_) => AICoachProvider(repository: di.sl<AICoachRepository>()),
          update: (_, auth, detox, coach) => coach!..updateDependencies(auth, detox),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Serenity AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
