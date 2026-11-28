import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/companies.dart';
import 'package:anpi_report_flutter/config/company_config.dart';
import 'package:anpi_report_flutter/firebase/options_katosansho.dart';
import 'package:anpi_report_flutter/firebase/options_saiko.dart';
import 'package:anpi_report_flutter/firebase/options_selector.dart';
import 'package:anpi_report_flutter/firebase/options_tsurumi.dart';

// 本番の Firebase プロジェクトIDとストアIDを変えない（回帰テスト）。
void main() {
  group('prod の projectId', () {
    test('加藤産商 anpi-report-2024', () {
      expect(KatosanshoFirebaseOptions.android.projectId, 'anpi-report-2024');
      expect(KatosanshoFirebaseOptions.ios.projectId, 'anpi-report-2024');
      expect(
          firebaseOptionsFor(katosanshoConfig, AppEnvironment.prod,
                  platform: TargetPlatform.android)
              .projectId,
          'anpi-report-2024');
    });
    test('埼光 saiko-anpi-44af1', () {
      expect(SaikoFirebaseOptions.projectId, 'saiko-anpi-44af1');
      final o = SaikoFirebaseOptions.android(
          apiKey: 'k', appId: 'a', messagingSenderId: 's');
      expect(o.projectId, 'saiko-anpi-44af1');
    });
    test('鶴見 tsurumi-anpi', () {
      expect(TsurumiFirebaseOptions.projectId, 'tsurumi-anpi');
      final o = TsurumiFirebaseOptions.ios(
          apiKey: 'k', appId: 'a', messagingSenderId: 's');
      expect(o.projectId, 'tsurumi-anpi');
    });
  });

  group('iOS の bundleId が3社のストアIDと一致', () {
    test('加藤産商', () {
      expect(KatosanshoFirebaseOptions.ios.iosBundleId,
          'com.applpsefew.comdcsd.anpireportapp');
    });
    test('埼光', () {
      final o = SaikoFirebaseOptions.ios(
          apiKey: 'k', appId: 'a', messagingSenderId: 's');
      expect(o.iosBundleId, 'com.saiko.flutter.anpi.app');
    });
    test('鶴見', () {
      final o = TsurumiFirebaseOptions.ios(
          apiKey: 'k', appId: 'a', messagingSenderId: 's');
      expect(o.iosBundleId, 'com.tsurumi.flutter.anpi.app');
    });
  });

  test('Android の package は各社のストアID', () {
    expect(SaikoFirebaseOptions.androidPackage, 'com.saiko.flutter.anpi.app');
    expect(
        TsurumiFirebaseOptions.androidPackage, 'com.tsurumi.flutter.anpi.app');
  });

  group('dev は未登録', () {
    for (final c in kCompanies) {
      test(c.companyId, () {
        expect(
          () => firebaseOptionsFor(c, AppEnvironment.dev,
              platform: TargetPlatform.android),
          throwsA(isA<UnsupportedError>().having((e) => e.message, 'message',
              contains('dev の Firebase 設定が未登録です'))),
        );
      });
    }
  });

  group('値がビルド時の設定に無いとき', () {
    test('埼光・鶴見は StateError。値は出ない', () {
      for (final c in [saikoConfig, tsurumiConfig]) {
        expect(
          () => firebaseOptionsFor(c, AppEnvironment.prod,
              platform: TargetPlatform.android, isWeb: false),
          throwsStateError,
        );
      }
    });
  });

  test('対応しないプラットフォームは UnsupportedError', () {
    expect(
        () => firebaseOptionsFor(saikoConfig, AppEnvironment.prod,
            platform: TargetPlatform.linux),
        throwsA(isA<UnsupportedError>()));
    expect(
        () => firebaseOptionsFor(tsurumiConfig, AppEnvironment.prod,
            platform: TargetPlatform.android, isWeb: true),
        throwsA(isA<UnsupportedError>()));
  });

  group('resolveFirebaseFlavor', () {
    test('flavor 無しの development は拒否（本番に落とさない）', () {
      expect(() => resolveFirebaseFlavor(null, AppEnvironment.dev, companyId: 'katosansho'), throwsUnsupportedError);
      expect(() => resolveFirebaseFlavor('', AppEnvironment.dev, companyId: 'katosansho'), throwsUnsupportedError);
    });
    test('flavor 無しは COMPANY_ID が katosansho 以外・未設定なら拒否', () {
      for (final id in ['', 'saiko', 'tsurumi']) {
        expect(() => resolveFirebaseFlavor(null, AppEnvironment.prod, companyId: id),
            throwsUnsupportedError, reason: 'id=[$id]');
      }
    });
    test('flavor 無しの prod は加藤産商 prod', () {
      final f = resolveFirebaseFlavor(null, AppEnvironment.prod, companyId: 'katosansho');
      expect(f.company.companyId, 'katosansho');
      expect(f.environment, AppEnvironment.prod);
    });
    test('flavor ありはそのまま解釈', () {
      expect(resolveFirebaseFlavor('saikoDev', AppEnvironment.dev).company.companyId, 'saiko');
    });
  });
}
