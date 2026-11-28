import 'dart:convert';

import 'package:anpi_report_flutter/repository/api/app_api_client.dart';
import 'package:anpi_report_flutter/repository/betterauth/session_repository.dart';
import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> requests;

  setUp(() {
    AppEnv.overrideForTest(AppEnv.fromDefines(
      appEnv: 'development',
      apiBaseUrl: 'http://localhost:5366',
      companyAuthCode: 'x',
      companyId: 'katosansho',
      enableNeonDataApi: 'true',
      enableBetterAuthBridge: '',
      fcmVapidKey: 'v',
    ));
    FlutterSecureStorage.setMockInitialValues({
      'betterAuthBearerToken': 'secret-token',
      'betterAuthUserEmail': 'a@example.com',
      'betterAuthUserId': 'u1',
    });
    requests = [];
  });
  tearDown(() => AppEnv.overrideForTest(null));

  SessionRepository build(MockClientHandler handler) => SessionRepository(
        storage: const FlutterSecureStorage(),
        apiClient: AppApiClient(
          httpClient: MockClient((r) async {
            requests.add(r);
            return handler(r);
          }),
        ),
        deviceIdentity: () async => (udid: 'dev-1', platform: 'android'),
      );

  test('ログアウトで DELETE /api/app/devices を udid・platform 付きで送る', () async {
    final repo = build((_) async => http.Response('{"ok":true}', 200));
    await repo.signOut();
    final del = requests.firstWhere((r) => r.method == 'DELETE');
    expect(del.url.path, '/api/app/devices');
    expect(jsonDecode(del.body), {'udid': 'dev-1', 'platform': 'android'});
    expect(del.headers['Authorization'], 'Bearer secret-token');
    // セッション破棄（sign-out）より前に送られる
    expect(requests.indexOf(del),
        lessThan(requests.indexWhere((r) => r.url.path == '/api/auth/sign-out')));
    expect(await repo.readStoredSession(), isNull);
  });

  test('DELETE が失敗してもログアウトは完了する', () async {
    final repo = build((r) async {
      if (r.method == 'DELETE') throw Exception('network down');
      return http.Response('{}', 200);
    });
    await repo.signOut();
    expect(await repo.readStoredSession(), isNull);
  });
}
