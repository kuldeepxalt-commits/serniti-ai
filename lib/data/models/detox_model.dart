enum MentalState {
  boredom,
  dopamineOverload,
  mentalFatigue,
  stress,
  stable
}

class DetoxSettings {
  final String userId;
  final int dailyLimitMinutes;
  final List<String> selectedApps;
  final bool isActive;
  final bool notificationsEnabled;
  final String? meditationTime; // Format: "HH:mm"
  final int streakDays;
  final String? lastStreakDate; // Format: "yyyy-MM-dd"

  DetoxSettings({
    required this.userId,
    required this.dailyLimitMinutes,
    required this.selectedApps,
    this.isActive = false,
    this.notificationsEnabled = true,
    this.meditationTime,
    this.streakDays = 0,
    this.lastStreakDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'dailyLimitMinutes': dailyLimitMinutes,
      'selectedApps': selectedApps,
      'isActive': isActive,
      'notificationsEnabled': notificationsEnabled,
      'meditationTime': meditationTime,
      'streakDays': streakDays,
      'lastStreakDate': lastStreakDate,
    };
  }

  factory DetoxSettings.fromMap(Map<String, dynamic> map) {
    return DetoxSettings(
      userId: map['userId'] ?? '',
      dailyLimitMinutes: map['dailyLimitMinutes'] ?? 30,
      selectedApps: List<String>.from(map['selectedApps'] ?? []),
      isActive: map['isActive'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      meditationTime: map['meditationTime'],
      streakDays: map['streakDays'] ?? 0,
      lastStreakDate: map['lastStreakDate'],
    );
  }

  DetoxSettings copyWith({
    String? userId,
    int? dailyLimitMinutes,
    List<String>? selectedApps,
    bool? isActive,
    bool? notificationsEnabled,
    String? meditationTime,
    int? streakDays,
    String? lastStreakDate,
  }) {
    return DetoxSettings(
      userId: userId ?? this.userId,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      selectedApps: selectedApps ?? this.selectedApps,
      isActive: isActive ?? this.isActive,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      meditationTime: meditationTime ?? this.meditationTime,
      streakDays: streakDays ?? this.streakDays,
      lastStreakDate: lastStreakDate ?? this.lastStreakDate,
    );
  }
}

class AppUsageRecord {
  final String userId;
  final DateTime date;
  final Map<String, int> appUsageMinutes; // appPackageName -> minutes
  final Map<String, int> appOpenCount; // appPackageName -> count
  final int totalScreenTime; // Total minutes screen was on (all apps)
  final String? sleepWindow; // e.g., "11:30 PM - 07:15 AM"
  final int nightWakeups; // Number of times phone used during sleep window

  AppUsageRecord({
    required this.userId,
    required this.date,
    required this.appUsageMinutes,
    this.appOpenCount = const {},
    this.totalScreenTime = 0,
    this.sleepWindow,
    this.nightWakeups = 0,
  });

  int get totalScrollTime => appUsageMinutes.values.fold(0, (sum, val) => sum + val);
  int get totalOpens => appOpenCount.values.fold(0, (sum, val) => sum + val);

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date.toIso8601String(),
      'appUsageMinutes': appUsageMinutes,
      'appOpenCount': appOpenCount,
      'totalScreenTime': totalScreenTime,
      'sleepWindow': sleepWindow,
      'nightWakeups': nightWakeups,
    };
  }

  factory AppUsageRecord.fromMap(Map<String, dynamic> map) {
    return AppUsageRecord(
      userId: map['userId'] ?? '',
      date: DateTime.parse(map['date']),
      appUsageMinutes: Map<String, int>.from(map['appUsageMinutes'] ?? {}),
      appOpenCount: Map<String, int>.from(map['appOpenCount'] ?? {}),
      totalScreenTime: map['totalScreenTime'] ?? 0,
      sleepWindow: map['sleepWindow'],
      nightWakeups: map['nightWakeups'] ?? 0,
    );
  }
}
