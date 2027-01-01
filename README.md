# SubsLife

サブスク管理と手入力の家計簿を 1 つにした、iPhone・iPad 向けの Flutter アプリです。App Store での名前は「サブスライフ」です。

無料で使え、画面に広告（AdMob）が出ます。会員登録やクラウド同期はなく、入力した記録は端末の中だけに保存します。広告のほかに通信するのは、参考の為替レートの取得だけです（下の「通貨」）。

## 主な機能

- **ホーム**: 今月の予算の残り、1 週間以内の引き落とし、カテゴリ別の支出、最近の支出
- **サブスク**: 月額・年額・日数を決めた周期で登録。次の支払日と、毎月・1 年の合計を自動で計算。契約中・無料トライアル中・解約済みに分けて表示し、名前やカテゴリで検索
- **カレンダー**: サブスクの引き落としと支出を同じカレンダーに表示
- **家計簿**: 支出を手入力で記録し、月ごとに一覧で表示
- **分析**: カテゴリ別の割合と、直近 6 か月の支出の推移
- **通貨**: サブスクごとに円かドルを選べ、合計・予算・グラフは設定で選んだ 1 つの通貨（最初は円）で表示。ほかの通貨のサブスクは参考レートで換算し、「約」を付ける。レートは [Frankfurter](https://frankfurter.dev) から 1 日 1 回まで取って端末に保存し、圏外では前回のレートを使う。換算が要らなければ通信せず、金額やサブスク名は送らない
- **予算**: 毎月の予算と、警告を出す割合を設定。割合に達したときと予算を超えたときは、ホームの表示が変わる（プッシュ通知はない）

画面は日本語と英語に対応し、端末の言語に合わせて変わります（設定画面でも選べます）。端末の設定に合わせてダークモードになります。

## 技術スタック

- **Flutter / Dart**
- **provider**: ViewModel と依存の受け渡し
- **sqflite（SQLite）**: サブスクと支出の保存
- **shared_preferences**: 予算・表示言語・合計の通貨の設定と、最後に取れた為替レートの保存
- **table_calendar / fl_chart**: カレンダーとグラフ
- **google_mobile_ads**: 広告

使っているパッケージの一覧と版は [frontend/pubspec.yaml](frontend/pubspec.yaml) にあります。

## プロジェクト構造

```
my_subslife/
├── frontend/           Flutter アプリ本体
│   ├── lib/
│   │   ├── main.dart   起動の入り口
│   │   ├── app/        起動・依存の組み立て・下のタブ
│   │   ├── core/       機能をまたいで使うもの
│   │   └── features/   機能ごとの計算・保存・画面
│   ├── test/           テスト（lib と同じ形）
│   ├── demo/           App Store の画像を撮るための、架空のデータを入れたアプリ
│   └── ios/            iOS の設定と配信（fastlane）
├── docs/               構成のルールと、App Store の掲載・提出の手順
├── design/             アイコンと起動画面の元データ
├── scripts/            構成と機密情報の検査、iOS のビルドが要る変更かの判定
└── tools/appstore/     App Store のバージョン作成・掲載画像・掲載文・ビルドの選択・審査申請の道具
```

配信しているのは iOS 版だけです。`frontend/` にある `android/`・`web/`・`macos/`・`linux/`・`windows/` は配信に使っていません。

## セットアップ

### 必要なもの

- macOS と Xcode
- [CocoaPods](https://cocoapods.org)
- [FVM](https://fvm.app)（Flutter の版をそろえる道具。使う版は [frontend/.fvmrc](frontend/.fvmrc) で固定していて、Dart は Flutter に入っている）

### 手順

1. リポジトリを取得する

```bash
git clone https://github.com/y-as-u-16/my_subslife.git
cd my_subslife/frontend
```

2. 固定した版の Flutter と、依存パッケージを入れる

```bash
fvm install
fvm flutter pub get
```

3. `.env` を作る（`frontend/` の中。無いとビルドできない）

```bash
echo "ADMOB_BANNER_AD_UNIT_ID=" > .env
```

値は空のままで動きます。デバッグ実行と TestFlight 版では Google のテスト広告が出ます。本番の広告ユニット ID は、配信のときに GitHub の Secrets から入れるので、手元の `.env` には書きません。`.env` はアプリに同梱されるので、秘密の鍵は書かないでください。git には入りません。

4. iOS シミュレータを起動して、アプリを動かす

```bash
open -a Simulator
fvm flutter run
```

## 開発

静的解析とテストは `frontend/` で実行します。

```bash
fvm flutter analyze
fvm flutter test
```

構成と機密情報の検査は、リポジトリ直下で実行します。

```bash
./scripts/check-architecture.sh
./scripts/check-no-secrets.sh
```

どれも GitHub Actions が PR ごとに実行します。iOS の設定や依存パッケージなど、iOS のビルドに関わる変更がある PR では、署名なしのリリースビルドも試します。TestFlight への配信は自動では行わず、上げたいときに手動で行います（やり方は [AGENTS.md](AGENTS.md) の「CI と配信」）。

変更するときは、先に Issue を立て、`fix/25-admob-account` のような `<type>/<Issue番号>-<短い名前>` のブランチで作業して PR を出します。

## 詳しい説明

- [AGENTS.md](AGENTS.md): 開発の決まり（コマンド、規約、ブランチ・コミット・PR、機密情報の扱い）
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): 層の分け方、依存のルール、画面を足す手順
- [docs/ADS.md](docs/ADS.md): 広告の同意と追跡の許可
- [docs/STORE_TEXT.md](docs/STORE_TEXT.md): App Store のバージョンの作り方と掲載文の直し方
- [docs/SCREENSHOTS.md](docs/SCREENSHOTS.md): App Store の掲載画像の作り方
- [docs/STORE_SUBMISSION.md](docs/STORE_SUBMISSION.md): App Store の審査に出す手順
- [design/README.md](design/README.md): アイコンと起動画面の作り直し方

## ライセンス

このプロジェクトは私用・学習目的で作成されています。

## 作者

[@y-as-u-16](https://github.com/y-as-u-16)
