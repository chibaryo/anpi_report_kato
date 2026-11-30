import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/config/companies.dart';
import 'package:anpi_report_flutter/config/company_config.dart';

AppEnv build({
  String appEnv = 'production',
  String url = 'https://api.example.com',
  String? flavor,
  String code = 'code-secret-value',
  String neon = 'true',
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

    test('真偽の値は true・1 だけが true（ENABLE_NEON_DATA_API は true・1 が必須）', () {
      expect(build(neon: 'true').enableNeonDataApi, isTrue);
      expect(build(neon: 'TRUE').enableNeonDataApi, isTrue);
      expect(build(neon: '1').enableNeonDataApi, isTrue);
      expect(build(neon: '1').enableBetterAuthBridge, isFalse);
      expect(build(bridge: '1').enableBetterAuthBridge, isTrue);
    });
  });

  group('ENABLE_NEON_DATA_API は必須（DV-14）', () {
    for (final v in ['', 'false', 'no', '0', 'maybe']) {
      test('"$v" は AppEnvException（値は出さない）', () {
        for (final env in ['production', 'development']) {
          expect(
            () => build(appEnv: env, neon: v, url: env == 'production' ? 'https://api.example.com' : 'https://dev.example.com'),
            throwsA(isA<AppEnvException>().having(
                (e) => e.message, 'message',
                allOf(contains('ENABLE_NEON_DATA_API'), isNot(contains('maybe'))))),
          );
        }
      });
    }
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
    const hosts = [
      'anpi-fcm-2024-test.vercel.app',
      'anpi-katosansho-web.vercel.app',
      'anpi-saiko-web.vercel.app',
      'anpi-tsurumi-web.vercel.app',
      'anpi-saiko-next.vercel.app',
      'anpi-tsurumi-next.vercel.app',
    ];
    test('各社の本番ホストが設定されている', () {
      expect(katosanshoConfig.productionApiHosts,
          ['anpi-fcm-2024-test.vercel.app', 'anpi-katosansho-web.vercel.app']);
      expect(saikoConfig.productionApiHosts,
          ['anpi-saiko-web.vercel.app', 'anpi-saiko-next.vercel.app']);
      expect(tsurumiConfig.productionApiHosts,
          ['anpi-tsurumi-web.vercel.app', 'anpi-tsurumi-next.vercel.app']);
    });
    test('どの会社の dev も3つの本番ホストすべてを拒否する', () {
      for (final flavor in ['katosanshoDev', 'saikoDev', 'tsurumiDev']) {
        final id = flavor.replaceAll('Dev', '');
        for (final h in hosts) {
          expect(
              () => build(
                  flavor: flavor,
                  companyId: id,
                  appEnv: 'development',
                  url: 'https://$h'),
              throwsA(isA<AppEnvException>()),
              reason: '$flavor / $h');
        }
      }
    });
    test('prod は自社ホストを受け入れる', () {
      for (final id in ['katosansho', 'saiko', 'tsurumi']) {
        final env = build(
            flavor: '${id}Prod',
            companyId: id,
            appEnv: 'production',
            url: 'https://anpi-$id-web.vercel.app');
        expect(env.isProd, isTrue, reason: id);
      }
    });
    test('develop の Preview の形は dev で通る', () {
      for (final u in [
        'https://anpi-fcm-2024-test-git-develop-team.vercel.app',
        'https://anpi-saiko-next-git-develop-team.vercel.app',
        'https://anpi-tsurumi-next-git-develop-team.vercel.app',
      ]) {
        expect(build(appEnv: 'development', url: u).isProd, isFalse, reason: u);
      }
    });
    test('本番ホスト以外の dev は通す', () {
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
