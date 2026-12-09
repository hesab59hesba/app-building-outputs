/// A single news story shown in the feed.
class Article {
  const Article({
    required this.title,
    required this.url,
    required this.imageUrl,
    required this.domain,
    required this.language,
    required this.sourceCountry,
    required this.publishedAt,
  });

  final String title;
  final String url;
  final String imageUrl;
  final String domain;
  final String language;
  final String sourceCountry;
  final DateTime publishedAt;
}
