import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/config/company_config.dart';

AppEnv build({
  String appEnv = 'production',
  String url = 'https://api.example.com',
  String? flavor,
  String code = 'code-secret-value',
  String neon = '',
  String bridge = '',
  String vapid = 'vapid-secret-value',
}) =>
    AppEnv.fromDefines(
      appEnv: appEnv,
      apiBaseUrl: url,
      companyAuthCode: code,
      enableNeonDataApi: neon,
      enableBetterAuthBridge: bridge,
      fcmVapidKey: vapid,
      flavor: flavor,
    );

void main() {
  currentTests();
  group('正常系', () {
    test('prod: https のホスト', () {
      final e = build(flavor: 'saikoProd');
      expect(e.environment, AppEnvironment.prod);
      expect(e.isProd, isTrue);
      expect(e.flavor!.company.companyId, 'saiko');
      expect(e.apiBaseUrl, 'https://api.example.com');
    });

    test('dev は http や .invalid でもよい', () {
      expect(build(appEnv: 'development', url: 'http://localhost:5366').isProd, isFalse);
      expect(build(appEnv: 'dev', url: 'https://example.invalid', flavor: 'tsurumiDev').environment,
          AppEnvironment.dev);
    });

    test('flavor が無ければ flavor の照合はしない（flutter test など）', () {
      expect(build().flavor, isNull);
    });

    test('真偽の値は true・1 だけが true（既定は false）', () {
      expect(build().enableNeonDataApi, isFalse);
      expect(build(neon: 'true').enableNeonDataApi, isTrue);
      expect(build(neon: 'TRUE').enableNeonDataApi, isTrue);
      expect(build(neon: '1').enableBetterAuthBridge, isFalse);
      expect(build(bridge: '1').enableBetterAuthBridge, isTrue);
      expect(build(neon: 'no').enableNeonDataApi, isFalse);
    });
  });

  group('throw する条件', () {
    test('APP_ENV が未設定・不明', () {
      expect(() => build(appEnv: ''), throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'staging'), throwsA(isA<AppEnvException>()));
    });

    test('prod で APISRV_BASEURL が https でない', () {
      expect(() => build(url: 'http://api.example.com'), throwsA(isA<AppEnvException>()));
    });

    test('prod で host が .invalid で終わる', () {
      expect(() => build(url: 'https://example.invalid'), throwsA(isA<AppEnvException>()));
      expect(() => build(url: 'https://api.example.INVALID'), throwsA(isA<AppEnvException>()));
    });

    test('APISRV_BASEURL が空・URL でない（dev でも）', () {
      expect(() => build(url: ''), throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'dev', url: 'not a url'), throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'dev', url: 'https://'), throwsA(isA<AppEnvException>()));
    });

    test('APP_ENV と flavor の環境が違う', () {
      expect(() => build(appEnv: 'production', flavor: 'saikoDev'), throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'development', flavor: 'saikoProd'), throwsA(isA<AppEnvException>()));
    });

    test('flavor が不明', () {
      expect(() => build(flavor: 'unknownProd'), throwsA(isA<AppEnvException>()));
    });
  });

  group('エラー文に値が出ない', () {
    final failing = <String, void Function()>{
      'http の URL': () => build(url: 'http://secret-host.example.com/path?token=abc'),
      '.invalid': () => build(url: 'https://secret-host.invalid'),
      '不正な URL': () => build(url: 'secret url value'),
      'APP_ENV 不明': () => build(appEnv: 'secret-env-value'),
      '環境の不一致': () => build(flavor: 'saikoDev', code: 'code-secret-value'),
      'flavor 不明': () => build(flavor: 'secret-flavor-value'),
    };
    failing.forEach((name, fn) {
      test(name, () {
        try {
          fn();
          fail('throw されるはず');
        } on AppEnvException catch (e) {
          final text = e.toString();
          for (final secret in [
            'secret-host', 'token=abc', 'secret url value', 'secret-env-value',
            'code-secret-value', 'vapid-secret-value', 'secret-flavor-value',
          ]) {
            expect(text.contains(secret), isFalse, reason: secret);
          }
        }
      });
    });
  });
}

void currentTests() {
  group('AppEnv.current', () {
    tearDown(() => AppEnv.overrideForTest(null));

    test('overrideForTest で差し替えた値を返す', () {
      final env = build(neon: 'true', bridge: '1');
      AppEnv.overrideForTest(env);
      expect(AppEnv.current.enableNeonDataApi, isTrue);
      expect(AppEnv.current.enableBetterAuthBridge, isTrue);
      expect(AppEnv.current.apiBaseUrl, 'https://api.example.com');
    });
  });
}
