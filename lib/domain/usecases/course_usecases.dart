import '../../domain/entities/course_entity.dart';
import '../../domain/entities/course_session_entity.dart';
import '../../domain/repositories/course_repository.dart';

class CourseUseCases {
  final CourseRepository repository;

  CourseUseCases(this.repository);

  Future<List<CourseEntity>> getAllCourses() => repository.getAllCourses();
  Future<CourseEntity> getCourseById(String courseId) => repository.getCourseById(courseId);
  Future<List<CourseSessionEntity>> getCourseSessions(String courseId) => repository.getCourseSessions(courseId);
}
