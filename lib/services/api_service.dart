import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/article.dart';

class ApiService {
  static const String _baseUrl = 'https://newsapi.org/v2/top-headlines';

  Future<List<Article>> fetchNews() async {
    final String? apiKey = dotenv.env['NEWS_API_KEY'];

    if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw Exception(
        'Chưa cấu hình NEWS_API_KEY trong file .env.\n'
        'Đăng ký tại https://newsapi.org/register để lấy key miễn phí.',
      );
    }

    final Uri url = Uri.parse(
      '$_baseUrl?country=us&pageSize=30&apiKey=$apiKey',
    );

    try {
      final response = await http.get(url).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            jsonDecode(response.body) as Map<String, dynamic>;

        if (body['status'] != 'ok') {
          throw Exception(body['message'] ?? 'Phản hồi API không hợp lệ');
        }

        final List<dynamic> articles = body['articles'] as List<dynamic>;
        return articles
            .map((e) => Article.fromJson(e as Map<String, dynamic>))
            .where((a) => a.title != '[Removed]')
            .toList();
      } else {
        throw Exception('Lỗi server: HTTP ${response.statusCode}');
      }
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Lỗi không xác định: $e');
    }
  }
}
