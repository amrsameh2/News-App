import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:news_app/models/article_model.dart';

class NewsService {
  final String apiKey = '4e970e2e8d934c93b115b39560239918';

  Future<List<Article>> fetchTopHeadlines({String? category}) async {
    String urlString =
        'https://newsapi.org/v2/top-headlines?country=us&apiKey=$apiKey';

    if (category != null && category.isNotEmpty) {
      if (category.toLowerCase() == 'travel')
        urlString += '&q=travel';
      else
        urlString += '&category=${category.toLowerCase()}';
    }

    final url = Uri.parse(urlString);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> articlesJson = data['articles'];
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }

  Future<List<Article>> searchNews({required String query}) async {
    final url = Uri.parse(
      'https://newsapi.org/v2/everything?q=$query&apiKey=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> articlesJson = data['articles'];
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }
}
