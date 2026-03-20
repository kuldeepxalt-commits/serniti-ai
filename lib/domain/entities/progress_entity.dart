import 'package:equatable/equatable.dart';

class ProgressEntity extends Equatable {
  final String userId;
  final int totalMinutes;
  final int totalSessions;
  final int streakDays;
  final DateTime lastSessionDate;
  final int detoxTimeMinutes;

  const ProgressEntity({
    required this.userId,
    required this.totalMinutes,
    required this.totalSessions,
    required this.streakDays,
    required this.lastSessionDate,
    this.detoxTimeMinutes = 0,
  });

  @override
  List<Object?> get props => [
        userId,
        totalMinutes,
        totalSessions,
        streakDays,
        lastSessionDate,
        detoxTimeMinutes,
      ];
}
