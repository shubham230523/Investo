import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers/news_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';

class NewsDetailsScreen extends ConsumerWidget {
  final String newsId;

  const NewsDetailsScreen({
    super.key,
    required this.newsId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsByIdProvider(newsId));

    return newsAsync.when(
      data: (article) {
        if (article == null) {
          return const Scaffold(
            body: Center(child: Text('Article not found')),
          );
        }

        final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    article.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.divider.withAlpha(50),
                      child: const Icon(Icons.broken_image_outlined, size: 64),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.m),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: AppRadius.bS,
                      ),
                      child: Text(
                        article.category.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      article.title,
                      style: AppTypography.h2,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.primary.withAlpha(20),
                          child: Text(
                            article.source[0],
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          article.source,
                          style: AppTypography.labelMedium,
                        ),
                        const Spacer(),
                        Text(
                          dateFormat.format(article.publishedAt),
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Divider(),
                    ),
                    Text(
                      article.description,
                      style: AppTypography.bodyLarge.copyWith(
                        height: 1.8,
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? Colors.white70 
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 48),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.launch_rounded),
                      label: const Text('Read full article at source'),
                    ),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading article')),
    );
  }
}
