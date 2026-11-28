# flavor のビルド手順

会社（加藤産商・埼光・鶴見）× 環境（prod・dev）の6つの flavor を、1つのコードからビルドする。

## 1. flavor の一覧とストアID

| flavor | 会社 | 環境 | Android applicationId | iOS bundle id |
|---|---|---|---|---|
| `katosanshoProd` | 加藤産商 | 本番 | `com.katoanpireport.flutter.app` | `com.applpsefew.comdcsd.anpireportapp`（今の ID） |
| `katosanshoDev` | 加藤産商 | 開発 | `com.katoanpireport.flutter.app.dev` | 未整備（P5-08） |
| `saikoProd` | 埼光 | 本番 | `com.saiko.flutter.anpi.app` | 未整備（P5-08） |
| `saikoDev` | 埼光 | 開発 | `com.saiko.flutter.anpi.app.dev` | 未整備（P5-08） |
| `tsurumiProd` | 鶴見 | 本番 | `com.tsurumi.flutter.anpi.app` | 未整備（P5-08） |
| `tsurumiDev` | 鶴見 | 開発 | `com.tsurumi.flutter.anpi.app.dev` | 未整備（P5-08） |

- **本番のストアIDは変えない。** Android の3つは `test/store_ids_test.dart` が固定している。
- dev は prod に `.dev` を付ける。アプリ名は dev だけ「【開発】」が付く。
- 現在 iOS は flavor 化されておらず、`ios/Runner.xcodeproj` の bundle id は加藤産商のものだけ。iOS の flavor は P5-08a〜c で整える。

## 2. `config/<flavor>.json` の作り方

ビルド時の設定は `--dart-define-from-file` で渡す。**実際の値のファイルは git に入れない**（`.gitignore` の `config/*.json`）。

```sh
cp config/katosanshoProd.json.example config/katosanshoProd.json
# 開いて値を入れる
```

| キー | 内容 |
|---|---|
| `APP_ENV` | `production` または `development`（flavor の環境と合わせる） |
| `COMPANY_ID` | `katosansho`・`saiko`・`tsurumi`（flavor の会社と違うと起動時エラー） |
| `APISRV_BASEURL` | API のホスト（`https://…`）。prod で https でない・`.invalid` は起動時エラー。dev は3社すべての本番ホストを拒否（`CompanyConfig.productionApiHosts`） |
| `COMPANYAUTHCODE` | 会社コード（秘密。ファイルに書き、コードやドキュメントに書かない） |
| `ENABLE_NEON_DATA_API` | `true` で Neon の API を使う |
| `ENABLE_BETTER_AUTH_BRIDGE` | `true` で Better Auth のブリッジを使う |
| `FIREBASE_FCM_VAPID_KEY` | Web プッシュ用（秘密ではないが git には入れない） |

`.json.example` のダミー値のままだと、prod は起動時に止まる（`https://example.invalid`）。

## 3. ビルドコマンド

`--flavor` と `--dart-define-from-file` は必ず同じ flavor にそろえる。

```sh
# Android（APK / App Bundle）
flutter build apk    --flavor katosanshoProd --dart-define-from-file=config/katosanshoProd.json
flutter build appbundle --flavor saikoProd   --dart-define-from-file=config/saikoProd.json
flutter build apk    --flavor tsurumiDev     --dart-define-from-file=config/tsurumiDev.json --debug

# 開発中の実行
flutter run --flavor saikoDev --dart-define-from-file=config/saikoDev.json
```

flavor 名は `katosanshoProd` / `katosanshoDev` / `saikoProd` / `saikoDev` / `tsurumiProd` / `tsurumiDev`。

iOS は P5-08 の完了後、同じ形（`--flavor <名前>`）で `flutter build ios` を使う。

## 4. 署名の鍵

- 鍵（keystore）と `android/key-<company>.properties` は**リポジトリの外**に置く。`properties` は `android/.gitignore`（`key-*.properties`・`key.properties`・`**/*.keystore`）で除外している。
- `key-<company>.properties`（`<company>` は `katosansho`・`saiko`・`tsurumi`）の中身は、`storeFile`（リポジトリ外の keystore への絶対パス）・`storePassword`・`keyAlias`・`keyPassword`。
- release ビルドで、その会社の properties があるときだけ署名が付く。無ければ release は署名されない（ストアには出せない）。debug ビルドは常に debug 署名。
- 加藤産商は従来の `android/key.properties` も使える。
- iOS の署名（Team・プロビジョニング）は Xcode 側の設定で、このリポジトリでは変更しない。

## 5. dev の Firebase の差し込み口

dev 用の Firebase（プロジェクト `anpi-dev`、6アプリ）は人間が登録する（HP7）。登録されるまで dev は Firebase を初期化できない。

- Dart: `lib/firebase/options_selector.dart` の `firebaseOptionsFor` は、dev のとき `UnsupportedError` を返す。dev 用の `options_<company>_dev.dart` を作り、ここで返す。
- Android: `google-services.json` は `android/app/` にある（prod のみ）。dev の `google-services.json` は `android/app/src/<flavor>/` に置く（Google Services プラグインが flavor ごとの置き場を読む）。
- iOS: dev の `GoogleService-Info.plist` は P5-08a の `ios/config/<company>/dev/` に置く想定。
- **Firebase の設定ファイル・秘密の値は、人間が作って置く。エージェントはコミットしない。**
