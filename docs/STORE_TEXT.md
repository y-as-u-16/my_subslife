# App Store のバージョンの作り方と掲載文の直し方

掲載文は `frontend/ios/fastlane/metadata/` の `ja/`（日本語）と `en-US/`（英語）のファイルが正。App Store Connect の画面では直さず、ファイルを直して登録する。画像は [SCREENSHOTS.md](SCREENSHOTS.md)。

新しい版を出すときは、「バージョンを作る」→「掲載文」→（画像を変えるなら）「画像」の順に進める。そのあとのビルドの選択と審査への提出は [STORE_SUBMISSION.md](STORE_SUBMISSION.md)。公開が終わった直後は、登録先になる公開前のバージョンが無い。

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

## 2. 新しいバージョンを作る

App Store Connect に公開前のバージョンが無いときだけ行う。あるかどうかは、3 の「確認だけ」で調べられる。`pubspec.yaml` と同じ番号のものがあれば 3 に進み、違う番号のものがあれば、状態を見て決める。申請の準備中なら、App Store Connect の画面で番号を直してから 3 に進む。審査待ち・審査中・公開待ちなら、その版の公開が終わるまで待つ。

先に、`frontend/pubspec.yaml` の版を新しい番号に上げて `main` に入れておく。

1. リポジトリの「Actions」→「Store Listing」→「Run workflow」を開く
2. ブランチは `main` のまま、「行うこと」で「バージョンを作る」を選び、番号の欄に `pubspec.yaml` と同じ番号（例: `1.3.0`。`+` から後ろは入れない）を入れて実行する
3. 緑になれば、作ったあとに読み直して、番号・状態・公開方法が合っていることまで確かめ終わっている

**確認の画面は出ず、押すとすぐに作られる。** `main` 以外を選ぶと何もしない。コマンドで動かすときは次のとおり。

```bash
gh workflow run store-listing.yml --ref main -f content=バージョンを作る -f version=<版>
```

公開方法は「承認されたら自動で公開」になる。ビルドの選択と審査への提出はしない。

次のときは、何も作らずに止まる。すでにあるバージョンの番号を書き換えることもない。

- 番号が空、または `1.2.3` の形でない
- 番号が `frontend/pubspec.yaml` の版と違う
- 番号が公開中のバージョン以下、または公開中のバージョンを読み取れない
- 公開前のバージョンがすでにある（申請の準備中・却下・審査待ち・審査中・公開待ちなど）
- 鍵が渡っていない

「作られている場合もあります」「バージョンは作りましたが」と出て赤で終わったときは、できていることがある。やり直す前に「確認だけ」で状態を見る。

Mac からは、リポジトリ直下で次のコマンドを使う。先に要るものは、下の「Mac から登録する」と同じ。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/create_version.rb <版>
```

### 作った直後の掲載文と画像

Apple の説明では、前のバージョンの掲載情報が新しいバージョンに引き継がれる（[Create a new version](https://developer.apple.com/help/app-store-connect/update-your-app/create-a-new-version/)）。「新機能」は 2 つ目以降のバージョンで必須（[Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)）。

次は推測で、まだ確かめていない。

- 画像も引き継がれる。変えないなら登録は要らないはずだが、App Store Connect の画面で入っているかを見る
- 「新機能」は空になる。前の文が残っていても、3 で掲載文を登録すれば `release_notes.txt` の文になる

## 3. App Store Connect に登録する

公開前のバージョンの日本語と英語の掲載文だけを、確認なしで置き換える。App Store Connect に英語の欄がまだ無ければ、先に作る。画像・ビルド・価格・年齢制限・公開方法には触れず、審査にも出さない。

次のときは、何も登録せずに止まる。

- どちらかの言語で、文字数が上限を超えている、必要なファイルが無い、ファイルが空
- App Store Connect に編集できるバージョンが無い（先に 2 で作る）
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

出るのは、公開中と進行中のバージョンの番号と状態、進行中のバージョンに選ばれているビルドと公開方法、掲載文と画像をいま登録できるか、できないときの理由。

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

### 途中で失敗したとき

Apple の返事の文には Team ID などが入ることがあるため、記録には出さない。代わりに、失敗の種類と、どこまで変わったかが出る。原因を直してから、もう一度「掲載文」を動かせば、最初からすべて登録し直す。途中まで変わっていても、そのままやり直してよい。

| 出る文 | 次にすること |
|---|---|
| 鍵が受け付けられませんでした | キー ID・Issuer ID・秘密鍵の組み合わせと、鍵が無効になっていないかを確かめる |
| 鍵に、読み取る（書き込む）権限がありません | App Store Connect の画面で、鍵の役割を確かめる |
| 契約に、同意が要るものがあります | App Store Connect の画面で、契約に同意する |
| アプリ名が、ほかのアプリと重なっている場合があります | 書かれた言語の `name.txt` を変える |
| 断られたファイル | 書かれたファイルの内容を直す |
| 文の内容と、バージョンの状態を確かめてください | App Store Connect の画面で、バージョンが編集できる状態かを見る。編集できるなら、下の方法で断られた理由を調べる |
| 通信できませんでした、読み取れませんでした、`InternalServerError` など | 時間をおいてやり直す |
| 登録後の内容がファイルと違います | もう一度動かす。続くときは、App Store Connect の画面で書かれた項目を見る |
| 途中で止められました | 実行が取り消されている。もう一度動かす |

それでも分からないときは、App Store Connect の画面で同じ内容を入れて保存すると、断られた理由が画面に出る。分かったら、画面ではなくファイルを直して登録する。

## 入れてはいけないもの

審査用の連絡先（氏名・電話・メール）は公開リポジトリに置かない。App Store Connect の画面で直す。
