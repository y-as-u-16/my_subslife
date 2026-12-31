# App Store の掲載文の直し方

掲載文は `frontend/ios/fastlane/metadata/` の `ja/`（日本語）と `en-US/`（英語）のファイルが正。App Store Connect の画面では直さず、ファイルを直して登録する。画像は [SCREENSHOTS.md](SCREENSHOTS.md)。

## 1. ファイルを直す

片方の言語を直したら、もう片方も同じ内容になっているかを確かめる。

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

URL のページは紹介サイトにある。変えるときは、先にページが開けることを確かめる。プライバシーポリシーは言語ごとにページが違い、サポートは共通。

## 2. App Store Connect に登録する

公開前のバージョンの日本語と英語の掲載文だけを、確認なしで置き換える。App Store Connect に英語の欄がまだ無ければ、先に作る。画像・ビルド・価格・年齢制限・公開方法には触れず、審査にも出さない。

次のときは、何も登録せずに止まる。

- どちらかの言語で、文字数が上限を超えている、必要なファイルが無い、ファイルが空
- App Store Connect に編集できるバージョンが無い（先に画面で作る）
- 下書きのバージョンが `frontend/pubspec.yaml` と違う
- 審査待ちなどで変更できない
- 鍵が渡っていない

英語の欄を初めて作るときに、アプリ名がほかのアプリと重なっていると、そこで止まる。`en-US/name.txt` を変えてやり直す。

### 先に、登録できる状態かを確かめる

何も変えずに、App Store Connect につながるかと、いま登録できるかだけを調べられる。

1. リポジトリの「Actions」→「Store Listing」→「Run workflow」を開く
2. ブランチは `main` のまま、「行うこと」が「確認だけ」になっているのを確かめて実行する
3. 終わったら、実行の記録の「選んだ内容を実行」を開いて読む

```bash
gh workflow run store-listing.yml --ref main -f content=確認だけ
```

出るのは、公開中と進行中のバージョンの番号と状態、掲載文と画像をいま登録できるか、できないときの理由。

- **審査中などで登録できないときも、緑で終わる。** 緑は「つながって調べ終わった」の意味なので、登録できるかは記録を読む
- 鍵が無い・間違っている、アプリが見つからない、Apple 側の不具合で読み取れないときは、赤で終わる
- 鍵に書き込みの権限があるかは調べない。登録するまで分からない

Mac からは、リポジトリ直下で次のコマンドを使う。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/store_status.rb
```

### GitHub から登録する

Mac が無くても登録できる。登録されるのは `main` の文なので、先に PR で `main` に入れておく。

1. リポジトリの「Actions」→「Store Listing」→「Run workflow」を開く
2. ブランチは `main` のまま、「行うこと」で「掲載文」を選んで実行する
3. 緑になれば、登録後の内容がファイルと同じことまで確かめ終わっている

**確認の画面は出ず、押すとすぐに置き換わる。** `main` 以外を選ぶと何もしない。コマンドで動かすときは次のとおり。

```bash
gh workflow run store-listing.yml --ref main -f content=掲載文
```

### Mac から登録する

先に要るもの: `bundle install`（リポジトリ直下）、1Password の `op` コマンド、`frontend/ios/.env.fastlane`（作り方は [SCREENSHOTS.md](SCREENSHOTS.md) の「Mac から登録する」）。

```bash
cd frontend/ios
op run --env-file=.env.fastlane -- bundle exec fastlane upload_text_only
```

## 入れてはいけないもの

審査用の連絡先（氏名・電話・メール）は公開リポジトリに置かない。App Store Connect の画面で直す。
