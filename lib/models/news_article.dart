class NewsArticle {
  final String id;
  final String title;
  final String source;
  final DateTime publishedAt;
  final String imageUrl;
  final String? url;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.source,
    required this.publishedAt,
    required this.imageUrl,
    this.url,
  });
}
