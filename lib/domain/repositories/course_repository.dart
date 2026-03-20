import '../entities/course_entity.dart';
import '../entities/course_session_entity.dart';

abstract class CourseRepository {
  Future<List<CourseEntity>> getAllCourses();
  Future<CourseEntity> getCourseById(String courseId);
  Future<List<CourseSessionEntity>> getCourseSessions(String courseId);
}
