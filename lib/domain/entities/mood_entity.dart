import 'package:equatable/equatable.dart';

class MoodEntity extends Equatable {
  final String userId;
  final String mood;
  final DateTime date;

  const MoodEntity({
    required this.userId,
    required this.mood,
    required this.date,
  });

  @override
  List<Object?> get props => [
        userId,
        mood,
        date,
      ];
}
