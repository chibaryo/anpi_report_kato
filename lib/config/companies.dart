/// 3社の設定。値は K-Web の `src/config/{katosansho,saiko,tsurumi}.ts` と同じ。
/// 変えるときは K-Web と一緒に変える（`test/config/company_config_test.dart` が値を直書きで検証する）。
library;

import 'company_config.dart';

/// Flutter の `Colors.purple`（今の3社共通のテーマ色）。
const int _kPurple = 0xFF9C27B0;

const CompanyConfig katosanshoConfig = CompanyConfig(
  companyId: 'katosansho',
  productionApiHosts: ['anpi-fcm-2024-test.vercel.app', 'anpi-katosansho-web.vercel.app'],
  displayName: '加藤産商安否アプリ',
  legalName: '加藤産商株式会社',
  themeColor: _kPurple,
  departments: [
    LabelValue(1, '代表取締役社長'),
    LabelValue(2, '常務取締役'),
    LabelValue(4, '取締役'),
    LabelValue(8, '監査室'),
    LabelValue(16, '営業1部'),
    LabelValue(32, '営業2部'),
    LabelValue(64, '営業3部'),
    LabelValue(128, '営業4部'),
    LabelValue(256, '物流業務部'),
    LabelValue(512, '経営企画部'),
    LabelValue(1024, '総務部'),
    LabelValue(2048, '経理部'),
    LabelValue(4096, '岡山営業所'),
    LabelValue(8192, '九州営業所'),
    LabelValue(16384, '広島営業所'),
    LabelValue(32768, '大阪支店'),
    LabelValue(65536, '名古屋支店'),
    LabelValue(131072, 'TIグループ'),
  ],
  officeLocations: [
    LabelValue(0, '支社未設定'),
    LabelValue(1, '東京'),
    LabelValue(2, '名古屋'),
    LabelValue(4, '大阪'),
    LabelValue(8, '広島'),
    LabelValue(16, '岡山'),
    LabelValue(32, '九州'),
    LabelValue(60, '西日本統括'),
  ],
);

const CompanyConfig saikoConfig = CompanyConfig(
  companyId: 'saiko',
  productionApiHosts: ['anpi-saiko-web.vercel.app', 'anpi-saiko-next.vercel.app'],
  displayName: '埼光ゴム安否アプリ',
  legalName: '埼光ゴム株式会社',
  themeColor: _kPurple,
  departments: [
    // 栗橋工場
    LabelValue(1, '営業部'),
    LabelValue(2, '第一精錬課'),
    LabelValue(4, '圧延課'),
    LabelValue(8, '第二精錬課'),
    LabelValue(16, '品質保証課'),
    LabelValue(32, '業務課'),
    LabelValue(64, '技能実習生'),
    // 嬬恋工場
    LabelValue(128, '製造１部'),
    LabelValue(256, '業務'),
    LabelValue(512, '製造２部'),
    LabelValue(1024, '製造'),
    LabelValue(16384, '工場長'),
    LabelValue(65536, '【その他】'),
  ],
  officeLocations: [
    LabelValue(0, '支社未設定'),
    LabelValue(1, '栗橋工場'),
    LabelValue(2, '嬬恋工場'),
    LabelValue(4096, '【加藤産商】東京支社'),
    LabelValue(65536, '【加藤産商】'),
    LabelValue(131072, '【鶴見化学】'),
  ],
);

const CompanyConfig tsurumiConfig = CompanyConfig(
  companyId: 'tsurumi',
  productionApiHosts: ['anpi-tsurumi-web.vercel.app', 'anpi-tsurumi-next.vercel.app'],
  displayName: '鶴見化学安否アプリ',
  legalName: '鶴見化学株式会社',
  themeColor: _kPurple,
  departments: [
    LabelValue(1, '製造部'),
    LabelValue(2, '事務係'),
    LabelValue(1024, '岡山工場'),
    LabelValue(16384, '工場長'),
    LabelValue(32768, '副工場長'),
  ],
  officeLocations: [
    LabelValue(0, '支社未設定'),
    LabelValue(1, '鹿島工場'),
    LabelValue(2, '岡山工場'),
    LabelValue(4, '九州工場'),
    LabelValue(65536, '【加藤産商】'),
  ],
);

const List<CompanyConfig> kCompanies = [
  katosanshoConfig,
  saikoConfig,
  tsurumiConfig,
];
