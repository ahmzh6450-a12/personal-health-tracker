import 'dart:convert';

import 'package:http/http.dart' as http;

class RecommendationService {
  RecommendationService(
    this.apiUrl, {
    this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiUrl;
  final String? apiKey;
  final http.Client _client;

  Future<Map<String, dynamic>> getRecommendations(
    Map<String, dynamic> userData,
  ) async {
    final response = await _client
        .post(
          Uri.parse(apiUrl),
          headers: {
            'Content-Type': 'application/json',
            if (apiKey != null) 'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode(userData),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('فشل الحصول على التوصيات: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('استجابة التوصيات ليست كائن JSON.');
    }
    return decoded;
  }

  void close() => _client.close();
}
