import '../../domain/entities/course_session_entity.dart';

class CourseSessionModel extends CourseSessionEntity {
  const CourseSessionModel({
    required super.sessionId,
    required super.courseId,
    required super.title,
    required super.audioUrl,
    required super.duration,
    required super.order,
  });

  factory CourseSessionModel.fromMap(Map<String, dynamic> map, String id) {
    return CourseSessionModel(
      sessionId: id,
      courseId: map['courseId'] ?? '',
      title: map['title'] ?? '',
      audioUrl: map['audioUrl'] ?? '',
      duration: map['duration'] ?? 0,
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'audioUrl': audioUrl,
      'duration': duration,
      'order': order,
    };
  }
}
