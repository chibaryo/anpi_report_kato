# 依存の棚卸し（フェーズ PU・K-App）

作成: 2026-11-30（PU-F01・PU-F02）。ブランチ `chore/pu-package-updates`（`feat/p2-unification` の先頭 aae66e0 から。`feat/dv-dev-env` は `feat/p2-unification` に入っている）。
CP-1 で人間が承認するまで、この表の版は動かさない。

## 0. 環境と変更前の結果

- Flutter 3.44.0 / Dart は同梱版。
- `flutter test`: 125 件すべて緑。
- `flutter analyze`: error 0・warning 15・info 16（計 31 件）で **exit 1**（変更前から。`signup_screen.dart` の未使用宣言・`value` の非推奨など）。検証ゲートは「新しい issue を増やさない（31 件のまま）」で比べる。
- ビルドの基準線は §6。

## 1. jose（Dependabot high）

| ブランチ | jose | 備考 |
|---|---|---|
| `chore/pu-package-updates`（= `feat/p2-unification`） | **無い** | 該当なし |
| `origin/main` | 0.3.4（間接依存） | 親は `openid_client`（`firebase_dart`・`firebase_admin` 経由）。main の直接依存 `firebase_admin` が原因で、`feat/p2-unification` で外れている |

Dependabot の open なアラートは 1 件（#1 jose・high・影響 `<= 0.3.5`・直る版 0.3.5+1・`pubspec.lock`）。決定 PU-a A により、PU-F03 は「該当なし」で閉じ、アラートは `feat/p2-unification` を main にマージした時点で閉じる。

## 2. 直接依存の棚卸し（今 → 上げる版）

参照数は `lib/` のファイル数（`package:<名>/` の import）。0 のものは `test/`・ネイティブ設定（GeneratedPluginRegistrant を除く）にも参照が無いことを確認した。「版」は PU-F04 で `^<今の版>` を書いた後の、同じメジャーの最新（Upgradable）と次のメジャー（Resolvable）。

### 2.1 外す（未使用。決定 PU-0 A）→ PU-F05

| パッケージ | 今の版 | 外す理由 |
|---|---|---|
| file_picker | 9.0.2 | lib 0 |
| firebase_storage | 12.4.4 | lib 0 |
| flutter_slidable | 4.0.0 | lib 0 |
| googleapis_auth | 1.6.0 | lib 0 |
| image_picker | 1.1.2 | lib 0 |
| ionicons | 0.2.2 | lib 0 |
| ios_utsname_ext | 2.3.0 | lib 0 |
| nil | 1.1.1 | lib 0 |
| permission_handler | 11.4.0 | lib 0（位置情報は geolocator 自身の権限 API を使用） |
| provider | 6.1.2 | lib 0 |
| quickalert | 1.1.0 | lib 0 |
| rxdart | 0.28.0 | lib 0 |
| url_launcher | 6.3.1 | lib 0 |
| data_table_2 | 2.5.18 | lib 0 |
| excel | 4.0.6 | lib 0 |
| device_imei | 0.0.4+2 | lib 0 |
| flutter_custom_selector | 0.0.3 | lib 0 |
| flutter_datetime_picker_plus | 2.2.0 | lib 0 |
| flutter_device_identifier | 0.0.1 | lib 0 |
| flutter_dotenv | 5.2.1 | lib 0（`.env` アセットは外れている） |
| font_awesome_flutter | 10.8.0 | lib 0 |
| path | 1.9.1 | lib 0（SDK 同梱の `path` は他のパッケージが引くので lock には残る） |

- 外すと消えるネイティブ: DKImagePickerController 系・permission_handler・url_launcher・device_imei など（Pods・Gradle の依存が減る）。Info.plist・AndroidManifest の権限の文言は消さない（後でやる）。
- 残す（import は 0 だが他が再エクスポート）: `flutter_riverpod`（`hooks_riverpod` が再エクスポート）、`json_annotation`（`freezed_annotation` が再エクスポート）。
- 外した結果の整合は scratch で `pub get` が通ることを確認済み（リポジトリは変えていない）。

### 2.2 上げる

| パッケージ | 今 → 上げる版 | メジャー | ネイティブ | 見た目が変わるか | 担当 |
|---|---|---|---|---|---|
| http | 1.3.0 → 1.6.0 | 内 | 無 | なし | PU-F06 |
| logger | 2.5.0 → 2.8.0 | 内 | 無 | なし（出力形式のみ） | PU-F06 |
| uuid | 4.5.1 → 4.6.0 | 内 | 無 | なし | PU-F06 |
| freezed_annotation | 3.0.0 → 3.1.0 | 内 | 無 | なし | PU-F06 |
| flutter_hooks | 0.21.2 → 0.21.3+1 | 内 | 無 | なし | PU-F06 |
| flutter_launcher_icons（dev ツール） | 0.14.3 → 0.14.4 | 内 | 無 | なし | PU-F06 |
| path_provider | 2.1.5 → 2.1.6 | 内 | 有 | なし | PU-F07 |
| sqflite | 2.4.2 → 2.4.6 | 内 | 有 | なし | PU-F07 |
| webview_flutter | 4.10.0 → 4.14.1 | 内 | 有 | 不明（利用規約の WebView。CHANGELOG 未確認。F07 で確認し、変わるなら見送り） | PU-F07 |
| mobile_scanner | 6.0.6 → 6.0.11 | 内 | 有 | 不明（カメラ画面。パッチのみ。未確認） | PU-F07 |
| geolocator | 13.0.2 → 13.0.4 | 内 | 有 | なし | PU-F07（F12 で 14 へ上げるなら不要） |
| firebase_core | 3.12.1 → 3.15.2 | 内 | 有 | なし | PU-F08 |
| cloud_firestore | 5.6.5 → 5.6.12 | 内 | 有 | なし | PU-F08 |
| firebase_auth | 5.5.1 → 5.7.0 | 内 | 有 | なし | PU-F08 |
| firebase_messaging | 15.2.4 → 15.2.10 | 内 | 有 | なし | PU-F08 |
| firestore_cache | 2.16.1 → 2.17.9 | 内 | 無 | なし | PU-F08 |
| freezed（dev） | 3.0.2 → 3.0.6 | 内 | 無 | なし（生成コード） | PU-F09 |
| json_serializable（dev） | 6.9.4 → 6.9.5 | 内 | 無 | なし | PU-F09 |
| auto_route | 10.0.0 → 10.3.0 | 内 | 無 | なし（生成コードの再生成。F09 で差分確認） | PU-F09 |
| auto_route_generator（dev） | 10.0.1 → 10.2.3 | 内 | 無 | なし | PU-F09 |
| flutter_lints（dev） | 5.0.0 → 6.0.0 | メジャー | 無 | なし（警告の規則のみ） | PU-F10 |
| device_info_plus | 11.3.2 → 13.3.0 | メジャー（2段） | 有 | なし（端末登録の値の形をテスト） | PU-F11 |
| package_info_plus | 9.0.1 → 10.2.2 | メジャー | 有 | なし | PU-F11 |
| app_settings | 5.2.0 → 9.1.0 | メジャー（4段） | 有 | なし（設定画面を開くだけ） | PU-F11 |
| geolocator | 13.0.2 → 14.1.2 | メジャー | 有（geolocator_android 5） | なし（権限の文言は変えない） | PU-F12 |
| geocoding | 3.0.0 → 5.0.1 | メジャー（2段） | 有 | なし | PU-F12 |
| flutter_local_notifications | 18.0.1 → 23.0.4 | メジャー（5段） | 有（desugaring 等が要れば止まる） | なし（見た目はOSの通知） | PU-F13 |
| local_auth | 2.3.0 → 3.0.2 | メジャー | 有（Android の Activity 親クラスの変更が要れば止まる） | なし（OS のダイアログ） | PU-F14 |
| flutter_secure_storage | 9.2.4 → 11.2.0（**計画は 10。最新は 11**） | メジャー（2段） | 有 | なし（データ移行が要点） | PU-F15 |
| firebase_core | 3.x → 4.15.2 | メジャー | 有 | なし | PU-F16 |
| cloud_firestore | 5.x → 6.10.2 | メジャー | 有 | なし | PU-F16 |
| firebase_auth | 5.x → 6.7.1 | メジャー | 有 | なし | PU-F16 |
| firebase_messaging | 15.x → 16.7.1 | メジャー | 有 | なし | PU-F16 |
| firestore_cache | 2.17.9 → 2.20.0（cloud_firestore 6 との両立は F16 で確認。pub は resolvable と表示） | 内 | 無 | なし | PU-F16 |

### 2.3 見送り（後でやる）

| パッケージ | 今 | 次の版 | 理由 |
|---|---|---|---|
| flutter_riverpod・hooks_riverpod・riverpod_annotation・riverpod_generator | 2.6.1・2.6.1・2.6.1・2.6.5 | 3.5.0・3.5.0・4.0.8・4.0.10 | PU-c（Riverpod 3。挙動が変わる。利用ファイル約 53） |
| build_runner（dev） | 2.4.15 | 2.15.1 | riverpod_generator 2.x が analyzer 7 に縛る（analyzer 7.3.0 → 14 が最新）。縛り |
| freezed（dev） | 3.0.2→3.0.6 まで | 4.0.3 | analyzer の縛り。PU-F09 は 3.0.x の中 |
| json_annotation | 4.9.0 | 4.12.0 | `json_serializable` 6.9 と対。両方を上げる価値が小さい（analyzer の縛り。F09 の結果で再判断） |
| auto_route | 10.3.0 まで | 11.2.0 | PU-c（ルーター全体の生成コード） |
| dropdown_button2 | 2.3.9 | 3.1.0・4.0.0 | PU-c（見た目・部品が変わる） |
| flutter_form_builder | 10.3.0+2 | 11.0.0 | PU-c（既定のエラー文言が変わる） |
| form_builder_validators | 11.1.2 | 11.3.0 | 文言が変わるか不明（未確認）。PU-c にまとめる |
| flutter_settings_screens | 0.3.4 | 0.3.5 | UI 部品。見た目が不明（未確認）。後でやる |
| badges | 3.1.2 | 3.2.0（4.0.1 はメジャー） | UI 部品。見た目が不明。後でやる |
| mobile_scanner | 6.0.11 まで | 7.5.0 | PU-c（カメラ画面） |
| intl | 0.20.2 | 0.20.3 | flutter_localizations が版を決める |
| flutter_secure_storage_macos（間接） | 3.1.3 | — | discontinued（macOS。モバイルに影響なし）。js・build_resolvers・build_runner_core も discontinued（build_runner 縛りの結果。後でやる） |

### 2.4 変えない

custom_text_form_field_plus・timeago（最新）、flutter_app_badger 1.5.0（最新の確認は F01 では未実施。利用 lib 2）、flutter_localizations・flutter（SDK）。

## 3. メジャーの差がある間接依存（43）

analyzer（7.3.0 → 14.7.0）・_fe_analyzer_shared・source_gen（2.0.0 → 4.3.1）・build（2.4.2 → 5.0.0）・build_resolvers・build_runner_core・riverpod（2.6.1 → 3.5.0）・riverpod_analyzer_utils は §2.3 の縛りで動かない。
firebase 系の `*_platform_interface`・`*_web`、`flutter_secure_storage_*`、`geolocator_android`・`geocoding_*`・`local_auth_*`・`permission_handler_android`（外す）・`device_info_plus_platform_interface`・`package_info_plus_platform_interface`・`flutter_local_notifications_*` は親の更新（§2.2 の各タスク）で動く。archive・equatable・petitparser・xml・win32・vm_service・web_socket・package_config・built_collection・lints は親が決める（直接は触らない）。

## 4. iOS のスキーム（`xcodebuild -list -workspace ios/Runner.xcworkspace`）

アプリのスキームは **`Runner` だけ**（`ios/Runner.xcodeproj/xcshareddata/xcschemes/` に `Runner`・`Runner copy`）。`katosanshoDev` などの flavor 用スキームは **無い**（docs/build-flavors.md の「iOS は flavor 化されていない」と同じ）。それ以外のスキームは CocoaPods のプラグイン（Pods）。
このため `tool/build_flavors.sh --ios` は、flavor 付きは「スキームが無い」で SKIP し、flavor 無しの `Runner`（加藤産商の本番の設定）を 1 つビルドする。

## 5. 計画との差

1. **flutter_secure_storage は 10 でなく 11.2.0 が最新**（plan は 9→10）。PU-F15 で「11 まで一度に」か「10 で止める」かを CP-1 で決める。
2. flutter_local_notifications は 18 → 23（5 メジャー）、app_settings は 5 → 9（4 メジャー）で、計画の想定より差が大きい。F11・F13 で CHANGELOG を読んで中間の版で止める判断があり得る。
3. ios の基準線が**変更前から失敗**（§6）。
4. 外す直接依存が 22（計画の候補 18 に path・permission_handler・url_launcher・provider ほかが加わった）。permission_handler が消えるので PU-F12 の対象は geolocator・geocoding の 2 つ。
5. `flutter analyze` は変更前から exit 1（31 件）。

## 6. ビルドの基準線（変更前。`tool/build_flavors.sh`）

| 対象 | 結果 | 所要時間 |
|---|---|---|
| android debug katosanshoDev | OK | 25s（初回）／11s |
| android debug katosanshoProd | OK | 18s／7s |
| android debug saikoDev | OK | 12s／12s |
| android debug saikoProd | OK | 17s／7s |
| android debug tsurumiDev | OK | 18s／8s |
| android debug tsurumiProd | OK | 17s／8s |
| android release katosanshoProd（署名なし） | OK | 29s |
| android release saikoProd | OK | 28s |
| android release tsurumiProd | OK | 26s |
| ios debug（flavor 付き 6 つ） | SKIP（スキームが無い） | — |
| ios debug Runner（`--no-codesign`、加藤産商の設定） | **FAIL**（再実行しても同じ） | 約 60s |

iOS の失敗: xcodebuild の「Could not resolve package dependencies: no versions of 'firebase-ios-sdk' match the requirement 11.8.0..<12.0.0 and 'firebase_auth-5.5.1' depends on 'firebase-ios-sdk' 11.8.0..<12.0.0」（Swift Package Manager の解決。ネットワークまたは SwiftPM のキャッシュの問題の可能性。タグ 11.8.0 は GitHub に存在する）。ビルドの副作用で `ios/Flutter/AppFrameworkInfo.plist`・`ios/Runner.xcodeproj/project.pbxproj` が書き換わるので、失敗後に `git checkout` で戻した。この状態では iOS を使う PU-F05・F07・F08 以降の検証ができない。

## 7. 最終結果（PU-F17、2026-12-01）

### 7.1 検証

- `flutter test`: 128 件緑。`flutter analyze lib test`: 29 件（error 0。変更前 31）。
- `bash tool/build_flavors.sh --ios --release`: Android debug 6 flavor・release（署名なし）Prod 3 社は OK。iOS は flavor スキームが無いため SKIP、flavor 無しの `Runner` は **FAIL**（変更前から同じ。SwiftPM が `firebase-ios-sdk 12.19.3` を解決できない。環境（ネットワーク・SwiftPM キャッシュ）の問題。人間が手元で `pod install`＋ビルド）。

### 7.2 後の版（上げた結果）と見送り

| パッケージ | 後の版 | 次の版 | 見送り理由 |
|---|---|---|---|
| firebase_core・cloud_firestore・firebase_auth・firebase_messaging | 4.15.2・6.10.2・6.7.1・16.7.1 | 5.2.0・7.2.0・7.1.0・17.1.0 | 次のメジャー。このフェーズの範囲外（後でやる） |
| firestore_cache | 2.20.0 | 2.21.7 | cloud_firestore の版に従う |
| flutter_secure_storage | 10.3.4 | 11.2.0 | 計画は 10 まで。11 は後でやる |
| flutter_local_notifications | 22.3.3 | 23.0.4 | compileSdk 37・AGP 8.12 が要る（縛り） |
| geolocator | 14.0.2 | 14.1.2 | package_info_plus など F11 持ち越しと同じ Android compile 問題（BLOCKED。Kotlin/AGP 設定の見直し後） |
| device_info_plus・package_info_plus | 12.4.0・9.0.1 | 13.3.0・10.2.2 | 同上（PackageInfoPlugin が見つからない）。secure_storage 10 で win32 縛りは解消済み |
| mobile_scanner・sqflite | 6.0.6・2.4.2（lock） | 6.0.11・2.4.6（7.5.0） | compileSdk 36 が要った（現在は 36 なので、再試行は可能。7 系は見た目が変わる） |
| Riverpod 一式・riverpod_generator・build_runner・freezed・json_*・auto_route | 2.6.x・2.4.15・3.0.6・4.9.0・10.3.0 | 3.5.0／4.0.x・2.17.1・4.0.3・11.2.0 | PU-c（Riverpod 3、analyzer の縛り、ルーター全体） |
| dropdown_button2・flutter_form_builder・form_builder_validators・flutter_settings_screens・badges | 2.3.9・10.3.0+2・11.1.2・0.3.4・3.1.2 | 3.1.0／4.0.0・11.0.0・11.3.0・0.3.5・3.2.0／4.0.1 | 見た目・文言が変わる、または不明 |
| intl | 0.20.2 | 0.20.3 | flutter_localizations が決める |
