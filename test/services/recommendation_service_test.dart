import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personal_health_tracker/services/recommendation_service.dart';

void main() {
  test('returns the decoded recommendation response', () async {
    final service = RecommendationService(
      'https://example.test/recommendations',
      apiKey: 'test-key',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['authorization'], 'Bearer test-key');
        expect(jsonDecode(request.body), {'sleepHours': 8});
        return http.Response('{"recommendation":"Keep a steady routine"}', 200);
      }),
    );

    expect(await service.getRecommendations({'sleepHours': 8}), {
      'recommendation': 'Keep a steady routine',
    });
  });

  test('reports a non-success status without swallowing the error', () async {
    final service = RecommendationService(
      'https://example.test/recommendations',
      client: MockClient((_) async => http.Response('{}', 503)),
    );

    await expectLater(
      service.getRecommendations({'sleepHours': 8}),
      throwsA(
        predicate((error) => error.toString().contains('503')),
      ),
    );
  });
}
