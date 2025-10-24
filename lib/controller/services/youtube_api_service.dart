import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class YoutubeApiService {
  final String? _apikey = dotenv.env['YoutubeApiServiceApiKey'];
  Future<List<Map<String, String>>> searchYoutube(String query) async {
    final Uri url = Uri.parse(
      'https://www.googleapis.com/youtube/v3/search'
      '?part=snippet&type=video&maxResults=20&q=$query&key=$_apikey',
    );

    http.Response response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception("YouTube search failed: ${response.body}");
    }
    final data = await jsonDecode(response.body);
    final List<Map<String, String>> resultList = [];
    for (var item in await data['items']) {
      if (await item['id']['kind'] == 'youtube#video') {
        final videoId = await item['id']['videoId'];
        final title = await item['snippet']['title'];
        final thumbnail = await item['snippet']['thumbnails']['default']['url'];

        resultList.add({
          'title': title,
          'thumbnail': thumbnail,
          'link': 'https://www.youtube.com/watch?v=$videoId',
        });
      }
    }
    return resultList;
  }

  Future<List<Map<String, String>>> getTrendingVideos() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    String? cacheData = sharedPreferences.getString('trendingData');
    //  log("Cached Data : $cacheData");
    int timestamp =
        sharedPreferences.getInt('timestamp') ??
        DateTime.now().millisecondsSinceEpoch;
    // log("Timestamp retrieved : $timestamp");
    if (cacheData == null) {
      final Uri url = Uri.parse(
        'https://www.googleapis.com/youtube/v3/search'
        '?part=snippet&type=video&maxResults=20&q=Latest Indian News in English&key=$_apikey',
      );
      http.Response response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception("Failed to load trending videos");
      }
      final data = await jsonDecode(response.body);
      final List<Map<String, String>> resultList = [];
      for (var item in await data['items']) {
        final videoId = await item['id'];
        final title = await item['snippet']['title'];
        final thumbnail = await item['snippet']['thumbnails']['high']['url'];

        resultList.add({
          'title': await title,
          'thumbnail': await thumbnail,
          'link': 'https://www.youtube.com/watch?v=${await videoId}',
        });
      }
      // bool saved =
      await sharedPreferences.setString('trendingData', jsonEncode(resultList));
      await sharedPreferences.setInt(
        'timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );

      // log("Saved to cache : $saved");
      return resultList;
    } else {
      // DateTime cachedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      // log(
      //   "Year : ${cachedTime.year}.Month : ${cachedTime.month}. Day : ${cachedTime.day}. Hour : ${cachedTime.hour}. Minute : ${cachedTime.minute}",
      // );
      bool refresh = DateTime.now().isAfter(
        DateTime.fromMillisecondsSinceEpoch(timestamp + 5 * 60 * 1000),
      );
      // log("${DateTime.fromMillisecondsSinceEpoch(timestamp + 5 * 60 * 1000)}");
      // log("Refresh : $refresh");
      if (refresh) {
        await sharedPreferences.remove('trendingData');
        // log("refreshing after 5 minutes");
        return await getTrendingVideos();
      } else {
        // log("No Need to refresh");
      }
      try {
        List<dynamic> jsonList = await jsonDecode(cacheData);
        List<Map<String, String>> data =
            jsonList
                .map<Map<String, String>>((e) => Map<String, String>.from(e))
                .toList();
        // log("Loaded from cache : $data");
        return data;
      } catch (e) {
        // log("Error while parsing : $e");
        return [];
      }
    }
  }
}
