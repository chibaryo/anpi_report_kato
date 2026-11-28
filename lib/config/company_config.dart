/// 会社ごとの設定（K-Web の `src/config/*.ts` と同じ値）。
///
/// 会社と環境は flavor 名（例: `katosanshoProd`）から決める。
/// 依存は Dart 標準だけ（Flutter に依存しない）ので、単体テストで検証できる。
library;

import 'companies.dart' show kCompanies;

/// ラベルと値の組（部署・拠点の選択肢）。
class LabelValue {
  const LabelValue(this.value, this.label);

  final int value;
  final String label;
}

/// 実行環境。dev は開発用のダミーデータの環境。
enum AppEnvironment { prod, dev }

/// flavor 名から決めた「会社 × 環境」。
class AppFlavor {
  const AppFlavor(this.company, this.environment);

  final CompanyConfig company;
  final AppEnvironment environment;

  /// `katosanshoProd` などを解釈する。null・空・不明な名前は [ArgumentError]。
  /// 名前そのもの以外（値や秘密）はエラー文に出さない。
  factory AppFlavor.parse(String? appFlavor) {
    final name = appFlavor ?? '';
    for (final company in kCompanies) {
      final id = company.flavorPrefix;
      if (name == '${id}Prod') return AppFlavor(company, AppEnvironment.prod);
      if (name == '${id}Dev') return AppFlavor(company, AppEnvironment.dev);
    }
    throw ArgumentError.value(
      appFlavor,
      'appFlavor',
      'flavor が不明です（katosanshoProd・katosanshoDev・saikoProd・saikoDev・tsurumiProd・tsurumiDev のどれか）',
    );
  }

  /// 6つの flavor 名。
  static const List<String> names = [
    'katosanshoProd',
    'katosanshoDev',
    'saikoProd',
    'saikoDev',
    'tsurumiProd',
    'tsurumiDev',
  ];
}

class CompanyConfig {
  const CompanyConfig({
    required this.companyId,
    required this.displayName,
    required this.legalName,
    required this.departments,
    required this.officeLocations,
    required this.themeColor,
    this.productionApiHosts = const [],
  });

  /// `katosansho`・`saiko`・`tsurumi`（K-Web の `NEXT_PUBLIC_COMPANY_ID` と同じ）。
  final String companyId;

  /// アプリの表示名（ランチャーのラベルと同じ）。
  final String displayName;

  /// 会社の正式名。
  final String legalName;

  final List<LabelValue> departments;
  final List<LabelValue> officeLocations;

  /// テーマ色（ARGB の整数）。今は3社とも `Colors.purple`（0xFF9C27B0）で挙動は変えない。
  final int themeColor;

  /// 本番 API のホスト名（例: `anpi-saiko-web.vercel.app`。公開 URL で秘密ではない）。
  /// dev ビルドがここを指すと起動時に拒否する。
  /// 人間が値を入れる: コードから本番ホストを確定できないため、今は空（検査の仕組みだけ有効）。
  final List<String> productionApiHosts;

  /// flavor の接頭辞（`katosansho` など。companyId と同じ）。
  String get flavorPrefix => companyId;

  /// `katosanshoProd` などから会社を決める。不明なら [ArgumentError]。
  factory CompanyConfig.fromFlavor(String? appFlavor) =>
      AppFlavor.parse(appFlavor).company;
}

