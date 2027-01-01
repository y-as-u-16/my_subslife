# Repository Guidelines

SubsLife は、サブスク管理と手入力の家計簿を 1 つにした Flutter アプリです。データは端末内の SQLite と `shared_preferences` だけに保存し、ログインやクラウド同期はありません。外部と通信するのは、広告（AdMob）と為替レートの取得（Frankfurter）だけです。レートは、合計と違う通貨のサブスクがあるときだけ 1 日 1 回まで取り、利用者の金額やサブスク名は送りません。

配信しているのは iOS 版だけです。Android 版は出しません。`frontend/` の `android/`・`web/`・`macos/`・`linux/`・`windows/` は配信に使いませんが、消さないでください。`android/` の起動画面の色は、テスト（`frontend/test/app/launch_colors_test.dart`）がアプリの色と照合しています。

## プロジェクト構成

- `frontend/`: Flutter アプリ本体
  - `lib/app/`: 起動、依存の組み立て、下のタブ
  - `lib/core/`: 機能をまたいで使うもの
  - `lib/features/<機能>/{domain,data,presentation}`: 機能ごとの計算・保存・画面
  - `test/`: `lib/` と同じ形に並べたテスト
- `docs/`: 構成のルールと App Store 提出の手順。`00_基本設計書.md` は当初の構想で、AI 機能や課金など今のアプリに無いものを含む
- `design/`: アイコンと起動画面の元データ。作り直す手順は [design/README.md](design/README.md)
- `scripts/`: 構成と機密情報の検査、iOS のビルドが要る変更かの判定
- `tools/appstore/`: App Store のバージョン作成・掲載画像・掲載文・ビルドの選択・審査申請の道具

層の分け方、依存のルール、画面を足す手順、変えてはいけない保存名は [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) が正です。コードを変える前に読んでください。

## 開発コマンド

Flutter の版は `frontend/.fvmrc` で固定し、`fvm` で使います。次は `frontend/` で実行します。

```bash
fvm flutter pub get
fvm flutter run
fvm flutter analyze
fvm flutter test
```

次はリポジトリ直下で実行します。

```bash
./scripts/check-architecture.sh   # docs/ARCHITECTURE.md の番号付きルール
./scripts/check-no-secrets.sh     # 公開してはいけない値やファイル
```

## CI と配信

- CI（`.github/workflows/ci.yml`）が `flutter analyze` と `flutter test` を、Guards（`guards.yml`）が上の 2 つの検査と `tools/appstore/` のテストを、PR と `main` への push で実行します。
- iOS のビルドに関わる変更がある PR では、CI が署名なしのリリースビルド（「iOS Build」）も試します。対象のファイルは `scripts/needs-ios-build.sh` にあり、ビルドに効くファイルを足したらここにも足します。`main` への push では動きません。手で試すときは `gh workflow run ci.yml --ref <ブランチ>` を実行します。
- TestFlight への配信は手動です。`main` に入れただけでは配信しません。上げたいときに、GitHub の Actions で「CD」（`cd.yml`）の「Run workflow」を `main` で押すか、`gh workflow run cd.yml --ref main` を実行します。`main` 以外のブランチを選んでも配信しません。
- 新しいバージョンの作成、App Store の掲載文・画像の登録、ビルドの差し替え、審査への提出も、手動の「Store Listing」（`store-listing.yml`）でできます（[docs/STORE_TEXT.md](docs/STORE_TEXT.md)・[docs/SCREENSHOTS.md](docs/SCREENSHOTS.md)・[docs/STORE_SUBMISSION.md](docs/STORE_SUBMISSION.md)）。「確認だけ」は何も変えず、つながるかと状態だけを調べます。それ以外は押すとすぐに App Store Connect が変わるので、頼まれたときだけにします。価格の変更は入れません。
- 「審査に提出」は、承認されると自動で公開されます。エージェントは、版とビルドを示して利用者の OK を毎回もらってから動かします。前の提出の OK や「リリースを進めて」のような頼みを、提出の OK とみなしません。

## コーディング規約

- Lint は `frontend/analysis_options.yaml`（`flutter_lints`）。`flutter analyze` の指摘はゼロに保つ。
- 命名: クラス・Widget は PascalCase、関数・変数・定数は lowerCamelCase、ファイルは `snake_case.dart`。画面は `*_screen.dart`、ViewModel は `*_view_model.dart`。
- `lib/` のコードは `package:subslife/` から import する。`test/support/` はテストから相対パスで読む。
- 画面に出す文言は直接書かず、`frontend/lib/core/l10n/` の日本語と英語の ARB に足して `fvm flutter gen-l10n` を実行する（[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) の「文言と言語」）。

## テスト

- `flutter_test` を使い、ファイル名は `<対象>_test.dart` にする。
- 計算・Repository・ViewModel は単体テスト、画面の操作や表示は Widget テストで確かめる。
- 偽物の Repository とサンプルデータは `frontend/test/support/` にある。

## ブランチ・コミット・PR

- 先に Issue を立て、ブランチは `<type>/<Issue番号>-<短い名前>` にする（例: `fix/25-admob-account`）。
- コミットは Conventional Commits の形で、説明は日本語（例: `fix: TestFlight 版ではテスト用の広告を出す`）。
- PR の本文に目的と確かめたことを書き、`Closes #<番号>` で Issue に紐づける。画面を変えたらスクリーンショットを付ける。

## 設定ファイルと機密情報

このリポジトリは公開です。

- `frontend/.env` は git に入れない。無いとビルドできないので、clone したら `ADMOB_BANNER_AD_UNIT_ID=` の 1 行で作る（作り方は [README.md](README.md)）。アプリは `flutter_dotenv` で読む。
- `.env` はアプリに同梱されるので、秘密の鍵を書かない。
- デバッグ実行と TestFlight 版では Google のテスト広告、App Store 版だけ本番の広告を出す（`frontend/lib/core/ads/ad_service.dart`）。同意と追跡の確認が済むまで広告は始めない（[docs/ADS.md](docs/ADS.md)）。
- Team ID・メールアドレス・署名の鍵・本番の広告ユニット ID をコミットしない。Xcode が `DEVELOPMENT_TEAM` を書き戻したら、`""` に戻す。

## エージェント/ツール方針（MCP: Context7）

- ドキュメント参照: Context7 で外部ライブラリの公式ドキュメントを取得。`resolve-library-id` → `query-docs` の順で使用。
- 計画管理: 変更前に、使っている道具の計画機能（Codex なら `update_plan`）で短い TODO を共有し、常に1件のみ `in_progress` とする。
- 実行前メッセージ: コマンドや変更適用の直前に1–2文のプレアンブルを添える（目的と直近の操作を明示）。
- 検証: PR の前に `flutter analyze`・`flutter test`・`scripts/` の 2 つの検査を通す。
