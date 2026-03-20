import '../../domain/entities/course_entity.dart';
import '../../domain/entities/course_session_entity.dart';
import '../../domain/repositories/course_repository.dart';
import '../datasources/firebase_remote_data_source.dart';

class CourseRepositoryImpl implements CourseRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  CourseRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<CourseEntity>> getAllCourses() async {
    return await remoteDataSource.getAllCourses();
  }

  @override
  Future<CourseEntity> getCourseById(String courseId) async {
    return await remoteDataSource.getCourseById(courseId);
  }

  @override
  Future<List<CourseSessionEntity>> getCourseSessions(String courseId) async {
    return await remoteDataSource.getCourseSessions(courseId);
  }
}
