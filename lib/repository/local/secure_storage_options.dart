import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Android の保存設定（全 FlutterSecureStorage で共通）。
///
/// flutter_secure_storage 10 は Android の暗号方式の既定を
/// RSA-OAEP + AES-GCM に変えた。9 系の既定（RSA PKCS1 + AES-CBC）で
/// 保存した値は、初回アクセス時に自動で移すため、上書きインストールでも
/// セッション・QR 認証済みフラグ・トピックのフラグが読める。
/// - migrateOnAlgorithmChange: 旧方式の値を新方式へ移す（既定 true を明示）
/// - migrateWithBackup: 移行中の中断に備えて控えを作る
/// - resetOnError は既定（true）のまま。復号できないときはログアウトに倒す
/// 旧の encryptedSharedPreferences は 10 で非推奨のため指定しない。
/// キーの名前は変えない。
const AndroidOptions kSecureStorageAndroidOptions = AndroidOptions(
  migrateOnAlgorithmChange: true,
  migrateWithBackup: true,
);
