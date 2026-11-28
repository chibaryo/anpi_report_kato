// 埼光の Firebase 設定（prod）。
//
// プロジェクトID・bundle ID・package は本番の識別子なので**変えない**（test/firebase_options_test.dart が固定）。
// apiKey・appId・messagingSenderId は、コードに書かずビルド時の設定
// （`config/saikoProd.json` → `--dart-define-from-file`）から読む。値が無ければ [StateError]（値は出さない）。
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class SaikoFirebaseOptions {
  static const String projectId = 'saiko-anpi-44af1';
  static const String storageBucket = 'saiko-anpi-44af1.firebasestorage.app';
  static const String androidPackage = 'com.saiko.flutter.anpi.app';
  static const String iosBundleId = 'com.saiko.flutter.anpi.app';

  static const String _androidApiKey =
      String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const String _androidAppId =
      String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const String _iosApiKey =
      String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const String _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const String _senderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

  static FirebaseOptions android({
    String apiKey = _androidApiKey,
    String appId = _androidAppId,
    String messagingSenderId = _senderId,
  }) {
    _require('FIREBASE_ANDROID_API_KEY', apiKey);
    _require('FIREBASE_ANDROID_APP_ID', appId);
    _require('FIREBASE_MESSAGING_SENDER_ID', messagingSenderId);
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket,
    );
  }

  static FirebaseOptions ios({
    String apiKey = _iosApiKey,
    String appId = _iosAppId,
    String messagingSenderId = _senderId,
  }) {
    _require('FIREBASE_IOS_API_KEY', apiKey);
    _require('FIREBASE_IOS_APP_ID', appId);
    _require('FIREBASE_MESSAGING_SENDER_ID', messagingSenderId);
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket,
      iosBundleId: iosBundleId,
    );
  }

  static void _require(String key, String value) {
    if (value.isEmpty) {
      throw StateError(
          'Firebase の設定 $key が未設定です（config/saikoProd.json に入れてください）');
    }
  }
}
