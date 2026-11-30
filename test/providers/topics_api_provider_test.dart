import 'dart:convert';

import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/providers/api/topics_api_provider.dart';
import 'package:anpi_report_flutter/repository/api/app_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> requests;
  setUp(() {
    requests = [];
    AppEnv.overrideForTest(AppEnv.fromDefines(
      appEnv: 'development',
      apiBaseUrl: 'https://dev.example.com',
      companyAuthCode: 'x',
      companyId: 'katosansho',
      enableNeonDataApi: 'true',
      enableBetterAuthBridge: '',
      fcmVapidKey: 'x',
      flavor: null,
    ));
  });
  tearDown(() => AppEnv.overrideForTest(null));

  AppApiClient client(Object body) => AppApiClient(
        bearerToken: 'tok',
        httpClient: MockClient((r) async {
          requests.add(r);
          return http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json; charset=utf-8'});
        }),
      );

  Map<String, dynamic> row(int id, String topic, int sort,
          {bool active = true, String? displayName}) =>
      {
        'id': id,
        'name': topic,
        'sort_number': sort,
        'payload': {
          'topic': topic,
          'displayName': displayName ?? '通知_$topic',
          if (!active) 'isActive': false,
        },
      };

  test('GET /api/app/topics を Bearer 付きで呼ぶ', () async {
    await fetchAdminTopics(client({'topics': []}));
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/api/app/topics');
    expect(requests.single.headers['Authorization'], 'Bearer tok');
  });

  test('無効なものを除き sort_number 順に返す', () async {
    final r = await fetchAdminTopics(client({
      'topics': [
        row(1, 'c', 30),
        row(2, 'a', 10),
        row(3, 'off', 5, active: false),
        row(4, 'b', 20),
      ]
    }));
    expect(r.map((t) => t.topic), ['a', 'b', 'c']);
    expect(r.first.displayName, '通知_a');
  });

  test('形が違う行は捨てる（落ちない）', () async {
    final r = await fetchAdminTopics(client({
      'topics': [
        'str',
        null,
        {'id': 1},
        {'id': 2, 'sort_number': 1, 'payload': 'x'},
        {'id': 3, 'sort_number': 1, 'payload': {'topic': '', 'displayName': 'd'}},
        row(5, 'ok', 2),
      ]
    }));
    expect(r.map((t) => t.topic), ['ok']);
  });

  test('topics が無い・空・配列でない', () async {
    expect(await fetchAdminTopics(client({})), isEmpty);
    expect(await fetchAdminTopics(client({'topics': []})), isEmpty);
    expect(await fetchAdminTopics(client({'topics': 'x'})), isEmpty);
  });
}
