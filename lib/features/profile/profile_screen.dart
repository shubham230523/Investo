import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_radius.dart';
import '../../models/user.dart';
import '../../core/utils/responsive_layout.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          child: Column(
            children: [
              _buildUserHeader(context, user),
              const SizedBox(height: 24),
              _buildSection(context, 'Trading & Payments', [
                _ProfileOption(
                  icon: Icons.account_balance_outlined,
                  title: 'Bank Accounts',
                  onTap: () {},
                ),
                _ProfileOption(
                  icon: Icons.payment_outlined,
                  title: 'UPI',
                  onTap: () {},
                ),
                _ProfileOption(
                  icon: Icons.badge_outlined,
                  title: 'Demat Account',
                  onTap: () {},
                ),
                _ProfileOption(
                  icon: Icons.people_outline_rounded,
                  title: 'Nominee',
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 16),
              _buildSection(context, 'App Settings', [
                _ProfileOption(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  onTap: () => context.push('/profile/notifications'),
                ),
                _ProfileOption(
                  icon: Icons.notifications_active_outlined,
                  title: 'Price Alerts',
                  onTap: () => context.push('/profile/alerts'),
                ),
                _ProfileOption(
                  icon: Icons.security_rounded,
                  title: 'Security',
                  onTap: () {},
                ),
                _ProfileOption(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () => context.push('/profile/settings'),
                ),
              ]),
              const SizedBox(height: 16),
              _buildSection(context, 'Support', [
                _ProfileOption(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () {},
                ),
                _ProfileOption(
                  icon: Icons.info_outline_rounded,
                  title: 'About Investo',
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                child: OutlinedButton(
                  onPressed: () => _handleLogout(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
                  ),
                  child: const Text('Logout'),
                ),
              ),
              const SizedBox(height: 48),
              Text(
                'Version 1.0.0 (34)',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, User? user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.primary.withAlpha(20),
            child: const Icon(Icons.person_rounded, size: 40, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Investor',
                  style: AppTypography.h3,
                ),
                Text(
                  user?.email ?? '',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                Text(
                  user?.mobile ?? '',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                _buildKYCBadge(user?.kycStatus ?? KYCStatus.notStarted),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildKYCBadge(KYCStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case KYCStatus.verified:
        color = AppColors.success;
        label = 'Verified';
        icon = Icons.verified_rounded;
        break;
      case KYCStatus.pending:
        color = AppColors.warning;
        label = 'KYC Pending';
        icon = Icons.pending_rounded;
        break;
      case KYCStatus.rejected:
        color = AppColors.error;
        label = 'KYC Rejected';
        icon = Icons.error_rounded;
        break;
      case KYCStatus.notStarted:
        color = AppColors.textSecondary;
        label = 'Complete KYC';
        icon = Icons.info_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: AppRadius.bXs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 8),
          child: Text(
            title,
            style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
          ),
        ),
        ...children,
      ],
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from your account?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(authStateProvider.notifier).logout();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(5),
          borderRadius: AppRadius.bS,
        ),
        child: Icon(icon, size: 20, color: isDark ? AppColors.textWhite : AppColors.textPrimary),
      ),
      title: Text(title, style: AppTypography.bodyLarge),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
    );
  }
}
