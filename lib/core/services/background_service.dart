import 'package:workmanager/workmanager.dart';
import 'package:app_usage/app_usage.dart';
import 'package:flutter/foundation.dart';
import 'notification_service.dart';
import '../../data/models/detox_model.dart';
import 'smart_detox_engine.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    debugPrint("Background Task Started: $task");
    
    try {
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final elapsedMinutes = now.difference(todayDate).inMinutes;
      
      List<AppUsageInfo> info = await AppUsage().getAppUsage(todayDate, now);
      
      Map<String, int> appUsage = {};
      for (var element in info) {
        int minutes = element.usage.inMinutes;
        // Safety cap: Usage cannot exceed time elapsed since midnight (+ 1 min buffer)
        if (minutes > elapsedMinutes + 1) {
          minutes = elapsedMinutes;
        }
        
        if (minutes > 0) {
          appUsage[element.appName] = minutes;
        }
      }

      int socialMinutes = 0;

      const socialApps = [
        'Instagram', 'Facebook', 'TikTok', 'YouTube', 'Snapchat', 'Twitter', 'X', 'Threads'
      ];

      appUsage.forEach((appName, minutes) {
        bool isSocial = socialApps.any((s) => appName.toLowerCase().contains(s.toLowerCase()));
        if (isSocial) {
          socialMinutes += minutes;
        }
      });

      debugPrint("Social Minutes Today: $socialMinutes");

      if (socialMinutes > 10) { // Threshold for background alert
        final notificationService = NotificationService();
        await notificationService.init();

        // Use SmartDetoxEngine to classify state based on usage
        final state = SmartDetoxEngine.classifyState(
          sessionMinutes: 15, // Mock for background
          openFrequency: 20, // Mock for background
          timeOfDay: now,
          totalDailyMinutes: socialMinutes,
        );

        if (state != MentalState.stable) {
          final recommendation = SmartDetoxEngine.getRecommendedActivity(state);

          await notificationService.showNotification(
            title: "🚀 Proactive Mindset Reset",
            body: "We noticed you've spent substantial time on social media today. Try $recommendation to refresh your focus! ✨",
            id: 20, // Background alert ID
          );
        }
      }

      return Future.value(true);
    } catch (e) {
      debugPrint("Background Task Error: $e");
      return Future.value(false);
    }
  });
}

class BackgroundMonitorService {
  static final BackgroundMonitorService _instance = BackgroundMonitorService._internal();
  factory BackgroundMonitorService() => _instance;
  BackgroundMonitorService._internal();

  Future<void> init() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: kDebugMode,
    );
  }

  Future<void> registerPeriodicTask() async {
    await Workmanager().registerPeriodicTask(
      "usage_monitor_task",
      "usage_monitor_task",
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: true,
      ),
    );
  }

  Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
