import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:news_app/models/article_model.dart';

class HiveHelper {
  static const String favoritesBox = 'favorites';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register the generated adapter
    Hive.registerAdapter(ArticleAdapter());

    // Open the box
    await Hive.openBox<Article>(favoritesBox);
  }
}
