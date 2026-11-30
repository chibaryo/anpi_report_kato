// dev の Firebase 設定（3社共通の dev プロジェクト）。実装は DV-11。
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DevFirebaseOptions {
  static FirebaseOptions android({
    String projectId = const String.fromEnvironment('FIREBASE_PROJECT_ID'),
    String apiKey = const String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
    String appId = const String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    String messagingSenderId =
        const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    String storageBucket = const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  }) {
    throw UnimplementedError('DV-11');
  }
}
