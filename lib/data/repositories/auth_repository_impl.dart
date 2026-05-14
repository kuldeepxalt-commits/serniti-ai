import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<UserEntity?> get authStateChanges => remoteDataSource.authStateChanges;

  @override
  Future<UserEntity?> getCurrentUser() async {
    return await remoteDataSource.getCurrentUser();
  }

  @override
  Future<void> resetPassword(String email) async {
    return await remoteDataSource.resetPassword(email);
  }

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    return await remoteDataSource.signInWithEmail(email, password);
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    return await remoteDataSource.signInWithGoogle();
  }

  @override
  Future<void> signOut() async {
    return await remoteDataSource.signOut();
  }

  @override
  Future<UserEntity> signUpWithEmail(String email, String password, String name) async {
    return await remoteDataSource.signUpWithEmail(email, password, name);
  }

  @override
  Future<bool> sendOTP(String email) async {
    return await remoteDataSource.sendOTP(email);
  }

  @override
  Future<bool> verifyOTP(String otp) async {
    return await remoteDataSource.verifyOTP(otp);
  }

  @override
  Future<String?> getIdToken() async {
    return await remoteDataSource.getIdToken();
  }
}
