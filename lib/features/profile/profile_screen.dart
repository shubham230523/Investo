import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_radius.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/profile/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // User Profile Info
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary.withAlpha(20),
              child: const Icon(Icons.person_rounded, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              user?.name ?? 'Investor',
              style: AppTypography.h3,
            ),
            Text(
              user?.email ?? 'investor@example.com',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            
            // Profile Options
            _buildOption(
              context,
              icon: Icons.account_balance_wallet_outlined,
              title: 'Wallet',
              onTap: () {},
            ),
            _buildOption(
              context,
              icon: Icons.history_rounded,
              title: 'Transaction History',
              onTap: () => context.push('/profile/transactions'),
            ),
            _buildOption(
              context,
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              onTap: () => context.push('/profile/notifications'),
            ),
            _buildOption(
              context,
              icon: Icons.security_rounded,
              title: 'Security',
              onTap: () {},
            ),
            _buildOption(
              context,
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              onTap: () {},
            ),
            
            const SizedBox(height: 32),
            
            // Logout Button
            OutlinedButton(
              onPressed: () async {
                await ref.read(authStateProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
              ),
              child: const Text('Logout'),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ListTile(
      leading: Icon(icon, color: isDark ? AppColors.textWhite : AppColors.textPrimary),
      title: Text(title, style: AppTypography.bodyLarge),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
