class NewsArticle {
  final String id;
  final String title;
  final String source;
  final DateTime publishedAt;
  final String imageUrl;
  final String category;
  final String description;
  final String? url;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.source,
    required this.publishedAt,
    required this.imageUrl,
    required this.category,
    required this.description,
    this.url,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'source': source,
      'publishedAt': publishedAt.toIso8601String(),
      'imageUrl': imageUrl,
      'category': category,
      'description': description,
      'url': url,
    };
  }

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      id: json['id'] as String,
      title: json['title'] as String,
      source: json['source'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      url: json['url'] as String?,
    );
  }
}
