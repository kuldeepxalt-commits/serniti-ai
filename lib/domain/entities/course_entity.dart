import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {
  final String courseId;
  final String title;
  final String description;
  final String imageUrl;
  final int sessionsCount;
  final DateTime createdAt;

  const CourseEntity({
    required this.courseId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.sessionsCount,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        courseId,
        title,
        description,
        imageUrl,
        sessionsCount,
        createdAt,
      ];
}
