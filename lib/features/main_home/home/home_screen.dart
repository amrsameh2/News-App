import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:news_app/models/article_model.dart';
import 'package:url_launcher/url_launcher.dart';

class Home_screen extends StatefulWidget {
  const Home_screen({super.key});

  @override
  State<Home_screen> createState() => _Home_screenState();
}

class _Home_screenState extends State<Home_screen> {
  // 2. دالة جلب البيانات
  Future<List<Article>> fetchNews() async {
    const String apiKey = '4e970e2e8d934c93b115b39560239918';
    const String url =
        'https://newsapi.org/v2/top-headlines?country=us&apiKey=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      Map<String, dynamic> data = jsonDecode(response.body);
      List<dynamic> articlesJson = data['articles'];
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: fetchNews(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return const Center(child: Text("لا توجد أخبار حالياً"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("لا توجد أخبار حالياً"));
        }

        final articles = snapshot.data!;

        return SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                height: 70,
                decoration: const BoxDecoration(color: Color(0xFFE9EEFA)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Sun 9 April, 2023",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.wb_sunny, color: Colors.orange[400]),
                        const SizedBox(width: 5),
                        const Text("Sunny 32°C"),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Horizontal Feature List (عرض أول 5 أخبار مثلاً)
                    SizedBox(
                      height: 350,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: articles.length > 5 ? 5 : articles.length,
                        itemBuilder: (context, index) {
                          return _buildFeatureCard(articles[index]);
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Just For You Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Just For You",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text("See More"),
                        ),
                      ],
                    ),
                    // تكملة القائمة بشكل رأسي
                    // ListView.builder(
                    //   shrinkWrap: true,
                    //   physics: const NeverScrollableScrollPhysics(),
                    //   itemCount: articles.length,
                    //   itemBuilder: (context, index) {
                    //     return _buildVerticalCard(articles[index]);
                    //   },
                    // ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // الكارت الأفقي (زي اللي في الصورة)
  Widget _buildFeatureCard(Article article) {
    final box = Hive.box<Article>('favorites');
    final isSaved = box.containsKey(article.title);

    return Column(
      children: [
        InkWell(
          onTap: () async {
            if (article.url != null) {
              final Uri uri = Uri.parse(article.url!);
              if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                print("erorrrrr");
              }
            }
          },
          child: Container(
            width: 280,
            margin: const EdgeInsets.only(right: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    article.urlToImage!,
                    height: 220,
                    width: 280,
                    fit: BoxFit.cover,
                    // التعامل مع خطأ تحميل الصورة
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 220,
                      width: 280,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("${article.author}", style: TextStyle(color: Colors.grey)),
            const SizedBox(width: 130),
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
      ],
    );
  }

  // الكارت الرأسي لقسم Just For You
  Widget _buildVerticalCard(Article article) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: () async {
                if (article.url != null) {
                  final Uri uri = Uri.parse(article.url!);
                  if (!await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  )) {
                    throw Exception('Could not launch ${article.url}');
                  }
                }
              },
              child: Image.network(
                article.urlToImage!,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.publishedAt,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  article.title,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
