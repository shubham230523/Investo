import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/storage_service.dart';
import 'auth_provider.dart';
import 'onboarding_provider.dart';
import 'stock_provider.dart';

final startupProvider = FutureProvider<void>((ref) async {
  // Initialize Storage
  final storage = ref.read(storageServiceProvider);
  await storage.init();

  // Initialize Auth
  await ref.read(authStateProvider.notifier).checkAuthStatus();

  // Initialize Onboarding
  await ref.read(onboardingStateProvider.notifier).checkOnboardingStatus();
  
  // Start Market Engine
  ref.read(marketEngineProvider).start();
  
  // Artificial delay for splash experience
  await Future.delayed(const Duration(seconds: 2));
});
