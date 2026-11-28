# P5-00a 調査: ビルドの設定・ID・Firebase の初期化

調査日: 2026-11-28 / 対象: K-App（加藤産商）`feat/p2-unification`。コードは変えていない。値の確認は読み取りだけ。

## 1. Gradle ファイルはどちらが使われるか
- `android/build.gradle`・`android/settings.gradle`・`android/app/build.gradle`（Groovy）と、同名の `.kts` が両方ある。
- `flutter build apk --debug` のログに `Both build.gradle and build.gradle.kts exist, so build.gradle.kts is ignored.` と出る。**使われるのは Groovy（`.gradle`）。`.kts` 3ファイルは使われていない。**
- 使われる側の値（`android/app/build.gradle`）: `namespace` と `applicationId` は `com.katoanpireport.flutter.app`。`versionCode`・`versionName` は `local.properties` の `flutter.versionCode/Name`（既定 1 / 1.0）。release は `key.properties` の署名。
- 使われない側（`build.gradle.kts`）: `namespace`・`applicationId` は `com.katoanpireport.flutter.anpi_report_flutter`。release はデバッグ署名。Flutter 新規作成時の雛形の残りと見られる。
- `android/app/src/main/kotlin/` には MainActivity が2つある。
  - `com/example/anpi_report_ios/MainActivity.kt`: package は `com.katoanpireport.flutter.app`、`FlutterFragmentActivity`（**使われる方**。pubspec に `local_auth` があり、生体認証には FragmentActivity が要る）。
  - `com/katoanpireport/flutter/anpi_report_flutter/MainActivity.kt`: `.kts` 側の雛形（`FlutterActivity`）。使われない。
- `android/app/google-services.json` には両方の package（`...app` と `...anpi_report_flutter`）が入っている。project_id は `anpi-report-2024`。Android の google-services プラグインは `build.gradle` でコメントアウトされていて、Android の Firebase は Dart の `firebase_options.dart` で初期化される。

## 2. 今のビルドが出す applicationId（確認事項 P5-a の判断材料）
- 手元の既存の `build/app/outputs/flutter-apk/app-debug.apk`（2026-11-10 のビルド）を `aapt2 dump badging` で確認: `package name='com.katoanpireport.flutter.app'`、`versionCode='41'`、`versionName='1.4.1'`、label は `加藤産商安否アプリ`。**build.gradle の ID と一致する。**
- 今日 `flutter build apk --debug` を再実行したが、**変更前から失敗する**（原因: `:package_info_plus:compileDebugKotlin` の Kotlin コンパイラ内部エラー。Flutter が「Kotlin 2.0.20 は古い」と警告している環境の問題）。今回の変更とは無関係。P5-06 の APK 確認はこの環境の問題に当たる可能性がある。
- **Play Console の加藤産商のパッケージ名は、このリポジトリからは確かめられない（人間の回答待ち）。** 回答までは既存値 `com.katoanpireport.flutter.app` を変えない。

## 3. Android のその他
- MethodChannel: `com.rabbitway.anpireport.staging.app/notification`（Dart は `lib/main.dart:106`、iOS は `AppDelegate.swift` のコメントアウトされた部分）。Kotlin 側に実装はない。
- AndroidManifest: `android:label="加藤産商安否アプリ"` の直書き、`android:icon="@mipmap/launcher_icon"`。`default_notification_channel_id` は `build.gradle` の `resValue`（`my_channel_id`）。
- 権限: USE_BIOMETRIC・CAMERA・ACCESS_FINE_LOCATION・READ_PHONE_STATE・READ_PRIVILEGED_PHONE_STATE・RECEIVE_BOOT_COMPLETED と、各社ランチャーのバッジ権限。
- アイコン: `mipmap-*/launcher_icon.png`・`ic_launcher.png`、`mipmap-anydpi-v26/launcher_icon.xml`（3社とも同じ）。`flutter_launcher_icons` の元画像は `lib/assets/icon_Android.png`・`icon_iOS.png`。

## 4. iOS
- `AppDelegate.swift`: `FirebaseApp.configure()` を `didFinishLaunching` で呼ぶ（`GoogleService-Info.plist` が要る）。`didReceiveRemoteNotification` でバッジ加算と `pendingNotificationId` の保存。
- `GoogleService-Info.plist`（git 管理済み）: BUNDLE_ID `com.applpsefew.comdcsd.anpireportapp`、PROJECT_ID `anpi-report-2024`。
- `Runner.entitlements`: `aps-environment` = `development` だけ（本番ビルドでは署名時に置き換わる）。
- Info.plist: `CFBundleDisplayName` = 加藤産商安否アプリ、`CFBundleName` = anpi_report_flutter。使用目的の文言は カメラ・位置情報（常時／使用中）・写真。**K には `NSFaceIDUsageDescription` が無い**（S・T にはある。生体認証を使うなら統一時に足す。P5-08a の候補）。
- アイコン: `Assets.xcassets/AppIcon.appiconset`。
- Xcode プロジェクト: PRODUCT_BUNDLE_IDENTIFIER は `com.applpsefew.comdcsd.anpireportapp`（RunnerTests は `com.katoanpireport.flutter.app.RunnerTests`）。DEVELOPMENT_TEAM は 3 社とも同じ。MARKETING_VERSION は 1.2.4、CURRENT_PROJECT_VERSION は 2 のまま（pubspec の `version` が上書きする）。

## 5. 埼光・鶴見との差
| 項目 | 加藤産商 | 埼光 | 鶴見 |
|---|---|---|---|
| Android applicationId | com.katoanpireport.flutter.app | com.saiko.flutter.anpi.app | com.tsurumi.flutter.anpi.app |
| iOS bundle id | com.applpsefew.comdcsd.anpireportapp | com.saiko.flutter.anpi.app | com.tsurumi.flutter.anpi.app |
| 表示名（Android・iOS 共通） | 加藤産商安否アプリ | 埼光ゴム安否アプリ | 鶴見化学安否アプリ |
| pubspec version | 1.4.1+41 | 1.3.14+41 | 1.3.11+38 |
| NSFaceIDUsageDescription | 無し | 有り | 有り |
| `.kts` ファイル | 有り（未使用） | 無し | 無し |
| Android の `res` 全体 | 3社でファイルが完全に一致（`diff -rq` で差なし） | 同左 | 同左 |
| ランチャーアイコンの画像 | 3社で同じ画像（`launcher_icon.png`・iOS の `Icon-App-60x60@3x.png` をバイト比較して一致） | 同左 | 同左 |

- 3 社の Android は `applicationIdSuffix ".dev/.stg/.prod"` のコメントアウトされた flavor の雛形を持つ（使われていない）。
- 会社ごとのアイコンは今は同じ画像なので、P5-07 は「会社ごとに差し替えられる構造」を作る作業になる（画像そのものは人間が用意）。

## 6. 結論（P5-06 に渡すこと）
- 編集するのは `android/app/build.gradle`（Groovy）。prod の applicationId は現状の `com.katoanpireport.flutter.app`、埼光 `com.saiko.flutter.anpi.app`、鶴見 `com.tsurumi.flutter.anpi.app`。
- `.kts` の 3 ファイルと、`com/katoanpireport/flutter/anpi_report_flutter/MainActivity.kt` は未使用。P5-06 で削除してよい。
- `flutter build apk` は変更前から Kotlin のエラーで失敗する。P5-06 の APK 確認の前に、人間の環境（Flutter・Kotlin プラグインの版）の確認が要る。
