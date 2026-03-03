class Article {
  final String title;
  final String? description;
  final String? urlToImage;
  final String sourceName;
  final String publishedAt;
  final String? url;
  final String? content;

  const Article({
    required this.title,
    this.description,
    this.urlToImage,
    required this.sourceName,
    required this.publishedAt,
    this.url,
    this.content,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: (json['title'] as String?) ?? 'Không có tiêu đề',
      description: json['description'] as String?,
      urlToImage: json['urlToImage'] as String?,
      sourceName:
          (json['source'] as Map<String, dynamic>?)?['name'] as String? ??
          'Nguồn không xác định',
      publishedAt: (json['publishedAt'] as String?) ?? '',
      url: json['url'] as String?,
      content: json['content'] as String?,
    );
  }
}
