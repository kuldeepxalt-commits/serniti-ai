import 'package:flutter/material.dart';
import '../../data/models/detox_model.dart';
import 'package:app_usage/app_usage.dart';
import 'dart:io';
import '../../domain/repositories/progress_repository.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/smart_detox_engine.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../../core/utils/injection_container.dart' as di;
import '../../core/services/gemini_service.dart';
import '../../core/utils/notification_templates.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DetoxProvider extends ChangeNotifier {
  final ProgressRepository _progressRepository;
  final NotificationService _notificationService;
  
  DetoxSettings? _settings;
  AppUsageRecord? _todayUsage;
  List<AppUsageRecord> _weeklyHistory = [];
  bool _isLoading = false;
  String? _userId;
  
  Map<String, dynamic>? _latestInsight;
  bool _isAnalyzing = false;
  String? _aiError;
  bool _hasUsagePermission = false;
  Timer? _refreshTimer;
  
  // Notification throttling
  DateTime? _lastLimitAlert;
  DateTime? _lastWarningAlert;
  DateTime? _lastRelaxNudge;
  
  // Continuous scroll tracking
  final Map<String, int> _continuousMinutes = {};
  static const List<String> socialApps = [
    'Instagram', 'Facebook', 'TikTok', 'YouTube', 'Snapchat', 'Twitter', 'X', 'Threads'
  ];

  DetoxProvider({
    required ProgressRepository progressRepository, 
    required NotificationService notificationService,
  }) : _progressRepository = progressRepository, 
       _notificationService = notificationService;

  // Getters
  DetoxSettings? get settings => _settings;
  AppUsageRecord? get todayUsage => _todayUsage;
  List<AppUsageRecord> get weeklyHistory => _weeklyHistory;
  bool get isLoading => _isLoading;
  bool get isAnalyzing => _isAnalyzing;
  String? get aiError => _aiError;
  Map<String, dynamic>? get latestInsight => _latestInsight;
  bool get hasUsagePermission => _hasUsagePermission;
  int get streakDays => _settings?.streakDays ?? 0;

  double get progress {
    if (_settings == null || _todayUsage == null || _settings!.dailyLimitMinutes == 0) return 0.0;
    return (_todayUsage!.totalScrollTime / _settings!.dailyLimitMinutes).clamp(0.0, 1.0);
  }

  int get focusScore {
    if (_todayUsage == null || _settings == null) return 100;
    return SmartDetoxEngine.calculateFocusScore(
      totalDailyMinutes: _todayUsage!.totalScrollTime,
      dailyLimitMinutes: _settings!.dailyLimitMinutes,
      maxSessionMinutes: 10, // Mock or track later
      totalOpens: _todayUsage!.totalOpens,
      timeOfDay: DateTime.now(),
    );
  }

  String get focusLabel {
    return SmartDetoxEngine.categorizeScore(focusScore);
  }

  Map<String, int> get focusFactors {
    if (_settings == null || _todayUsage == null) return {};
    final details = SmartDetoxEngine.calculateFocusScoreDetails(
      totalDailyMinutes: _todayUsage!.totalScrollTime,
      dailyLimitMinutes: _settings!.dailyLimitMinutes,
      maxSessionMinutes: 10,
      totalOpens: _todayUsage!.totalOpens,
      timeOfDay: DateTime.now(),
    );
    return {
      "Time Control": details['usage'] as int,
      "App Boundaries": details['session'] as int,
      "Digital Frequency": details['frequency'] as int,
      "Chronotype Rest": details['time'] as int,
    };
  }

  MentalState get currentState {
    if (_todayUsage == null) return MentalState.stable;
    return SmartDetoxEngine.classifyState(
      sessionMinutes: 10, // Mock
      openFrequency: _todayUsage!.totalOpens,
      timeOfDay: DateTime.now(),
      totalDailyMinutes: _todayUsage!.totalScrollTime,
    );
  }

  Future<void> initialize(String userId) async {
    _userId = userId;
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await _progressRepository.getDetoxSettings(userId);
      _weeklyHistory = await _progressRepository.getDetoxUsageHistory(userId, 7);
      
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      
      _todayUsage = _weeklyHistory.firstWhere(
        (e) => e.date.year == todayDate.year && e.date.month == todayDate.month && e.date.day == todayDate.day,
        orElse: () => AppUsageRecord(
          userId: userId,
          date: todayDate,
          appUsageMinutes: {},
          appOpenCount: {},
          totalScreenTime: 0,
        ),
      );

      _startPeriodicRefresh();
    } catch (e) {
      debugPrint("Error initializing DetoxProvider: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> update(String userId) => initialize(userId);

  Future<void> fetchHistory(int days) async {
    if (_userId == null) return;
    _weeklyHistory = await _progressRepository.getDetoxUsageHistory(_userId!, days);
    notifyListeners();
  }

  Future<void> checkUsagePermission() async {
    // Note: Mocking permission check as it depends on platform channel
    _hasUsagePermission = true; 
    notifyListeners();
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      refreshRealTimeUsage();
    });
  }

  Future<void> refreshRealTimeUsage() async {
    if (_userId == null) return;
    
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

      final sleepData = await _calculateSleepPattern();

      // Detect Continuous Scrolling before updating _todayUsage
      if (_todayUsage != null) {
        _trackContinuousScrolling(appUsage);
      }

      _todayUsage = AppUsageRecord(
        userId: _userId!,
        date: todayDate,
        appUsageMinutes: appUsage,
        appOpenCount: _todayUsage?.appOpenCount ?? {},
        totalScreenTime: appUsage.values.fold(0, (sum, val) => sum + val),
        sleepWindow: sleepData['window'],
        nightWakeups: sleepData['wakeups'],
      );

      await _progressRepository.updateDetoxUsage(_userId!, _todayUsage!);
      
      int index = _weeklyHistory.indexWhere((e) => 
        e.date.year == todayDate.year && e.date.month == todayDate.month && e.date.day == todayDate.day);
      if (index != -1) {
        _weeklyHistory[index] = _todayUsage!;
      } else {
        _weeklyHistory.insert(0, _todayUsage!);
      }

      // Trigger Proactive Notifications
      _checkAndNotify();

      notifyListeners();
    } catch (e) {
      debugPrint("Error refreshing usage: $e");
    }
  }

  Map<String, int> getAppBreakdown(int days) {
    Map<String, int> breakdown = {};
    final cutoff = DateTime.now().subtract(Duration(days: days));
    
    for (var record in _weeklyHistory) {
      if (record.date.isAfter(cutoff)) {
        record.appUsageMinutes.forEach((key, value) {
          breakdown[key] = (breakdown[key] ?? 0) + value;
        });
      }
    }
    return breakdown;
  }

  Future<void> toggleService(bool enabled) async {
    if (_userId == null || _settings == null) return;
    _settings = _settings!.copyWith(isActive: enabled);
    await _progressRepository.saveDetoxSettings(_settings!);
    if (enabled) {
      await _notificationService.showNotification(
        title: "Digital Detox Active",
        body: "We'll help you stay mindful of your scrolling today.",
      );
    }
    notifyListeners();
  }

  Future<void> toggleNotifications(bool enabled) async {
    if (_userId == null || _settings == null) return;
    _settings = _settings!.copyWith(notificationsEnabled: enabled);
    await _progressRepository.saveDetoxSettings(_settings!);
    notifyListeners();
  }

  Future<void> setMeditationTime(String? time) async {
    if (_userId == null || _settings == null) return;
    _settings = _settings!.copyWith(meditationTime: time);
    await _progressRepository.saveDetoxSettings(_settings!);
    
    if (time != null && time.contains(':')) {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      await _notificationService.init(); // Ensure initialized
      await _notificationService.scheduleMeditationReminder(hour: hour, minute: minute);
    } else {
      await _notificationService.cancelMeditationReminder();
    }
    
    notifyListeners();
  }

  Future<void> updateSettings(DetoxSettings newSettings) async {
    _settings = newSettings;
    await _progressRepository.saveDetoxSettings(_settings!);
    notifyListeners();
  }

  Future<Map<String, dynamic>> _calculateSleepPattern() async {
    if (!Platform.isAndroid) return {'window': null, 'wakeups': 0};
    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final List<DateTimeRange> scanBlocks = [];
      DateTime currentLabel = DateTime(yesterday.year, yesterday.month, yesterday.day, 21, 0);
      final DateTime endScan = DateTime(now.year, now.month, now.day, 12, 0);
      
      while (currentLabel.isBefore(endScan) && currentLabel.isBefore(now)) {
        scanBlocks.add(DateTimeRange(
          start: currentLabel, 
          end: currentLabel.add(const Duration(hours: 1))
        ));
        currentLabel = currentLabel.add(const Duration(hours: 1));
      }

      int wakeups = 0;
      DateTime? lastNightActivity;
      DateTime? firstMorningActivity;

      for (var block in scanBlocks) {
        final info = await AppUsage().getAppUsage(block.start, block.end.isAfter(now) ? now : block.end);
        int totalMins = info.fold(0, (sum, e) => sum + e.usage.inMinutes);
        
        if (totalMins > 0) {
          final hour = block.start.hour;
          if (hour >= 21 || hour < 4) {
            lastNightActivity = block.start.add(Duration(minutes: totalMins));
            if (hour >= 1 && hour < 4) wakeups++;
          }
          if (hour >= 5 && firstMorningActivity == null) {
            firstMorningActivity = block.start;
          }
        }
      }

      final startStr = lastNightActivity != null 
          ? DateFormat('hh:mm a').format(lastNightActivity) 
          : "11:30 PM";
      final endStr = firstMorningActivity != null 
          ? DateFormat('hh:mm a').format(firstMorningActivity) 
          : "07:30 AM";

      return {
        'window': "$startStr - $endStr",
        'wakeups': (wakeups - 1).clamp(0, 5),
      };
    } catch (e) {
      debugPrint("Sleep analysis error: $e");
      return {'window': null, 'wakeups': 0};
    }
  }

  Future<void> runAIAnalysis() async {
    if (_userId == null || _todayUsage == null) return;
    
    _isAnalyzing = true;
    _aiError = null;
    notifyListeners();

    try {
      debugPrint("Starting AI Analysis for user: $_userId");
      final gemini = di.sl<GeminiService>(); 
      
      // Get User Name from Firebase
      final user = FirebaseAuth.instance.currentUser;
      String userName = user?.displayName ?? 'Friend';
      if (userName.isEmpty) userName = 'Friend';

      final result = await gemini.analyzeUsageBehavior(
        userName: userName,
        todayAppUsage: _todayUsage!.appUsageMinutes,
        weeklyAppBreakdown: getAppBreakdown(7),
        weeklyHistory: _weeklyHistory.map((e) => {
          'date': e.date.toIso8601String(),
          'totalMinutes': e.totalScrollTime,
          'apps': e.appUsageMinutes.keys.join(', '),
        }).toList(),
        dailyLimitMinutes: _settings?.dailyLimitMinutes ?? 45,
        currentMentalState: currentState.toString().split('.').last,
        totalTodayMinutes: _todayUsage!.totalScrollTime,
        totalScreenTime: _todayUsage!.totalScreenTime,
        sleepWindow: _todayUsage!.sleepWindow,
        nightWakeups: _todayUsage!.nightWakeups,
      );

      _latestInsight = result;
    } catch (e) {
      _aiError = e.toString();
      debugPrint("AI Analysis error: $e");
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  void _trackContinuousScrolling(Map<String, int> currentUsage) {
    if (_todayUsage == null) return;
    
    final prevUsage = _todayUsage!.appUsageMinutes;
    
    currentUsage.forEach((appName, minutes) {
      // Check if it's a social app
      bool isSocial = socialApps.any((s) => appName.toLowerCase().contains(s.toLowerCase()));
      if (!isSocial) return;

      final prevMinutes = prevUsage[appName] ?? 0;
      if (minutes > prevMinutes) {
        // App is currently being used
        _continuousMinutes[appName] = (_continuousMinutes[appName] ?? 0) + (minutes - prevMinutes);
        
        // Trigger alert every 10 minutes of continuous use
        if (_continuousMinutes[appName]! >= 10 && _continuousMinutes[appName]! % 10 == 0) {
          final template = NotificationTemplates.getContinuousScrollTemplate(appName, _continuousMinutes[appName]!);
          _notificationService.showNotification(
            title: template['title']!,
            body: template['body']!,
            id: 5, // Consistent ID for scroll alerts
          );
        }
      } else {
        // App usage stopped
        _continuousMinutes[appName] = 0;
      }
    });
  }

  void _checkAndNotify() async {
    if (_settings == null || !_settings!.notificationsEnabled || _todayUsage == null) return;

    final now = DateTime.now();
    final totalMinutes = _todayUsage!.totalScrollTime;
    final limit = _settings!.dailyLimitMinutes;

    // 1. Limit Alert (100% of limit)
    if (limit > 0 && totalMinutes >= limit) {
      if (_lastLimitAlert == null || now.difference(_lastLimitAlert!).inHours >= 4) {
        _lastLimitAlert = now;
        final template = NotificationTemplates.getLimitReachedTemplate(totalMinutes);
        await _notificationService.showNotification(
          title: template['title']!,
          body: template['body']!,
          id: 0,
        );
      }
    } 
    // 2. Warning Alert (80% of limit)
    else if (limit > 0 && totalMinutes >= (limit * 0.8).toInt()) {
      if (_lastWarningAlert == null || now.difference(_lastWarningAlert!).inHours >= 4) {
        _lastWarningAlert = now;
        final template = NotificationTemplates.getWarningTemplate(totalMinutes, limit);
        await _notificationService.showNotification(
          title: template['title']!,
          body: template['body']!,
          id: 1,
        );
      }
    }

    // 3. Relax Nudge (Mental State based)
    final state = currentState;
    if (state != MentalState.stable) {
      if (_lastRelaxNudge == null || now.difference(_lastRelaxNudge!).inHours >= 6) {
        _lastRelaxNudge = now;
        final template = NotificationTemplates.getMentalStateTemplate(state, SmartDetoxEngine.getRecommendedActivity(state));
        await _notificationService.showNotification(
          title: template['title']!,
          body: template['body']!,
          id: 2,
        );
      }
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
