import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user.dart';
import '../../services/auth_repository.dart';
import '../../mock/mock_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    state = const AsyncValue.loading();
    final user = await _repository.getCurrentUser();
    state = AsyncValue.data(user);
  }

  Future<bool> login(String email, String password) async {
    state = const AsyncValue.loading();
    final user = await _repository.login(email, password);
    if (user != null) {
      state = AsyncValue.data(user);
      return true;
    } else {
      state = const AsyncValue.data(null);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = const AsyncValue.loading();
    final user = await _repository.register(name, email, password);
    if (user != null) {
      state = AsyncValue.data(user);
      return true;
    } else {
      state = const AsyncValue.data(null);
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }

  void updateBalance(double newBalance) {
    if (state.hasValue && state.value != null) {
      state = AsyncValue.data(state.value!.copyWith(balance: newBalance));
    }
  }
}
