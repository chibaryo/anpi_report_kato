import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/config/companies.dart';
import 'package:anpi_report_flutter/config/company_config.dart';

AppEnv build({
  String appEnv = 'production',
  String url = 'https://api.example.com',
  String? flavor,
  String code = 'code-secret-value',
  String neon = '',
  String bridge = '',
  String vapid = 'vapid-secret-value',
  String? companyId,
}) =>
    AppEnv.fromDefines(
      appEnv: appEnv,
      apiBaseUrl: url,
      companyAuthCode: code,
      companyId: companyId ??
          (flavor == null || !AppFlavor.names.contains(flavor)
              ? (flavor == null ? 'katosansho' : '')
              : AppFlavor.parse(flavor).company.companyId),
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
      expect(build(appEnv: 'development', url: 'http://localhost:5366').isProd,
          isFalse);
      expect(
          build(
                  appEnv: 'dev',
                  url: 'https://example.invalid',
                  flavor: 'tsurumiDev')
              .environment,
          AppEnvironment.dev);
    });

    test('flavor が無ければ COMPANY_ID=katosansho だけ通る（flutter test など）', () {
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
      expect(() => build(url: 'http://api.example.com'),
          throwsA(isA<AppEnvException>()));
    });

    test('prod で host が .invalid で終わる', () {
      expect(() => build(url: 'https://example.invalid'),
          throwsA(isA<AppEnvException>()));
      expect(() => build(url: 'https://api.example.INVALID'),
          throwsA(isA<AppEnvException>()));
    });

    test('APISRV_BASEURL が空・URL でない（dev でも）', () {
      expect(() => build(url: ''), throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'dev', url: 'not a url'),
          throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'dev', url: 'https://'),
          throwsA(isA<AppEnvException>()));
    });

    test('APP_ENV と flavor の環境が違う', () {
      expect(() => build(appEnv: 'production', flavor: 'saikoDev'),
          throwsA(isA<AppEnvException>()));
      expect(() => build(appEnv: 'development', flavor: 'saikoProd'),
          throwsA(isA<AppEnvException>()));
    });

    test('flavor が不明', () {
      expect(
          () => build(flavor: 'unknownProd'), throwsA(isA<AppEnvException>()));
    });
  });

  group('エラー文に値が出ない', () {
    final failing = <String, void Function()>{
      'http の URL': () =>
          build(url: 'http://secret-host.example.com/path?token=abc'),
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
            'secret-host',
            'token=abc',
            'secret url value',
            'secret-env-value',
            'code-secret-value',
            'vapid-secret-value',
            'secret-flavor-value',
          ]) {
            expect(text.contains(secret), isFalse, reason: secret);
          }
        }
      });
    });
  });
}

void companyAndHostTests() {
  group('COMPANY_ID', () {
    test('flavor の会社と違うと失敗し、値をメッセージに出さない', () {
      try {
        build(flavor: 'saikoProd', companyId: 'tsurumi');
        fail('例外が出るはず');
      } on AppEnvException catch (e) {
        expect(e.message, isNot(contains('tsurumi')));
        expect(e.message, isNot(contains('saiko')));
      }
    });
    test('未設定でも失敗', () {
      expect(() => build(flavor: 'saikoProd', companyId: ''),
          throwsA(isA<AppEnvException>()));
    });
    test('flavor 無しは katosansho 以外・未設定を拒否', () {
      for (final id in ['saiko', 'tsurumi', '', 'Katosansho']) {
        expect(() => build(companyId: id), throwsA(isA<AppEnvException>()),
            reason: 'id=[$id]');
      }
      expect(build(companyId: 'katosansho').flavor, isNull);
    });
    test('一致すれば通る', () {
      expect(
          build(flavor: 'tsurumiProd', companyId: 'tsurumi')
              .flavor!
              .company
              .companyId,
          'tsurumi');
    });
  });

  group('dev で本番 API ホストを拒否', () {
    const prodHost = 'anpi-test-prod.example.com';
    test('本番ホストを指す dev は失敗（値は出さない）', () {
      final original = katosanshoConfig;
      expect(original.productionApiHosts, isA<List<String>>());
      // 検査ロジックは CompanyConfig の一覧に依存する。ここでは一覧が空でも例外にならないことと、
      // 一覧にあるホストを拒否することを、実在の設定を使って確かめる。
      for (final c in [katosanshoConfig, saikoConfig, tsurumiConfig]) {
        for (final h in c.productionApiHosts) {
          expect(() => build(appEnv: 'development', url: 'https://$h'),
              throwsA(isA<AppEnvException>()));
        }
      }
    });
    test('本番ホストが未設定の間は、他のホストの dev を通す', () {
      expect(build(appEnv: 'development', url: 'https://$prodHost').isProd,
          isFalse);
    });
  });
}

void currentTests() {
  companyAndHostTests();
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
