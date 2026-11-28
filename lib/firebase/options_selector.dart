import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show appFlavor;

import '../config/companies.dart' show katosanshoConfig;
import '../config/company_config.dart';
import 'options_katosansho.dart';
import 'options_saiko.dart';
import 'options_tsurumi.dart';

/// 会社 × 環境 × プラットフォームの Firebase 設定を返す。
///
/// - prod は3社の今の設定。
/// - dev は HP7（Firebase の dev プロジェクト登録）まで未登録なので [UnsupportedError]。
/// - 対応しないプラットフォームは [UnsupportedError]。
FirebaseOptions firebaseOptionsFor(
  CompanyConfig company,
  AppEnvironment env, {
  TargetPlatform? platform,
  bool? isWeb,
}) {
  if (env == AppEnvironment.dev) {
    throw UnsupportedError('dev の Firebase 設定が未登録です');
  }
  final web = isWeb ?? kIsWeb;
  final target = platform ?? defaultTargetPlatform;

  final isAndroid = target == TargetPlatform.android;
  final isIos = target == TargetPlatform.iOS;

  switch (company.companyId) {
    case 'katosansho':
      if (web) {
        return KatosanshoFirebaseOptions.web;
      }
      if (isAndroid) {
        return KatosanshoFirebaseOptions.android;
      }
      if (isIos) {
        return KatosanshoFirebaseOptions.ios;
      }
    case 'saiko':
      if (!web && isAndroid) {
        return SaikoFirebaseOptions.android();
      }
      if (!web && isIos) {
        return SaikoFirebaseOptions.ios();
      }
    case 'tsurumi':
      if (!web && isAndroid) {
        return TsurumiFirebaseOptions.android();
      }
      if (!web && isIos) {
        return TsurumiFirebaseOptions.ios();
      }
  }
  throw UnsupportedError('このプラットフォームの Firebase 設定はありません');
}

/// 今のビルドの flavor に対する設定。flavor 無しのビルド（これまでどおりの `flutter run`）は
/// 加藤産商の prod として扱う（今までの挙動を変えない）。
FirebaseOptions currentFirebaseOptions() {
  final name = appFlavor;
  final flavor = (name == null || name.isEmpty)
      ? const AppFlavor(katosanshoConfig, AppEnvironment.prod)
      : AppFlavor.parse(name);
  return firebaseOptionsFor(flavor.company, flavor.environment);
}
