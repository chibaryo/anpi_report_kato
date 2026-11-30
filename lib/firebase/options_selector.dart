import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:flutter/services.dart' show appFlavor;

import '../config/app_env.dart';
import '../config/companies.dart' show katosanshoConfig;
import '../config/company_config.dart';
import 'options_dev.dart';
import 'options_katosansho.dart';
import 'options_saiko.dart';
import 'options_tsurumi.dart';

/// 会社 × 環境 × プラットフォームの Firebase 設定を返す。
///
/// - prod は3社の今の設定。
/// - dev は3社共通の dev プロジェクト（Android だけ。iOS・Web は [UnsupportedError]）。
/// - 対応しないプラットフォームは [UnsupportedError]。
FirebaseOptions firebaseOptionsFor(
  CompanyConfig company,
  AppEnvironment env, {
  TargetPlatform? platform,
  bool? isWeb,
}) {
  final web = isWeb ?? kIsWeb;
  final target = platform ?? defaultTargetPlatform;

  if (env == AppEnvironment.dev) {
    // dev は3社共通の Firebase プロジェクト。Android だけ対応（iOS・Web は DV-k で未対応）
    if (!web && target == TargetPlatform.android) {
      return DevFirebaseOptions.android();
    }
    throw UnsupportedError('dev の Firebase 設定は Android だけです');
  }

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

/// flavor 名と環境から、Firebase 設定の対象（会社 × 環境）を決める。
/// flavor 無しは、prod のときだけ加藤産商の prod として扱う（今までの挙動を変えない）。
/// flavor 無しの development ビルドは、本番の Firebase に落ちないよう拒否する。
@visibleForTesting
AppFlavor resolveFirebaseFlavor(String? name, AppEnvironment env, {String companyId = ''}) {
  if (name == null || name.isEmpty) {
    // flavor 無しは COMPANY_ID=katosansho のときだけ加藤産商の Firebase を使う
    if (companyId != katosanshoConfig.companyId) {
      throw UnsupportedError('flavor 無しのビルドは COMPANY_ID=katosansho だけ使えます');
    }
    if (env == AppEnvironment.dev) {
      throw UnsupportedError('flavor 無しの development ビルドは Firebase を初期化できません');
    }
    return const AppFlavor(katosanshoConfig, AppEnvironment.prod);
  }
  return AppFlavor.parse(name);
}

/// 今のビルドの flavor に対する設定。
FirebaseOptions currentFirebaseOptions() {
  final flavor = resolveFirebaseFlavor(
    appFlavor,
    AppEnv.current.environment,
    companyId: const String.fromEnvironment('COMPANY_ID'),
  );
  return firebaseOptionsFor(flavor.company, flavor.environment);
}
