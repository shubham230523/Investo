import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/settings_provider.dart';
import '../../app/providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/responsive_layout.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          children: [
            _buildSectionHeader('Theme'),
            _buildThemeTile(context, settings, settingsNotifier),
            const Divider(),
            _buildSectionHeader('Preferences'),
            _buildSwitchTile(
              title: 'Enable Notifications',
              value: settings.notificationsEnabled,
              onChanged: settingsNotifier.setNotificationsEnabled,
              icon: Icons.notifications_outlined,
            ),
            _buildSwitchTile(
              title: 'Biometric Lock',
              value: settings.biometricLockEnabled,
              onChanged: settingsNotifier.setBiometricLockEnabled,
              icon: Icons.fingerprint_rounded,
            ),
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Language'),
              subtitle: Text(settings.language),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showLanguageDialog(context, settings, settingsNotifier),
            ),
            const Divider(),
            _buildSectionHeader('Support & Legal'),
            _buildNavigationTile(context, 'Privacy Policy', Icons.privacy_tip_outlined, () {}),
            _buildNavigationTile(context, 'Terms of Service', Icons.description_outlined, () {}),
            _buildNavigationTile(context, 'About Investo', Icons.info_outline_rounded, () {}),
            const Divider(),
            _buildSectionHeader('Account Actions'),
            _buildActionTile(
              context,
              'Clear Cache',
              Icons.delete_sweep_outlined,
              () => _handleClearCache(context, settingsNotifier),
            ),
            _buildActionTile(
              context,
              'Logout',
              Icons.logout_rounded,
              () => _handleLogout(context, ref),
              color: AppColors.error,
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, 16, AppSpacing.m, 8),
      child: Text(
        title,
        style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildThemeTile(BuildContext context, SettingsState settings, SettingsNotifier notifier) {
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: const Text('App Theme'),
      subtitle: Text(_getThemeLabel(settings.themeMode)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _showThemeDialog(context, settings, notifier),
    );
  }

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system: return 'System Default';
      case ThemeMode.light: return 'Light Mode';
      case ThemeMode.dark: return 'Dark Mode';
    }
  }

  void _showThemeDialog(BuildContext context, SettingsState settings, SettingsNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(context, 'System Default', ThemeMode.system, settings.themeMode, notifier),
            _buildThemeOption(context, 'Light Mode', ThemeMode.light, settings.themeMode, notifier),
            _buildThemeOption(context, 'Dark Mode', ThemeMode.dark, settings.themeMode, notifier),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context, String label, ThemeMode mode, ThemeMode current, SettingsNotifier notifier) {
    return ListTile(
      title: Text(label),
      leading: Radio<ThemeMode>(
        value: mode,
        groupValue: current,
        onChanged: (val) {
          if (val != null) {
            notifier.setThemeMode(val);
            Navigator.pop(context);
          }
        },
        activeColor: AppColors.primary,
      ),
      onTap: () {
        notifier.setThemeMode(mode);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.primary,
      ),
    );
  }

  Widget _buildNavigationTile(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  Widget _buildActionTile(BuildContext context, String title, IconData icon, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsState settings, SettingsNotifier notifier) {
    final languages = ['English', 'Hindi', 'Marathi', 'Gujarati', 'Bengali'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languages.length,
            itemBuilder: (context, index) {
              final lang = languages[index];
              return ListTile(
                title: Text(lang),
                leading: Radio<String>(
                  value: lang,
                  groupValue: settings.language,
                  onChanged: (val) {
                    if (val != null) {
                      notifier.setLanguage(val);
                      Navigator.pop(context);
                    }
                  },
                  activeColor: AppColors.primary,
                ),
                onTap: () {
                  notifier.setLanguage(lang);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleClearCache(BuildContext context, SettingsNotifier notifier) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    await notifier.clearCache();
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache cleared successfully')),
      );
    }
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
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
