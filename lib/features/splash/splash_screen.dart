import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/providers/auth_provider.dart';
import '../../app/providers/onboarding_provider.dart';
import '../../app/providers/startup_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _navigateToNext() {
    if (!mounted) return;

    final onboardingComplete = ref.read(onboardingStateProvider);
    if (!onboardingComplete) {
      context.go('/onboarding');
      return;
    }

    final authState = ref.read(authStateProvider);
    authState.when(
      data: (user) {
        if (user != null) {
          context.go('/home');
        } else {
          context.go('/login');
        }
      },
      loading: () {}, // Handled by startupProvider
      error: (_, __) => context.go('/login'),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to startup completion
    ref.listen(startupProvider, (previous, next) {
      next.when(
        data: (_) => _navigateToNext(),
        loading: () {},
        error: (err, stack) {
          // Log error and try to proceed to login
          debugPrint('Startup Error: $err');
          context.go('/login');
        },
      );
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Premium Logo Treatment
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(isDark ? 30 : 20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.trending_up_rounded,
                    size: 80,
                    color: AppColors.primary,
                  ),
                )
                    .animate()
                    .scale(
                      duration: 800.ms,
                      curve: Curves.easeOutBack,
                      begin: const Offset(0.5, 0.5),
                    )
                    .fadeIn(duration: 800.ms)
                    .shimmer(delay: 1.seconds, duration: 1.5.seconds),
                const SizedBox(height: 32),
                Text(
                  'INVESTO',
                  style: AppTypography.h1.copyWith(
                    color: isDark ? AppColors.textWhite : AppColors.textPrimary,
                    letterSpacing: 8,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .moveY(begin: 30, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 8),
                Text(
                  'Invest in your future',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 1.2,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 600.ms)
                    .moveY(begin: 20, end: 0, curve: Curves.easeOutCubic),
              ],
            ),
          ),
          // Simple loading indicator at the bottom
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 2,
                child: LinearProgressIndicator(
                  backgroundColor: AppColors.primary.withAlpha(20),
                  color: AppColors.primary,
                ),
              ),
            ).animate().fadeIn(delay: 1.2.seconds),
          ),
        ],
      ),
    );
  }
}
