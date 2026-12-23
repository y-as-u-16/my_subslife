# 構成と依存のルール

SubsLife は、機能ごとにフォルダを分け、その中を `domain`・`data`・`presentation` の 3 層に分けています。画面は MVVM、データの出し入れは Repository で行います。

番号付きのルールは `scripts/check-architecture.sh` が検査します。

## フォルダ

```
frontend/lib/
├── main.dart          起動の順番（言語 → .env → Firebase → クラウド同期 → 広告 → 画面）
├── app/               組み立て（AppDependencies）、MaterialApp、起動の表示、下のタブ
├── core/              機能をまたいで使うもの
│   ├── ads/           広告
│   ├── database/      SQLite への接続とテーブル
│   ├── firebase/      Firebase の設定値
│   ├── format/        金額の表示
│   ├── presentation/  ViewModel の土台
│   ├── repository/    Repository が持つ状態の形と、それを配る仕組み
│   ├── theme/         色とテーマ
│   ├── time/          現在時刻の受け取り方、日付の計算、日付が変わった知らせ
│   └── widgets/       共通の部品
└── features/
    ├── subscription/  サブスク
    ├── expense/       家計簿
    ├── budget/        予算
    ├── settings/      クラウド同期の設定（今はどの画面からも開けない。Issue #4）
    ├── home/          ホーム（presentation だけ）
    ├── calendar/      カレンダー（presentation だけ）
    └── analytics/     分析（presentation だけ）
```

`frontend/test/` は `lib/` と同じ形に並べます。偽物の Repository やサンプルデータは `test/support/` に置きます。

## 3 つの層

| 層 | 置くもの | 例 |
| --- | --- | --- |
| `domain` | データの形、計算のルール、Repository の抽象クラス | `Subscription`、`BillingSchedule`（請求日の計算）、`SubscriptionRepository` |
| `data` | Repository の実装、SQLite・Firestore・端末設定の読み書き | `SubscriptionRepositoryImpl`、`SubscriptionSqliteService` |
| `presentation` | 画面、ViewModel、部品 | `SubscriptionScreen`、`SubscriptionListViewModel` |

依存の向きは `presentation → domain ← data` です。`domain` はほかの層を知りません。保存先を変えても、画面と計算はそのまま使えます。

## データの流れ

```
画面 ──操作──▶ ViewModel ──▶ Repository（抽象） ◀──実装── RepositoryImpl ──▶ SQLite など
画面 ◀─通知── ViewModel ◀──changes── Repository
```

- **正本は Repository が 1 つだけ持ちます。** Repository は画面ごとではなく、サブスク・支出・予算というデータのまとまりごとに作ります。どこかの画面で変えると `changes` で全部の ViewModel に伝わるので、ホームや分析もすぐに変わります。
- **ViewModel は画面ごとに 1 つです。** 画面に出す値への集計、入力の検証、保存中かどうかを持ちます。`ViewModel`（`ChangeNotifier`）を継承し、`provider` で画面に渡します。色やアイコンは持ちません。
- **画面は ViewModel の値を並べるだけです。** ダイアログや画面の移動、アニメーションは画面の側に置きます。
- **UseCase は作りません。** 複数の ViewModel で重なる計算だけを、`SubscriptionSummary` のように `domain` の関数へ移します。

## ルール

| # | ルール | 理由 |
| --- | --- | --- |
| 1 | `domain` は純粋な Dart だけで書く。使えるのは `dart:` の基本ライブラリ、`core/repository`、`core/time`、`domain` だけ | 画面や保存先の都合が計算に混ざらず、速くテストできる |
| 2 | `presentation` は `data`、`core/database`、`core/firebase`、保存用のパッケージを参照しない | 画面がデータベースの形に縛られない |
| 3 | ViewModel が使えるのは `core/presentation`・`core/repository`・`core/time`・`domain` だけ | 画面を起動せずにテストできる |
| 4 | 画面と部品は Repository を参照しない。使うのは ViewModel | 保存の経路が画面ごとに増えない |
| 5 | `data` は `presentation` と画面用の Flutter ライブラリを参照しない。ほかの機能の `data` も使わない | 機能どうしが実装で絡まない |
| 6 | `core` は `features` と `app` を参照しない。`features` は `app` を参照しない。保存用のパッケージや保存先に触れる `core` は `database` と `firebase` だけ | 共通の部品が特定の機能に引きずられない。画面が共通部品を経由して保存先に触れない |
| 7 | シングルトンを作らず、`app/app_dependencies.dart` で組み立てて渡す。Firebase の `instance` は `main.dart` だけで使う | テストで差し替えられる |
| 8 | 現在時刻は `Clock` で受け取る。`DateTime.now` を書くのは `app/app_dependencies.dart` だけ | 月末や年末の計算を、日付を固定してテストできる |
| 9 | import は `package:subslife/` から書く | 相対パスだと検査をすり抜ける |
| 10 | コードは `app`・`core` のフォルダ・各機能の 3 層のどこかに置く。`screens/` や `models/` のような種類別のフォルダを作らない（各機能の `presentation/widgets/` は可）。1 ファイルは 800 行まで | 1 つの機能の変更が 1 か所にまとまる。決まった場所の外だと、ルール 1〜5 の検査をすり抜ける |

### 例外

- **`settings/data` は、サブスクと家計簿の `data` を使います（ルール 5）。** クラウド同期は、端末にある全部のデータをまとめて送るのが役目だからです。
- **`presentation` どうしは、機能をまたいで参照できます。** 画面の移動と、カテゴリの色・アイコン（`subscription_style.dart`・`expense_style.dart`）を共有するためです。
- **`CalendarEvent` は、カレンダーの ViewModel が使います（ルール 3）。** 部品ではなく、サブスクと支出を 1 つの一覧に並べるための値です。

## 変えられないもの

すでに使っている人のデータを読めなくなるので、次の名前は変えません。

- SQLite のファイル名 `subslife.db`、テーブル `subscriptions`・`expense_entries` とその列
- 端末の設定のキー `monthly_budget`・`budget_notification_enabled`・`budget_warning_threshold`・`cloud_sync_enabled`
- Firestore の場所 `users/{userId}/subscriptions`・`users/{userId}/expense_entries` と項目
- `BillingCycle` などの列挙型の `value`

`subscriptions.nextBillingDate` は、保存した時点の次回請求日です。日が過ぎると古くなるので、アプリは読まずに、開始日と周期から毎回計算します（`BillingSchedule`）。空にできない列なので、書き込みは続けます。

`test/support/legacy_database.dart` は、構成を変える前の版が作ったデータベースを再現します。古いデータを読めることを確かめるためのものなので、アプリの形が変わっても書き換えません。

## 画面を足すとき

1. データの形や計算が増えるなら `domain` に、保存が増えるなら `domain` に抽象、`data` に実装を足す
2. 新しい Repository は `AppDependencies` で組み立て、`app/app.dart` の `MultiProvider` に足す
3. `xxx_view_model.dart` を作り、`test/support/fake_repositories.dart` の偽物でテストする
4. `xxx_screen.dart` で `ChangeNotifierProvider` から ViewModel を作り、大きくなったら `widgets/` に分ける
5. `flutter analyze`、`flutter test`、`./scripts/check-architecture.sh` を通す
