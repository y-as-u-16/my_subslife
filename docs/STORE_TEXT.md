# App Store の掲載文の直し方

掲載文は `frontend/ios/fastlane/metadata/ja/` のファイルが正。App Store Connect の画面では直さず、ファイルを直して登録する。画像は [SCREENSHOTS.md](SCREENSHOTS.md)。

## 1. ファイルを直す

| ファイル | 項目 | 上限 |
|---|---|---|
| `name.txt` | アプリ名 | 30 字 |
| `subtitle.txt` | サブタイトル | 30 字 |
| `description.txt` | 説明文 | 4000 字 |
| `release_notes.txt` | 新機能 | 4000 字 |
| `keywords.txt` | キーワード（カンマ区切り） | 100 字 |
| `privacy_url.txt` | プライバシーポリシーの URL | — |
| `support_url.txt` | サポートの URL | — |
| `marketing_url.txt` | マーケティングの URL | — |

`promotional_text.txt`（プロモーション文、170 字）は、置いたときだけ登録する。無ければ App Store Connect の今の値のまま変わらない。

URL のページは紹介サイトにある。変えるときは、先にページが開けることを確かめる。

掲載文だけの変更は、main にマージしても TestFlight へ配信されない。

## 2. App Store Connect に登録する

先に要るもの: `bundle install`（リポジトリ直下）、1Password の `op` コマンド、`frontend/ios/.env.fastlane`（作り方は [SCREENSHOTS.md](SCREENSHOTS.md) の 3）。

```bash
cd frontend/ios
op run --env-file=.env.fastlane -- bundle exec fastlane upload_text_only
```

公開前のバージョンの日本語の掲載文だけを、確認なしで置き換える。画像・ビルド・価格・年齢制限・公開方法には触れず、審査にも出さない。

次のときは、何も登録せずに止まる。

- 文字数が上限を超えている、必要なファイルが無い、ファイルが空
- App Store Connect に編集できるバージョンが無い（先に画面で作る）
- 下書きのバージョンが `frontend/pubspec.yaml` と違う
- 審査待ちなどで変更できない
- 鍵が渡っていない

## 入れてはいけないもの

審査用の連絡先（氏名・電話・メール）は公開リポジトリに置かない。App Store Connect の画面で直す。
