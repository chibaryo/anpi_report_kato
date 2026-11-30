import 'dart:convert';

import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/providers/api/office_location_api_provider.dart';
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

  test('GET /api/app/masters/branches を呼ぶ', () async {
    await fetchOfficeLocations(client({'items': []}));
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/api/app/masters/branches');
  });

  test('id は数値の文字列、displayName は name。無効も含める', () async {
    final r = await fetchOfficeLocations(client({
      'items': [
        {'id': 3, 'name': '大阪', 'sortNumber': 2, 'isActive': true},
        {'id': 1, 'name': '東京', 'sortNumber': 1, 'isActive': false},
      ]
    }));
    expect(r.length, 2);
    expect(r[0].id, '3');
    expect(r[0].displayName, '大阪');
    expect(r[0].sortNumber, 2);
    expect(r[1].id, '1');
    expect(r[1].displayName, '東京');
  });

  test('形が違う行を捨てる', () async {
    final r = await fetchOfficeLocations(client({
      'items': [
        'x',
        null,
        {'name': '名前だけ'},
        {'id': 'abc', 'name': 'idが数値でない'},
        {'id': 5},
        {'id': 7, 'name': '福岡', 'sortNumber': 9},
      ]
    }));
    expect(r.map((e) => e.id), ['7']);
  });

  test('空・items が配列でない', () async {
    expect(await fetchOfficeLocations(client({'items': []})), isEmpty);
    expect(await fetchOfficeLocations(client({})), isEmpty);
    expect(await fetchOfficeLocations(client({'items': 'x'})), isEmpty);
  });
}
