import 'dart:convert';

import 'package:news_app/model/news_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NewsApiService {
  static String? apiKey = dotenv.env['NewsApiServiceApiKey'];
  static const baseUrl = "https://gnews.io/api/v4";
  static const int pageSize = 10;

  final Map<String, List<NewsModel>> _allArticles = {};

  Future<List<NewsModel>> getNewsBycategory(
    String category, {
    int page = 1,
    int itemsPerPage = pageSize,
    bool forceRefresh = false,
  }) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? categoryListString = sharedPreferences.getString(
      'news_cache_$category',
    );
    // log("from cache : $categoryListString");
    if (categoryListString != null) {
      int timestamp =
          sharedPreferences.getInt("${category}_timestamp") ??
          DateTime.now().millisecondsSinceEpoch;
      bool refresh = DateTime.now().isAfter(
        DateTime.fromMillisecondsSinceEpoch(timestamp + 30 * 60 * 1000),
      );
      if (refresh) {
        //  log("Need refresh...");
        await sharedPreferences.remove('news_cache_$category');
        await sharedPreferences.remove("${category}_timestamp");
        return await _fetchNewsFromApi(category);
      } else {
        final cacheData = await jsonDecode(categoryListString);
        final List<dynamic> newsMapList = await cacheData['data'];
        return newsMapList
            .map(
              (newsMap) => NewsModel(
                title: newsMap['title'],
                link: newsMap['link'],
                imageLink: newsMap['imageLink'],
                description: newsMap['description'],
                publishedAt: newsMap['publishedAt'],
                sourceName: newsMap['sourceName'],
                sourceLink: newsMap['sourceLink'],
              ),
            )
            .toList();
      }
    } else {
      return await _fetchNewsFromApi(category);
    }
  }

  Future<List<NewsModel>> _fetchNewsFromApi(String category) async {
    try {
      const endpoint = '/top-headlines';
      final queryParameters = {
        'country': 'in',
        'lang': 'en',
        'max': '10',
        'apikey': apiKey,
        if (category.toLowerCase() != "general")
          'topic': category.toLowerCase(),
      };
      final uri = Uri.https('gnews.io', '/api/v4$endpoint', queryParameters);

      http.Response response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = await jsonDecode(response.body);
        final articles = await data['articles'];

        final List<NewsModel> newsList = [];
        for (var article in articles) {
          final source = await article['source'];
          newsList.add(
            NewsModel(
              title: await article['title'],
              link: await article['url'],
              imageLink: await article['image'],
              description: await article['content'],
              publishedAt: await article['publishedAt'],
              sourceName: await source['name'],
              sourceLink: await source['url'],
            ),
          );
        }

        _allArticles[category] = newsList;

        await _cacheNews(category, newsList);

        // Return the first page
        int end = newsList.length >= pageSize ? pageSize : newsList.length;
        return newsList.sublist(0, end);
      } else {
        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future _cacheNews(String category, List<NewsModel> newsList) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final List<Map<String, dynamic>> newsMapList =
          newsList.map((news) {
            return {
              'title': news.title,
              'link': news.link,
              'imageLink': news.imageLink,
              'description': news.description,
              'publishedAt': news.publishedAt,
              'sourceName': news.sourceName,
              'sourceLink': news.sourceLink,
            };
          }).toList();

      final cacheData = {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'data': newsMapList,
      };
      await prefs.setString('news_cache_$category', jsonEncode(cacheData));
      await prefs.setInt(
        "${category}_timestamp",
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      //      log('Cache error: $e');
    }
  }

  Future<List<NewsModel>> searchNews(String query) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? cachedSearch = sharedPreferences.getString("${query}_searchkey");
    if (cachedSearch == null) {
      final String url =
          '$baseUrl/search?q=$query&lang=en&max=10&apikey=$apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonData = await json.decode(response.body);

        final List articles = await jsonData['articles'];
        List<NewsModel> newsList =
            articles.map((article) {
              return NewsModel(
                title: article['title'] ?? '',
                link: article['url'] ?? '',
                imageLink: article['image'] ?? '',
                description: article['content'] ?? '',
                publishedAt: article['publishedAt'] ?? '',
                sourceName: article['source']['name'] ?? '',
                sourceLink: article['source']['url'] ?? '',
              );
            }).toList();
        final List<Map<String, dynamic>> newsMapList =
            newsList.map((news) {
              return {
                'title': news.title,
                'link': news.link,
                'imageLink': news.imageLink,
                'description': news.description,
                'publishedAt': news.publishedAt,
                'sourceName': news.sourceName,
                'sourceLink': news.sourceLink,
              };
            }).toList();
        final cacheData = {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'data': newsMapList,
        };
        await sharedPreferences.setString(
          "${query}_searchkey",
          jsonEncode(cacheData),
        );
        //  log("Search result fetched from api");
        return newsList;
      } else {
        throw Exception('Failed to load news');
      }
    } else {
      dynamic list = await jsonDecode(cachedSearch);
      final List<dynamic> newsMapList = await list['data'];
      //     log("Search resuly fetched from cache...");
      return newsMapList
          .map(
            (newsMap) => NewsModel(
              title: newsMap['title'],
              link: newsMap['link'],
              imageLink: newsMap['imageLink'],
              description: newsMap['description'],
              publishedAt: newsMap['publishedAt'],
              sourceName: newsMap['sourceName'],
              sourceLink: newsMap['sourceLink'],
            ),
          )
          .toList();
    }
  }
}
