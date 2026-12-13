import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personal_health_tracker/services/data_analysis_service.dart';

void main() {
  test('returns the decoded analysis response', () async {
    final service = DataAnalysisService(
      apiUrl: 'https://example.test/analyze',
      apiKey: 'test-key',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['authorization'], 'Bearer test-key');
        expect(jsonDecode(request.body), {'steps': 1200});
        return http.Response('{"status":"success"}', 200);
      }),
    );

    expect(await service.analyzeData({'steps': 1200}), {
      'status': 'success',
    });
  });

  test('reports a non-success status without swallowing the error', () async {
    final service = DataAnalysisService(
      apiUrl: 'https://example.test/analyze',
      client: MockClient((_) async => http.Response('{}', 503)),
    );

    await expectLater(
      service.analyzeData({'steps': 1200}),
      throwsA(
        predicate((error) => error.toString().contains('503')),
      ),
    );
  });
}
