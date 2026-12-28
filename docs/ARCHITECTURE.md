# 構成と依存のルール

SubsLife は、機能ごとにフォルダを分け、その中を `domain`・`data`・`presentation` の 3 層に分けています。画面は MVVM、データの出し入れは Repository で行います。

番号付きのルールは `scripts/check-architecture.sh` が検査します。

## フォルダ

```
frontend/lib/
├── main.dart          起動の順番（.env → 日付の書式 → 表示言語 → 画面）
├── app/               組み立て（AppDependencies）、MaterialApp、起動の表示、下のタブ、広告の確認とレートの取得を始める時機
├── core/              機能をまたいで使うもの
│   ├── ads/           広告と、その前の同意・追跡の確認（ADS.md）
│   ├── database/      SQLite への接続とテーブル
│   ├── format/        金額と日付の表示
│   ├── l10n/          日本語と英語の文言
│   ├── money/         通貨と、通貨の付いた金額
│   ├── presentation/  ViewModel の土台
│   ├── repository/    Repository が持つ状態の形と、それを配る仕組み
│   ├── theme/         色とテーマ
│   ├── time/          現在時刻の受け取り方、日付の計算、日付が変わった知らせ
│   └── widgets/       共通の部品
└── features/
    ├── subscription/  サブスク
    ├── expense/       家計簿
    ├── budget/        予算
    ├── currency/      合計の通貨、為替レート、換算
    ├── settings/      設定（表示言語と、予算・通貨の設定をまとめた画面）
    ├── home/          ホーム（presentation だけ）
    ├── calendar/      カレンダー（presentation だけ）
    └── analytics/     分析（presentation だけ）
```

`frontend/test/` は `lib/` と同じ形に並べます。偽物の Repository やサンプルデータは `test/support/` に置きます。

## 3 つの層

| 層 | 置くもの | 例 |
| --- | --- | --- |
| `domain` | データの形、計算のルール、Repository の抽象クラス | `Subscription`、`BillingSchedule`（請求日の計算）、`SubscriptionRepository` |
| `data` | Repository の実装、SQLite・端末設定の読み書き | `SubscriptionRepositoryImpl`、`SubscriptionSqliteService` |
| `presentation` | 画面、ViewModel、部品 | `SubscriptionScreen`、`SubscriptionListViewModel` |

依存の向きは `presentation → domain ← data` です。`domain` はほかの層を知りません。保存先を変えても、画面と計算はそのまま使えます。

## データの流れ

```
画面 ──操作──▶ ViewModel ──▶ Repository（抽象） ◀──実装── RepositoryImpl ──▶ SQLite など
画面 ◀─通知── ViewModel ◀──changes── Repository
```

- **正本は Repository が 1 つだけ持ちます。** Repository は画面ごとではなく、サブスク・支出・予算・合計の通貨と為替レート・表示言語というデータのまとまりごとに作ります。どこかの画面で変えると `changes` で全部の ViewModel に伝わるので、ホームや分析もすぐに変わります。
- **ViewModel は画面ごとに 1 つです。** 画面に出す値への集計、入力の検証、保存中かどうかを持ちます。`ViewModel`（`ChangeNotifier`）を継承し、`provider` で画面に渡します。色やアイコンは持ちません。表示言語の `LanguageViewModel` と、合計の通貨とレートの `CurrencyViewModel` だけは、いくつもの画面で使うのでアプリの根元に 1 つずつ置きます。
- **画面は ViewModel の値を並べるだけです。** ダイアログや画面の移動、アニメーションは画面の側に置きます。
- **UseCase は作りません。** 複数の ViewModel で重なる計算だけを、`SubscriptionSummary` のように `domain` の関数へ移します。

## ルール

| # | ルール | 理由 |
| --- | --- | --- |
| 1 | `domain` は純粋な Dart だけで書く。使えるのは `dart:` の基本ライブラリ、`core/money`、`core/repository`、`core/time`、`domain` だけ | 画面や保存先の都合が計算に混ざらず、速くテストできる |
| 2 | `presentation` は `data`、`core/database`、保存用のパッケージを参照しない | 画面がデータベースの形に縛られない |
| 3 | ViewModel が使えるのは `core/money`・`core/presentation`・`core/repository`・`core/time`・`domain` だけ | 画面を起動せずにテストできる |
| 4 | 画面と部品は Repository を参照しない。使うのは ViewModel | 保存の経路が画面ごとに増えない |
| 5 | `data` は `presentation` と画面用の Flutter ライブラリを参照しない。ほかの機能の `data` も使わない | 機能どうしが実装で絡まない |
| 6 | `core` は `features` と `app` を参照しない。`features` は `app` を参照しない。保存用のパッケージや保存先に触れる `core` は `database` だけ | 共通の部品が特定の機能に引きずられない。画面が共通部品を経由して保存先に触れない |
| 7 | シングルトンを作らず、`app/app_dependencies.dart` で組み立てて渡す | テストで差し替えられる |
| 8 | 現在時刻は `Clock` で受け取る。`DateTime.now` を書くのは `app/app_dependencies.dart` だけ | 月末や年末の計算を、日付を固定してテストできる |
| 9 | import は `package:subslife/` から書く | 相対パスだと検査をすり抜ける |
| 10 | コードは `app`・`core` のフォルダ・各機能の 3 層のどこかに置く。`screens/` や `models/` のような種類別のフォルダを作らない（各機能の `presentation/widgets/` は可）。1 ファイルは 800 行まで | 1 つの機能の変更が 1 か所にまとまる。決まった場所の外だと、ルール 1〜5 の検査をすり抜ける |

### 例外

- **`presentation` どうしは、機能をまたいで参照できます。** 画面の移動と、カテゴリの色・アイコン（`subscription_style.dart`・`expense_style.dart`）を共有するためです。
- **`CalendarEvent` は、カレンダーの ViewModel が使います（ルール 3）。** 部品ではなく、サブスクと支出を 1 つの一覧に並べるための値です。
- **`app/ads_preparer.dart` は、Repository を直接読みます（ルール 4）。** 画面ではなく、記録があるかを見て広告の確認を始める、組み立ての一部です。`app/exchange_rates_refresher.dart` も同じ理由で、換算が要るかを見てレートを取ります。

## 通貨と換算

- **通貨を持つのはサブスクだけです。** 支出と予算は数字だけを保存し、合計の通貨の金額として扱います。合計の通貨を変えても換算しないので、変える前に画面で知らせます。
- **金額は `Money` で渡します。** 換算した金額は `isApproximate` が真になり、`moneyLabel` が「約」を付けます。`Money` を作らずに数字だけを足すと、円とドルが混ざります。
- **換算は `MoneyConverter` だけで行います。** レートが無くて換算できないものは、0 円や 1:1 で足さず、`MoneyTotal.missingCount` に数えて画面に出します。
- **レートは最後に取れた 1 つだけを保存し、過去の月にも使います。** 応答の形や値がおかしいときと、取れないときは、前回のレートを残します。
- **レートを取るのは、合計と違う通貨のサブスクがあるときだけです。** 成功したらその日はもう取りません。失敗したら 1 分以上空けて、アプリに戻ったときや、サブスク・合計の通貨・日付が変わったときにやり直します。
- **通貨を増やすとき:** `Currency` に足すと、`switch` の書き漏らしが解析エラーになります。1 ドルあたりのレートは、足した通貨の分も自動で取りに行きます。`exchange_rates_mapper.dart` に、おかしな値を弾く範囲も書きます。前の版が保存したレートは足した通貨が無いので使わず、次に取れるまで換算できません。

## 文言と言語

日本語と英語に対応しています。Flutter 標準の `gen_l10n` を使い、文言は `core/l10n` の `app_en.arb` と `app_ja.arb` に、同じ名前で 1 つずつ書きます。

- **文言を足す・直すとき:** 2 つの ARB を直し、`frontend/` で `fvm flutter gen-l10n` を実行して、できた `core/l10n/generated/` も一緒にコミットします。画面では `context.l10n.<名前>` で使います。
- **`domain` と ViewModel は文言を持ちません。** 列挙型や入力エラーの種類だけを返し、`presentation` の `*_labels.dart` で文言に変えます。
- **日付と金額の形は `core/format` にまとめます。** 画面で `DateFormat` や `NumberFormat` を直接使うと、言語を切り替えても前の形が残ります。
- **言語の決まり方:** 設定画面で選んだ言語、無ければ端末の言語、どちらも日本語・英語でなければ英語です。描画の前に読むので、別の言語が一瞬見えることはありません。
- **言語を増やすとき:** ARB を足し、`AppLanguage` と、`ios/Runner/Info.plist` の `CFBundleLocalizations` にも足します。

訳の抜け・日本語の直書き・iOS の設定とのずれは `test/core/l10n/translations_test.dart` が、生成し忘れは CI が見つけます。画面に英語を直接書いた場合は見つからないので、差分を見て確かめます。

## 変えられないもの

すでに使っている人のデータを読めなくなるので、次の名前は変えません。

- SQLite のファイル名 `subslife.db`、テーブル `subscriptions`・`expense_entries` とその列
- 端末の設定のキー `monthly_budget`・`budget_warning_threshold`・`app_language`・`total_currency`・`exchange_rates`
- `BillingCycle`・`AppLanguage` などの列挙型の `value` と、`Currency` の `code`

`cloud_sync_enabled`（やめたクラウド同期）と `budget_notification_enabled`（通知の仕組みができるまで隠した予算通知）は、今は読み書きしません。使っていた人の端末に値が残っているので、別の意味で使い回しません。

`subscriptions.nextBillingDate` は、保存した時点の次回請求日です。日が過ぎると古くなるので、アプリは読まずに、開始日と周期から毎回計算します（`BillingSchedule`）。空にできない列なので、書き込みは続けます。

`test/support/legacy_database.dart` は、構成を変える前の版が作ったデータベースを再現します。古いデータを読めることを確かめるためのものなので、アプリの形が変わっても書き換えません。

## 画面を足すとき

1. データの形や計算が増えるなら `domain` に、保存が増えるなら `domain` に抽象、`data` に実装を足す
2. 新しい Repository は `AppDependencies` で組み立て、`app/app.dart` の `MultiProvider` に足す
3. `xxx_view_model.dart` を作り、`test/support/fake_repositories.dart` の偽物でテストする
4. `xxx_screen.dart` で `ChangeNotifierProvider` から ViewModel を作り、大きくなったら `widgets/` に分ける
5. 文言を日本語と英語の ARB に足す（「文言と言語」）
6. `flutter analyze`、`flutter test`、`./scripts/check-architecture.sh` を通す
