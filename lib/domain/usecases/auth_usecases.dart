import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthUseCases {
  final AuthRepository repository;

  AuthUseCases(this.repository);

  Future<UserEntity?> getCurrentUser() => repository.getCurrentUser();
  Future<UserEntity> signInWithEmail(String email, String pwd) => repository.signInWithEmail(email, pwd);
  Future<UserEntity> signUpWithEmail(String email, String pwd, String name) => repository.signUpWithEmail(email, pwd, name);
  Future<UserEntity> signInWithGoogle() => repository.signInWithGoogle();
  Future<void> signOut() => repository.signOut();
  Future<void> resetPassword(String email) => repository.resetPassword(email);
  Future<bool> sendOTP(String email) => repository.sendOTP(email);
  Future<bool> verifyOTP(String otp) => repository.verifyOTP(otp);
  Stream<UserEntity?> get authStateChanges => repository.authStateChanges;
  Future<String?> getIdToken() => repository.getIdToken();
}
