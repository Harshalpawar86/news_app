import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  Future<String> getInfo({required String link, required String title}) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String? isPresent = await checkAvailableInfo(
      link: link,
      sharedPreferences: sharedPreferences,
    );

    if (isPresent == null) {
      // log("In getInfo");

      final String prompt = '''
I’m giving you a YouTube video link. Please watch the actual video content and provide a short, natural description of what happens in the video.   
- Don't include timestamps or title.   
- It is for my application, so the paragraph should sound like the app wrote it.  
- Don't ask questions; just return the paragraph.  
- Carefully examine the link and take your time.  

Title: $title  
Video Link: $link
''';

      const String model = "gemini-2.5-pro";
      final String? apiKey = dotenv.env['GeminiServiceApiKey'];
      if (apiKey == null) {
        throw Exception("No API Key Found");
      }

      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent",
      );

      final headers = {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey, // 👈 use header, not query param
      };

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final answer =
            data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
        final info =
            answer.isNotEmpty ? answer : "Cannot interpret this video.";
        await sharedPreferences.setString(link, info);
        // log("Info saved in cache.");
        return info;
      } else {
        // log("Error : ${response.statusCode} | Body: ${response.body}");
        return "Failed to get description.";
      }
    } else {
      // log("Info loaded from cache");
      return isPresent;
    }
  }

  Future<String?> checkAvailableInfo({
    required String link,
    required SharedPreferences sharedPreferences,
  }) async {
    return sharedPreferences.getString(link);
  }
}
