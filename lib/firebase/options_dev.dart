// dev の Firebase 設定（3社共通の dev プロジェクト）。
//
// 値はコードに書かず、ビルド時の設定（`config/<company>Dev.json` → `--dart-define-from-file`）から読む。
// 未設定は [StateError]（キー名だけ。値は出さない）。
// 本番3社の projectId が渡されたら拒否する（dev から本番の Firebase に落とさない）。
// iOS・Web の dev は未対応（DV-k）。
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

import 'options_katosansho.dart';
import 'options_saiko.dart';
import 'options_tsurumi.dart';

class DevFirebaseOptions {
  static FirebaseOptions android({
    String projectId = const String.fromEnvironment('FIREBASE_PROJECT_ID'),
    String apiKey = const String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    String appId = const String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    String messagingSenderId =
        const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    String storageBucket =
        const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  }) {
    _require('FIREBASE_PROJECT_ID', projectId);
    _require('FIREBASE_ANDROID_API_KEY', apiKey);
    _require('FIREBASE_ANDROID_APP_ID', appId);
    _require('FIREBASE_MESSAGING_SENDER_ID', messagingSenderId);
    final prodIds = <String>{
      KatosanshoFirebaseOptions.android.projectId,
      SaikoFirebaseOptions.projectId,
      TsurumiFirebaseOptions.projectId,
    };
    if (prodIds.contains(projectId)) {
      throw StateError('dev の FIREBASE_PROJECT_ID に本番のプロジェクトIDは使えません');
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }

  static void _require(String key, String value) {
    if (value.isEmpty) {
      throw StateError('$key がビルド時の設定にありません');
    }
  }
}
