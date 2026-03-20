import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // Use a Future to prevent concurrent init() calls (race condition fix)
  Future<void>? _initFuture;
  bool _initialized = false;

  /// Ensures initialization happens exactly once, even if called concurrently.
  Future<void> init() {
    _initFuture ??= _doInit();
    return _initFuture!;
  }

  Future<void> _doInit() async {
    if (_initialized) return;

    // Initialize timezone database
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      debugPrint("Timezone init error: $e");
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint("Notification tapped: ${details.payload}");
      },
    );

    // Request permission ONCE during init
    await _requestPermissions();

    _initialized = true;
    debugPrint("NotificationService initialized successfully.");
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }

    final IOSFlutterLocalNotificationsPlugin? iosPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  /// Helper: ensures init is complete before any notification operation.
  Future<void> _ensureInitialized() async {
    await init();
  }

  // ────────────────────────────────────────────────────────
  // Social Media Limit Alerts
  // ────────────────────────────────────────────────────────

  Future<void> showLimitAlert({
    required int minutesUsed,
    required String exerciseSuggestion,
  }) async {
    await _ensureInitialized();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'detox_alerts',
      'Reel Detox Alerts',
      channelDescription: 'Notifications for scroll limit alerts',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFF1F3C88),
      styleInformation: BigTextStyleInformation(''),
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: 0,
      title: "⏰ Screen Time Limit Reached!",
      body: "You've used $minutesUsed minutes on social media. Time to relax your mind! $exerciseSuggestion",
      notificationDetails: platformDetails,
      payload: 'limit_alert',
    );
  }

  Future<void> showWarningAlert({
    required int minutesUsed,
    required int limit,
  }) async {
    await _ensureInitialized();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'detox_warnings',
      'Reel Detox Warnings',
      channelDescription: 'Notifications when approaching scroll limits',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFFF9800),
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: 1,
      title: "⚠️ Approaching Your Limit",
      body: "You've used $minutesUsed of $limit minutes today. Take a deep breath and slow down. 🧘",
      notificationDetails: platformDetails,
      payload: 'warning_alert',
    );
  }

  // ────────────────────────────────────────────────────────
  // Continuous Scrolling Alert
  // ────────────────────────────────────────────────────────

  Future<void> showScrollDetoxNotification({
    required String appName,
    required int continuousMinutes,
    required String activitySuggestion,
  }) async {
    await _ensureInitialized();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'scroll_detox',
      'Continuous Scroll Alerts',
      channelDescription: 'Alerts when you scroll one app for too long',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFFEF4444),
      styleInformation: BigTextStyleInformation(''),
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: 5,
      title: "🚀 Heavy Usage Detected: $appName",
      body: "You've been on $appName for $continuousMinutes minutes straight. Time for a $activitySuggestion to reset your brain!",
      notificationDetails: platformDetails,
      payload: 'scroll_detox',
    );
  }

  // ────────────────────────────────────────────────────────
  // Relaxation Nudge
  // ────────────────────────────────────────────────────────

  Future<void> showRelaxNudge() async {
    await _ensureInitialized();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'relax_nudge',
      'Relaxation Nudges',
      channelDescription: 'Gentle reminders to take a break',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF4CAF50),
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: 2,
      title: "🌿 Time to Relax Your Mind",
      body: "You've used a lot of social media today. Try a quick breathing exercise or open the Kaleidoscope to reset your focus.",
      notificationDetails: platformDetails,
      payload: 'relax_nudge',
    );
  }

  // Generic Notification
  Future<void> showNotification({
    required String title,
    required String body,
    int id = 10,
    String channelId = 'general_alerts',
    String channelName = 'General Alerts',
  }) async {
    await _ensureInitialized();

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: platformDetails,
    );
  }

  // ────────────────────────────────────────────────────────
  // Scheduled Daily Meditation Reminder
  // ────────────────────────────────────────────────────────

  Future<void> scheduleMeditationReminder({
    required int hour,
    required int minute,
  }) async {
    await _ensureInitialized();

    // Cancel any previous meditation reminder
    await _notificationsPlugin.cancel(id: 100);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'meditation_reminder',
      'Meditation Reminders',
      channelDescription: 'Daily meditation reminder at your chosen time',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF7C3AED),
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final scheduledTime = _nextInstanceOfTime(hour, minute);
    debugPrint("Scheduling meditation notification at: $scheduledTime (local now: ${tz.TZDateTime.now(tz.local)})");

    await _notificationsPlugin.zonedSchedule(
      id: 100,
      title: "🧘 Time to Meditate",
      body: "Your daily meditation session is ready. Take a few minutes to find your inner peace.",
      scheduledDate: scheduledTime,
      notificationDetails: platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'meditation_reminder',
    );

    debugPrint("✅ Meditation reminder scheduled for $hour:$minute daily.");

    // Send an immediate confirmation so user knows it's working
    await _notificationsPlugin.show(
      id: 101,
      title: "✅ Meditation Reminder Set!",
      body: "You'll receive a daily reminder at ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}. Namaste 🙏",
      notificationDetails: platformDetails,
      payload: 'meditation_reminder_confirmation',
    );
  }

  Future<void> cancelMeditationReminder() async {
    await _ensureInitialized();
    await _notificationsPlugin.cancel(id: 100);
    debugPrint("Meditation reminder cancelled.");
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
