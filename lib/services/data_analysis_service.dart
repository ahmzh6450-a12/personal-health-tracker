import 'dart:convert';

import 'package:http/http.dart' as http;

class DataAnalysisService {
  DataAnalysisService({
    required this.apiUrl,
    this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiUrl;
  final String? apiKey;
  final http.Client _client;

  Future<Map<String, dynamic>> analyzeData(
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
      throw Exception('فشل تحليل البيانات: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('استجابة تحليل البيانات ليست كائن JSON.');
    }
    return decoded;
  }

  void close() => _client.close();
}
