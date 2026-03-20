import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_usecases.dart';

class AuthProvider extends ChangeNotifier {
  final AuthUseCases authUseCases;

  AuthProvider({required this.authUseCases}) {
    _init();
  }

  UserEntity? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Temporary storage for OTP flow
  String? _tempEmail;
  String? _tempPassword;
  String? _tempName;
  bool _isForgotPasswordFlow = false;

  UserEntity? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _init() async {
    // 1. Immediate sync-like check from repository
    _currentUser = await authUseCases.getCurrentUser();
    notifyListeners();

    // 2. Listen for future changes
    authUseCases.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      _currentUser = await authUseCases.signInWithEmail(email, password);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password, String name) async {
    _setLoading(true);
    try {
      _currentUser = await authUseCases.signUpWithEmail(email, password, name);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      _currentUser = await authUseCases.signInWithGoogle();
      _setLoading(false);
      return true;
    } catch (e) {
      if (e.toString().contains('aborted')) {
        _setLoading(false);
      } else {
        _setError(e.toString());
      }
      return false;
    }
  }

  Future<bool> sendOTP(String email, {String? password, String? name, bool isForgot = false}) async {
    _setLoading(true);
    _tempEmail = email;
    _tempPassword = password;
    _tempName = name;
    _isForgotPasswordFlow = isForgot;
    
    try {
      final success = await authUseCases.sendOTP(email);
      _setLoading(false);
      return success;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> verifyOTP(String otp) async {
    _setLoading(true);
    try {
      final verified = await authUseCases.verifyOTP(otp);
      if (verified) {
        if (!_isForgotPasswordFlow && _tempEmail != null && _tempPassword != null) {
          // Complete Signup
          _currentUser = await authUseCases.signUpWithEmail(_tempEmail!, _tempPassword!, _tempName ?? "");
        }
        _setLoading(false);
        return true;
      } else {
        _setError("Invalid OTP. Please try again.");
        return false;
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      _setError("Auth Error [${e.code}]: ${e.message}");
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    await authUseCases.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    try {
      await authUseCases.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _isLoading = false;
    _errorMessage = message;
    notifyListeners();
  }
}
