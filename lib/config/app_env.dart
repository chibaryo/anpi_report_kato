/// ビルド時の設定（`--dart-define-from-file=config/<flavor>.json`）。
///
/// 秘密ではない値だけを扱う。JSON は git に入れない（`config/*.json` は `.gitignore`、
/// 入れるのは `.example` のダミーだけ）。エラー文には**設定の値を出さない**（キー名と理由だけ）。
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show appFlavor;

import 'companies.dart' show kCompanies;
import 'company_config.dart';

/// 設定が不正なときの例外。メッセージにはキー名と理由だけを入れ、値は入れない。
class AppEnvException implements Exception {
  const AppEnvException(this.message);

  final String message;

  @override
  String toString() => 'AppEnvException: $message';
}

class AppEnv {
  const AppEnv._({
    required this.environment,
    required this.apiBaseUrl,
    required this.companyAuthCode,
    required this.enableNeonDataApi,
    required this.enableBetterAuthBridge,
    required this.fcmVapidKey,
    required this.flavor,
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final String companyAuthCode;
  final bool enableNeonDataApi;
  final bool enableBetterAuthBridge;
  final String fcmVapidKey;

  /// flavor から決めた会社と環境。flavor 無し（flutter test など）は null。
  final AppFlavor? flavor;

  bool get isProd => environment == AppEnvironment.prod;

  static AppEnv? _current;

  /// アプリ全体で使う設定。初回に [AppEnv.fromDefines] で作る（違反は例外）。
  /// main が起動時に検証する。テストでは [overrideForTest] で差し替える。
  static AppEnv get current => _current ??= AppEnv.fromDefines();

  /// テスト用。null を渡すと元に戻す。
  @visibleForTesting
  static void overrideForTest(AppEnv? value) => _current = value;

  // --dart-define / --dart-define-from-file で渡される値（コンパイル時定数）。
  static const String _appEnv = String.fromEnvironment('APP_ENV');
  static const String _apiBaseUrl = String.fromEnvironment('APISRV_BASEURL');
  static const String _companyId = String.fromEnvironment('COMPANY_ID');
  static const String _companyAuthCode = String.fromEnvironment('COMPANYAUTHCODE');
  static const String _enableNeon = String.fromEnvironment('ENABLE_NEON_DATA_API');
  static const String _enableBridge = String.fromEnvironment('ENABLE_BETTER_AUTH_BRIDGE');
  static const String _vapidKey = String.fromEnvironment('FIREBASE_FCM_VAPID_KEY');

  /// ビルド時の定義から作る。違反は [AppEnvException]（値はメッセージに出さない）。
  /// 引数はテスト用。省略すると `--dart-define` の値と `appFlavor` を使う。
  factory AppEnv.fromDefines({
    String appEnv = _appEnv,
    String apiBaseUrl = _apiBaseUrl,
    String companyAuthCode = _companyAuthCode,
    String companyId = _companyId,
    String enableNeonDataApi = _enableNeon,
    String enableBetterAuthBridge = _enableBridge,
    String fcmVapidKey = _vapidKey,
    String? flavor = appFlavor,
  }) {
    final environment = _parseEnvironment(appEnv);

    AppFlavor? parsedFlavor;
    if (flavor != null && flavor.isNotEmpty) {
      try {
        parsedFlavor = AppFlavor.parse(flavor);
      } on ArgumentError {
        throw const AppEnvException('flavor が不明です');
      }
      if (parsedFlavor.environment != environment) {
        throw const AppEnvException('APP_ENV と flavor の環境が一致しません');
      }
      if (companyId != parsedFlavor.company.companyId) {
        throw const AppEnvException('COMPANY_ID が未設定か、flavor の会社と一致しません');
      }
    } else if (companyId != 'katosansho') {
      // flavor 無し（iOS は未対応）は加藤産商の Firebase に落ちるので、加藤産商だけ許す
      throw const AppEnvException('flavor が無いビルドは COMPANY_ID=katosansho だけ使えます');
    }

    // Firestore の経路は廃止済み。Neon（API）が必須（値はメッセージに出さない）
    if (!_parseBool(enableNeonDataApi)) {
      throw const AppEnvException('ENABLE_NEON_DATA_API は true が必須です');
    }

    _validateBaseUrl(apiBaseUrl, environment);
    if (environment == AppEnvironment.dev) {
      _rejectProdHostInDev(apiBaseUrl);
    }

    return AppEnv._(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      companyAuthCode: companyAuthCode,
      enableNeonDataApi: true,
      enableBetterAuthBridge: _parseBool(enableBetterAuthBridge),
      fcmVapidKey: fcmVapidKey,
      flavor: parsedFlavor,
    );
  }

  /// `prod`・`production` → prod、`dev`・`development` → dev（K-Web の `APP_ENV` と同じ名前も受ける）。
  static AppEnvironment _parseEnvironment(String raw) {
    switch (raw) {
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'dev':
      case 'development':
        return AppEnvironment.dev;
      default:
        throw const AppEnvException('APP_ENV が未設定か、不明な値です（production か development）');
    }
  }

  static bool _parseBool(String raw) {
    final v = raw.trim().toLowerCase();
    return v == 'true' || v == '1';
  }

  static void _validateBaseUrl(String raw, AppEnvironment environment) {
    if (raw.isEmpty) {
      throw const AppEnvException('APISRV_BASEURL が未設定です');
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const AppEnvException('APISRV_BASEURL が URL として不正です');
    }
    if (environment == AppEnvironment.prod) {
      if (uri.scheme != 'https') {
        throw const AppEnvException('prod の APISRV_BASEURL は https である必要があります');
      }
      if (uri.host.toLowerCase().endsWith('.invalid')) {
        throw const AppEnvException('prod の APISRV_BASEURL がダミー値（.invalid）のままです');
      }
    }
  }

  /// dev で本番 API のホストを指していたら拒否する（値はメッセージに出さない）。
  static void _rejectProdHostInDev(String raw) {
    final host = Uri.parse(raw).host.toLowerCase();
    for (final company in kCompanies) {
      for (final prodHost in company.productionApiHosts) {
        if (host == prodHost.toLowerCase()) {
          throw const AppEnvException('dev の APISRV_BASEURL が本番 API のホストを指しています');
        }
      }
    }
  }
}
