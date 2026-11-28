import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/companies.dart';
import 'package:anpi_report_flutter/config/company_config.dart';

void main() {
  group('flavor 名から会社と環境を決める', () {
    const cases = <String, List<Object>>{
      'katosanshoProd': ['katosansho', AppEnvironment.prod],
      'katosanshoDev': ['katosansho', AppEnvironment.dev],
      'saikoProd': ['saiko', AppEnvironment.prod],
      'saikoDev': ['saiko', AppEnvironment.dev],
      'tsurumiProd': ['tsurumi', AppEnvironment.prod],
      'tsurumiDev': ['tsurumi', AppEnvironment.dev],
    };
    cases.forEach((name, expected) {
      test(name, () {
        final flavor = AppFlavor.parse(name);
        expect(flavor.company.companyId, expected[0]);
        expect(flavor.environment, expected[1]);
        expect(CompanyConfig.fromFlavor(name).companyId, expected[0]);
      });
    });

    test('AppFlavor.names は6つで、すべて解釈できる', () {
      expect(AppFlavor.names.length, 6);
      for (final n in AppFlavor.names) {
        expect(() => AppFlavor.parse(n), returnsNormally);
      }
    });
  });

  group('不明な flavor は throw', () {
    for (final bad in <String?>[
      null,
      '',
      'unknown',
      'katosansho',
      'KatosanshoProd',
      'saikoStg',
      'tsurumiprod',
      'saikoDev ',
    ]) {
      test('「$bad」', () {
        expect(() => CompanyConfig.fromFlavor(bad), throwsArgumentError);
        expect(() => AppFlavor.parse(bad), throwsArgumentError);
      });
    }
  });

  group('K-Web の src/config と同じ値（直書き）', () {
    test('会社ID・正式名', () {
      expect(katosanshoConfig.companyId, 'katosansho');
      expect(katosanshoConfig.legalName, '加藤産商株式会社');
      expect(saikoConfig.companyId, 'saiko');
      expect(saikoConfig.legalName, '埼光ゴム株式会社');
      expect(tsurumiConfig.companyId, 'tsurumi');
      expect(tsurumiConfig.legalName, '鶴見化学株式会社');
    });

    test('表示名は今の AndroidManifest の label と同じ', () {
      expect(katosanshoConfig.displayName, '加藤産商安否アプリ');
      expect(saikoConfig.displayName, '埼光ゴム安否アプリ');
      expect(tsurumiConfig.displayName, '鶴見化学安否アプリ');
    });

    test('部署の数と代表値', () {
      expect(katosanshoConfig.departments.length, 18);
      expect(saikoConfig.departments.length, 13);
      expect(tsurumiConfig.departments.length, 5);
      expect(katosanshoConfig.departments.last.value, 131072);
      expect(katosanshoConfig.departments.last.label, 'TIグループ');
      expect(saikoConfig.departments.last.label, '【その他】');
      expect(tsurumiConfig.departments.last.value, 32768);
    });

    test('拠点の値', () {
      expect(
        katosanshoConfig.officeLocations.map((e) => e.value).toList(),
        [0, 1, 2, 4, 8, 16, 32, 60],
      );
      expect(
        saikoConfig.officeLocations.map((e) => e.value).toList(),
        [0, 1, 2, 4096, 65536, 131072],
      );
      expect(
        tsurumiConfig.officeLocations.map((e) => '${e.value}:${e.label}').toList(),
        ['0:支社未設定', '1:鹿島工場', '2:岡山工場', '4:九州工場', '65536:【加藤産商】'],
      );
    });

    test('部署・拠点の値は会社の中で重複しない', () {
      for (final c in kCompanies) {
        final d = c.departments.map((e) => e.value).toSet();
        final o = c.officeLocations.map((e) => e.value).toSet();
        expect(d.length, c.departments.length, reason: c.companyId);
        expect(o.length, c.officeLocations.length, reason: c.companyId);
      }
    });

    test('全社の一覧は3社', () {
      expect(kCompanies.map((c) => c.companyId).toList(), ['katosansho', 'saiko', 'tsurumi']);
    });
  });
}
