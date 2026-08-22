import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/auth_repository.dart';
import '../../core/storage/storage_service.dart';
import 'auth_provider.dart';

final onboardingStateProvider = StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(storageServiceProvider),
  );
});

class OnboardingNotifier extends StateNotifier<bool> {
  final AuthRepository _repository;
  final StorageService _storage;
  static const String _onboardingKey = 'onboarding_complete';

  OnboardingNotifier(this._repository, this._storage) : super(false) {
    checkOnboardingStatus();
  }

  Future<void> checkOnboardingStatus() async {
    // Check both local storage and repository (mock)
    final isComplete = _storage.getBool(_onboardingKey);
    state = isComplete || await _repository.isOnboardingComplete();
  }

  Future<void> completeOnboarding() async {
    await _storage.setBool(_onboardingKey, true);
    await _repository.setOnboardingComplete();
    state = true;
  }
}
