import '../models/news_article.dart';
import '../services/news_repository.dart';
import 'mock_data.dart';

class MockNewsRepository implements NewsRepository {
  @override
  Future<List<NewsArticle>> getMarketNews() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return MockData.news;
  }

  @override
  Future<NewsArticle?> getNewsById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return MockData.news.firstWhere((article) => article.id == id);
    } catch (e) {
      return null;
    }
  }
}
