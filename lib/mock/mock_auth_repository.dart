import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/auth_repository.dart';
import 'mock_data.dart';

class MockAuthRepository implements AuthRepository {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _onboardingCompleteKey = 'onboarding_complete';

  @override
  Future<User?> login(String email, String password) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    // Simple mock logic: any valid-looking email and password works for demo
    if (email.contains('@') && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      return MockData.demoUser;
    }
    return null;
  }

  @override
  Future<User?> register(String name, String email, String password) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    if (email.contains('@') && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, true);
      return User(id: 'user_new', name: name, email: email, mobile: '+91 0000000000', kycStatus: KYCStatus.notStarted);
    }
    return null;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
  }

  @override
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  @override
  Future<User?> getCurrentUser() async {
    final loggedIn = await isLoggedIn();
    if (loggedIn) {
      return MockData.demoUser;
    }
    return null;
  }

  @override
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompleteKey) ?? false;
  }

  @override
  Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompleteKey, true);
  }
}
