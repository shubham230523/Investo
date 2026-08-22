import '../models/user.dart';

abstract class AuthRepository {
  Future<User?> login(String email, String password);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();
  Future<bool> isOnboardingComplete();
  Future<void> setOnboardingComplete();
}
