import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/connectivity_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

class OfflineIndicator extends ConsumerWidget {
  const OfflineIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectivityProvider);
    
    if (status == ConnectivityStatus.online) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: AppColors.error.withAlpha(200),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: AppSpacing.m),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, color: Colors.white, size: 14),
          const SizedBox(width: 8),
          Text(
            'Offline Mode - Using cached data',
            style: AppTypography.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
