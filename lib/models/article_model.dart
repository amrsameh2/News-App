import 'package:hive_ce/hive.dart';

part 'article_model.g.dart';

@HiveType(typeId: 0)
class Article {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final String? author;
  @HiveField(2)
  final String? description;
  @HiveField(3)
  final String? urlToImage;
  @HiveField(4)
  final String publishedAt;
  @HiveField(5)
  final String? url;

  Article(
    this.url, {
    required this.title,
    this.author,
    this.description,
    this.urlToImage,
    required this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      json['url'],
      title: json['title'] ?? 'No Title',
      author: json['author'],
      description: json['description'],
      urlToImage: json['urlToImage'],
      publishedAt: json['publishedAt'] ?? '',
    );
  }
}
