import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/news_article.dart';
import '../../services/news_repository.dart';
import '../../mock/mock_news_repository.dart';

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return MockNewsRepository();
});

final newsListProvider = FutureProvider<List<NewsArticle>>((ref) async {
  return ref.watch(newsRepositoryProvider).getMarketNews();
});

final newsByIdProvider = FutureProvider.family<NewsArticle?, String>((ref, id) async {
  return ref.watch(newsRepositoryProvider).getNewsById(id);
});
