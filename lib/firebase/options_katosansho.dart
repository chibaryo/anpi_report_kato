// 加藤産商の Firebase 設定（FlutterFire CLI が生成した `lib/firebase_options.dart` を P5-04 で移した。値は変えていない）。
// 使う設定の選択は `options_selector.dart`。
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// 加藤産商（prod）の [FirebaseOptions]。
class KatosanshoFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDIGcFbtC8zZ2PaFX9gneKo07mh2IoT_DM',
    appId: '1:482610373416:android:669c9c4d45212750d5661d',
    messagingSenderId: '482610373416',
    projectId: 'anpi-report-2024',
    storageBucket: 'anpi-report-2024.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCG309C2cvmAgQr2Fq0ChRMLy1-tG_rieY',
    appId: '1:482610373416:ios:a2876e70b597a14cd5661d',
    messagingSenderId: '482610373416',
    projectId: 'anpi-report-2024',
    storageBucket: 'anpi-report-2024.appspot.com',
    iosBundleId: 'com.applpsefew.comdcsd.anpireportapp',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAiAWPBG-oqqior8mfLmkaODAr1B_5516Q',
    appId: '1:482610373416:web:dc6d2175f3c91feed5661d',
    messagingSenderId: '482610373416',
    projectId: 'anpi-report-2024',
    authDomain: 'anpi-report-2024.firebaseapp.com',
    storageBucket: 'anpi-report-2024.appspot.com',
    measurementId: 'G-GTMQWF75PR',
  );
}
