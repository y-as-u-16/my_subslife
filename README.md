# SubsLife

完全無料のサブスクリプション管理と手入力家計簿アプリ

## 概要

SubsLifeは、サブスクリプションサービスの管理と日々の支出記録を一つのアプリで行える、完全無料のモバイルアプリケーションです。

### 主な機能

- **サブスクリプション管理**
  - 月額・年額サブスクリプションの登録・管理
  - 次回支払日の自動計算とリマインダー
  - カテゴリ別の支出分析

- **家計簿機能**
  - 手入力による支出記録
  - カテゴリ別の支出管理
  - カレンダー表示による支出履歴

- **予算管理**
  - 月次予算の設定
  - 予算に対する支出進捗の可視化
  - 予算オーバーアラート

- **分析・レポート**
  - カテゴリ別支出グラフ
  - 月次・年次の支出トレンド
  - 支出パターンの分析

## 技術スタック

### フロントエンド
- **Flutter** - クロスプラットフォームアプリ開発
- **Dart** - プログラミング言語
- **Provider** - 状態管理
- **SQLite** - ローカルデータベース
- **Firebase** - バックエンドサービス
  - Firestore - クラウドデータベース
  - Firebase Auth - 認証

### バックエンド
- Firebase Cloud Firestore

### その他
- **Google Mobile Ads** - 広告配信
- **Flutter Localizations** - 多言語対応

## プロジェクト構造

```
my_subslife/
├── frontend/           # Flutterアプリケーション
│   ├── lib/
│   │   ├── app/        # 起動・依存の組み立て・タブ
│   │   ├── core/       # 機能をまたぐ共通部品
│   │   ├── features/   # 機能ごとの画面・計算・保存
│   │   └── main.dart   # エントリーポイント
│   ├── test/           # テスト（lib と同じ構成）
│   ├── android/        # Android固有設定
│   ├── ios/           # iOS固有設定
│   └── web/           # Web固有設定
├── docs/               # ドキュメント
└── scripts/            # 構成の検査
```

層の分け方と依存のルールは [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) にあります。`./scripts/check-architecture.sh` で検査できます。

## セットアップ

### 必要な環境
- Flutter 3.8.0以上
- Dart 3.0以上
- Android Studio / Xcode（プラットフォーム固有の開発用）

### インストール手順

1. リポジトリのクローン
```bash
git clone https://github.com/your-username/my_subslife.git
cd my_subslife/frontend
```

2. 依存関係のインストール
```bash
flutter pub get
```

3. 環境変数の設定
```bash
echo "ADMOB_BANNER_AD_UNIT_ID=" > .env
# 広告を出すときは、= のあとに AdMob の広告ユニット ID を書く（空なら広告は出ない）
```

4. Firebase設定

このプロジェクトにはFirebase設定ファイルが含まれていません。自分のFirebaseプロジェクトを作成して設定してください。

#### 4.1 Firebaseプロジェクトの作成
1. [Firebase Console](https://console.firebase.google.com/)にアクセス
2. 新しいプロジェクトを作成
3. Android/iOSアプリを追加

#### 4.2 FlutterFire CLIを使用した設定（推奨）
```bash
# FlutterFire CLIのインストール
dart pub global activate flutterfire_cli

# Firebase設定の自動生成
flutterfire configure
```

これにより以下のファイルが自動生成されます：
- `frontend/lib/firebase_options.dart`
- `frontend/android/app/google-services.json`
- `frontend/ios/Runner/GoogleService-Info.plist`

#### 4.3 手動設定（代替方法）
テンプレートファイルを参考に、自分のFirebaseプロジェクトの情報で設定ファイルを作成してください：
- `firebase_options.dart.example` -> `firebase_options.dart`
- `google-services.json.example` -> `google-services.json`
- `GoogleService-Info.plist.example` -> `GoogleService-Info.plist`

5. アプリの起動
```bash
flutter run
```

## 開発ガイド

### 環境変数

以下の環境変数を`.env`ファイルに設定してください：

```env
ADMOB_BANNER_AD_UNIT_ID=your_admob_banner_ad_unit_id_here
```

### ビルド

#### Android
```bash
flutter build apk --release
```

#### iOS
```bash
flutter build ios --release
```

### テスト
```bash
flutter test
```

## 貢献方法

1. Forkしてください
2. feature branchを作成してください (`git checkout -b feature/AmazingFeature`)
3. 変更をcommitしてください (`git commit -m 'Add some AmazingFeature'`)
4. branchにpushしてください (`git push origin feature/AmazingFeature`)
5. Pull Requestを作成してください

## ライセンス

このプロジェクトは私用・学習目的で作成されています。

## 作者

[@egiyasuyuki](https://github.com/egiyasuyuki)

## 謝辞

- Flutter チーム
- Firebase チーム
- オープンソースコミュニティの皆様