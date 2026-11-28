# P5-00b 調査: 埼光・鶴見にだけある画面・機能

調査日: 2026-11-28 / 読んだもの: K（加藤産商 `anpi_report_kato`）・S（`anpi_report_saiko`）・T（`anpi_report_tsurumi`）の `lib/`。コードは変えていない。
S・T の作業ツリーは `fix/p1-secrets-earthquake` ブランチでクリーン（未コミットの変更なし）。

## 1. 画面とルートの対応
ルート（`app_router.dart` の page）は 3 社とも同じ構成。違いは次の 1 点だけ。

| 画面 | K | S | T | 備考 |
|---|---|---|---|---|
| root / signin / signup / scanqr / tabsrouter | 有 | 有 | 有 | S だけ `tabsrouter_screen.dart` が `authenticated/` 直下。ファイル配置が違うだけ |
| apphome / postenquete / editreport | 有 | 有 | 有 | S は `tabs/apphome*/` の下 |
| settings / topicselect / theotherops / terms / privacypolicy / aboutthisapp / appversionhistory | 有 | 有 | 有 | |
| notiadmin / notiadmindetails / templateadmin / useradmin | 有 | 有 | 有 | |
| **playadmin（`PlayAdminRoute`）** | **有** | **無** | 有 | S にだけ無い。K・T の中身は同等か要確認 |

- S は `screens/authenticated/tabs/…` の入れ子配置、K・T は `screens/authenticated/…` の平置き。統一時は K の配置に合わせる（推奨）。
- ルート名・パスは同じなので、`auto_route` の統合は容易。

## 2. S・T にだけあるもの（K に無い）
| 場所 | 内容 | 推奨 |
|---|---|---|
| `repository/local/biometric_credential_store.dart`（S 85行・T 84行） | 生体認証用の資格情報を端末に保存 | **移植を推奨**。ただしパスワードを端末の secure storage に保存する設計なので、そのまま移さず planner が再設計（`local_auth`・`flutter_secure_storage` は K の pubspec にもある＝依存追加は不要） |
| `repository/local/login_history.dart`（S 62行・T 69行） | ログイン履歴の email を端末に保存（サインイン画面の候補） | 移植を推奨（小さい） |
| `repository/local/withdrawal_cleanup.dart`（19行） | 退会時に上の 2 つを消す | 上の 2 つを移すなら必須 |
| `signin_screen.dart`・`signup_screen.dart` | 上の 3 つを使う UI（生体認証ログイン） | 同上。K の signin は Neon（Better Auth）版に作り替わっているので、差分の移植は P5-08 以降 |
| `NSFaceIDUsageDescription`（iOS Info.plist） | Face ID の使用目的の文言 | 生体認証を移すなら必須。K には無い（P5-08a で足す） |
| `entity/userattr/companycode.dart` | S・T にあるが 0 バイト（空ファイル） | 移植不要 |
| `models/firestoreuser/`・`profile/`・`userreport/`（S のフォルダ構成） | K の `models/*.dart` と同じ名前の別構成 | 移植不要（Firestore 版。P5-d の A で S・T の Firestore 版は作らない） |
| `providers/firestore/template/`・`userreport/userreport_notifier.dart`・`firestoreuser/user_update_payload.dart` | Firestore の読み書き | 移植不要（同上） |
| `providers/sqlite/users/users_db_schema.dart`（T） | SQLite のスキーマを分離 | 要確認。K では `providers/sqlite` が別構成。P5-08 で比較 |
| `router/guard/auth_guard.dart`・`noauth_guard.dart`（S） | K の `authguard.dart`・`noauthguard.dart` と同じ役割（名前だけ違う） | 移植不要 |

## 3. K にだけあるもの（S・T に無い）
- `repository/api/`（Neon の `/api/app/*` クライアント）、`repository/betterauth/`、`providers/api`・`providers/betterauth`: 統一アプリの土台。S・T は Firestore 直結。
- `repository/firebase/officelocation_repo.dart`・`topic_repo.dart`、`models/deviceinfo*`・`prevnotis`・`report/`、`providers/thememode`・`providers/sqlite`、`layouts/`・`components/`・`platform-dependent/`・`data/noti_template.json`。
- `providers/appStatus/appBootStatus.dart`。

## 4. 会社名・部署・拠点の直書き（`grep -rn "加藤産商\|埼光\|鶴見" lib`）
| ファイル | 行 | 内容 | 直し方 |
|---|---|---|---|
| K `screens/authenticated/aboutthisapp_screen.dart` | 59 | `Text("加藤産商安否アプリ")` | P5-09: `CompanyConfig.appName` |
| S `entity/userattr/office_location.dart` | 5・6 | `【加藤産商】`・`【鶴見化学】`（他社の拠点の選択肢） | P5-09/P5-10: 会社の `CompanyConfig` の拠点だけに |
| S `entity/userattr/department.dart` | 19 | `【鶴見化学】` | 同上 |
| T `entity/userattr/office_location.dart` | 6 | `【加藤産商】` | 同上 |

- 部署・拠点の enum は会社ごとに個数が違う（K: 部署18・拠点7、S: 部署14・拠点4、T: 部署5・拠点4）。`joblevel.dart` も3社で差がある。`CompanyConfig` に持たせる値は K-Web の `src/config/*.ts` に合わせる（P5-01）。
- 画面の中にコメント・文言として会社名が出るものは、上の grep で出た4か所だけ。`lib/` の外（AndroidManifest の label、iOS の Info.plist の表示名）は P5-06・P5-08 で扱う。
- `signin_screen.dart:274`・`signup_screen.dart:47` に会社コードの値が書かれたコメントがある（K。値はこの文書に書かない。P5-03b で消す）。

## 5. 移植の要否（まとめ）
1. 生体認証ログイン（biometric_credential_store・login_history・withdrawal_cleanup と signin/signup の UI）: **移植する価値あり**。ただし P5-03b（`.env` 廃止）・P5-04 の後。`BiometricCredentialStore` は email とパスワードを端末の secure storage（`flutter_secure_storage`）に保存する。ハッシュだけを保存する規則の対象は DB だが、端末側もそのまま移さず設計を見直す。planner で再計画。
2. S の playadmin 欠落: K・T の `PlayAdminScreen` は統一アプリでは `CompanyConfig` の機能フラグ（埼光は無効）にするのが無難。
3. Firestore 版のコード差: 移植しない（P5-d）。
4. 直書きの会社名: P5-09 で `CompanyConfig` に。
