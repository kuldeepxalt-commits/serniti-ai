import 'package:equatable/equatable.dart';

class CourseSessionEntity extends Equatable {
  final String sessionId;
  final String courseId;
  final String title;
  final String audioUrl;
  final int duration; // in seconds
  final int order;

  const CourseSessionEntity({
    required this.sessionId,
    required this.courseId,
    required this.title,
    required this.audioUrl,
    required this.duration,
    required this.order,
  });

  @override
  List<Object?> get props => [
        sessionId,
        courseId,
        title,
        audioUrl,
        duration,
        order,
      ];
}
