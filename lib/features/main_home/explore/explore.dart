import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'package:news_app/models/article_model.dart';
import 'package:news_app/services/news_service.dart';
import 'package:news_app/services/search_delegate.dart';
import 'package:url_launcher/url_launcher.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<List<Article>> _newsFuture;
  String _selectedCategory = 'Technology'; // التصنيف الافتراضي
  final List<String> _categories = [
    "Travel",
    "Technology",
    "Business",
    "Entertainment",
  ];

  @override
  void initState() {
    super.initState();
    _fetchNews(_selectedCategory);
  }

  void _fetchNews(String category) {
    setState(() {
      _selectedCategory = category;
      _newsFuture = NewsService().fetchTopHeadlines(category: category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: const Color(0xFFE9EEFA)),
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Explore",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () {
                  showSearch(context: context, delegate: NewsSearchDelegate());
                },
                icon: const Icon(Icons.search, size: 30),
              ),
            ],
          ),
        ),
        // Categories Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: _categories
                .map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ActionChip(
                      label: Text(cat),
                      backgroundColor: _selectedCategory == cat
                          ? Colors.blue
                          : Colors.blue.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: _selectedCategory == cat
                            ? Colors.white
                            : Colors.black,
                      ),
                      onPressed: () => _fetchNews(cat),
                      side: BorderSide.none,
                      shape: StadiumBorder(),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Article>>(
            future: _newsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No news found'));
              }

              final articles = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  if (index == 0) return _buildFeaturedItem(articles[index]);
                  return _buildNewsItem(articles[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedItem(Article article) {
    final box = Hive.box<Article>('favorites');
    final isSaved = box.containsKey(article.title);

    return InkWell(
      onTap: () async {
        if (article.url != null) {
          final Uri uri = Uri.parse(article.url!);
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            throw Exception('Could not launch ${article.url}');
          }
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: article.urlToImage != null
                ? Image.network(
                    article.urlToImage!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(height: 200, color: Colors.grey),
                  )
                : Container(height: 200, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 10),
          Text(
            article.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          IconButton(
            onPressed: () {
              if (isSaved) {
                box.delete(article.title);
              } else {
                box.put(article.title, article);
              }
              setState(() {});
            },
            icon: Icon(isSaved ? Icons.menu_book : Icons.menu_book_outlined),
            color: isSaved ? Colors.blue : null,
          ),
        ],
      ),
    );
  }

  Widget _buildNewsItem(Article article) {
    final box = Hive.box<Article>('favorites');
    final isSaved = box.containsKey(article.title);

    return InkWell(
      onTap: () async {
        if (article.url != null) {
          final Uri uri = Uri.parse(article.url!);
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            throw Exception('Could not launch ${article.url}');
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 150,
                        child: Text(
                          "${article.author ?? 'Unknown'} • ${article.publishedAt.split('T')[0]}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          maxLines: 1,

                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (isSaved) {
                            box.delete(article.title);
                          } else {
                            box.put(article.title, article);
                          }
                          setState(() {});
                        },
                        icon: Icon(
                          isSaved ? Icons.menu_book : Icons.menu_book_outlined,
                        ),
                        color: isSaved ? Colors.blue : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: article.urlToImage != null
                  ? Image.network(
                      article.urlToImage!,
                      width: 100,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(width: 100, height: 80, color: Colors.grey),
                    )
                  : Container(
                      width: 100,
                      height: 80,
                      color: Colors.grey.shade300,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
