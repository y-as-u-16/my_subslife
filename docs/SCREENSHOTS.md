# App Store の掲載画像の作り方

撮る → 見出しを付ける（iPhone だけ）→ `main` に入れる → 登録する、の 4 段階。コマンドはどれもリポジトリ直下で実行する。

画像は `frontend/ios/fastlane/screenshots/` にあり、git に入れて公開している。

## 1. 画面を撮る

先に要るもの: Xcode、`fvm`、[Maestro](https://docs.maestro.dev)（アプリを自動で操作する道具）、`frontend/.env`（README の手順で作る）。

```bash
tools/appstore/capture.sh /tmp/subslife-shots/ja iphone ja
tools/appstore/capture.sh /tmp/subslife-shots/en-US iphone en-US
tools/appstore/capture.sh frontend/ios/fastlane/screenshots/ja/ipad ipad ja
tools/appstore/capture.sh frontend/ios/fastlane/screenshots/en-US/ipad ipad en-US
```

端末（`iphone`・`ipad`）と言語（`ja`・`en-US`）を選んで、1 組ずつ撮る。iPad は撮った画面をそのまま登録するため、登録用のフォルダに直接書き出す。途中で失敗すると前の画像と混ざるため、最後まで撮れてから先に進む。

`frontend/demo/main.dart` で架空のデータを入れたアプリを組み立て、専用のシミュレータ（iPhone 17 Pro Max か iPad Pro 13 インチ）を作って 5 画面を撮り、最後にシミュレータを消す。本物のデータ・広告は使わない。

- 写す画面と順番は `tools/appstore/capture.yaml` で決める
- 実在のサービスの名前やロゴは、架空のデータに入れない
- `flutter build` が `frontend/ios` を書き換えるため、終わったら自動で戻す。未コミットの変更があると始めない
- 撮ったあとに Xcode で直接ビルドするときは、先に `frontend` で `fvm flutter build ios --config-only --no-codesign` を実行する。`ios` の書き換えが残るので、終わったら自分の変更と混ざらないように戻す

## 2. 見出しを付ける（iPhone だけ）

```bash
swift tools/appstore/compose-screenshots.swift /tmp/subslife-shots/ja frontend/ios/fastlane/screenshots/ja ja
swift tools/appstore/compose-screenshots.swift /tmp/subslife-shots/en-US frontend/ios/fastlane/screenshots/en-US en-US
```

1320×2868（6.9 インチ）、透過なしの PNG ができる。見出しの文と色は `compose-screenshots.swift` の中にある。

## 3. `main` に入れる

**コミットする前に、できた画像を 1 枚ずつ目で確かめる。** リポジトリは公開なので、一度入れた画像は消しても履歴に残る。写ってよいのは `frontend/demo/main.dart` の架空のデータだけ。

確かめたら PR を作り、`main` に入れる。

## 4. App Store Connect に登録する

公開前のバージョンの、選んだ端末（iPhone は 6.9 インチ、iPad は 13 インチ）と言語の画像を全部消して置き換える。ほかの大きさの枠に古い画像があれば、App Store Connect の画面で消す。

次のときは、何も消さずに止まる。

- 登録する画像が 1 組でも無い、大きさの違う画像が混ざっている
- App Store Connect に編集できるバージョンが無い（先に作る。[STORE_TEXT.md](STORE_TEXT.md) の「新しいバージョンを作る」）
- 下書きのバージョンが `frontend/pubspec.yaml` と違う
- 審査待ちなどで変更できない
- App Store Connect に、登録する言語の欄が無い。英語の画像は、英語の掲載文を登録したあとに登録する（[STORE_TEXT.md](STORE_TEXT.md)）
- 鍵が渡っていない

いま登録できる状態かは、何も変えずに調べられる（[STORE_TEXT.md](STORE_TEXT.md) の「先に、登録できる状態かを確かめる」）。

登録の途中で止まると、画像が無い、または足りないまま残ることがある。消し始めたあとの失敗なら、記録に、入れ替えが済んだ組・途中の組・まだ変えていない組が出る。原因を直してから、同じ操作をもう一度行えば、途中の画像も消して入れ直せる。

- Apple の返事の文は、Team ID などが入ることがあるため、記録に出さない。鍵・契約・通信の失敗の意味は [STORE_TEXT.md](STORE_TEXT.md) の「途中で失敗したとき」と同じ
- 「断られたか、送る途中で失敗しました」は、時間をおいてやり直す。続くときは、App Store Connect の画面で、画像の大きさ・形式とバージョンの状態を見る
- 「時間内に終わりませんでした」「削除がまだ反映されていません」は、時間をおいてやり直す
- 「登録された画像がリポジトリと違います」は、ほかの人が画面で触っていないかを見てから、やり直す
- Apple が画像を受け付けないと、表示が進まないまま 20 分ほど待ってから失敗することがある。1 枚に 25 分を超えたら、そこで止まる
- GitHub の実行は 45 分で打ち切られる。打ち切られたときや、自分で取り消したときは、状態が記録に出ないことがある。その場合も、もう一度動かせば入れ直せる

### GitHub から登録する

Mac が無くても登録できる。日本語と英語の、iPhone と iPad の 4 組をまとめて置き換える。

1. リポジトリの「Actions」→「Store Listing」→「Run workflow」を開く
2. ブランチは `main` のまま、「行うこと」で「画像」を選んで実行する
3. 緑になったら、App Store Connect の画面で画像を確かめる

**確認の画面は出ず、押すとすぐに置き換わる。** `main` 以外を選ぶと何もしない。コマンドで動かすときは次のとおり。

```bash
gh workflow run store-listing.yml --ref main -f content=画像
```

### Mac から登録する

先に要るもの: `bundle install`（リポジトリ直下）、1Password の `op` コマンド。端末と言語を選べる。始める前に、消す枚数と新しい画像を示して確認を求める。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb iphone ja
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb iphone en-US
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb ipad ja
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb ipad en-US
```

4 組をまとめて登録するときは、`iphone ja` などの代わりに `all` と書く。最後に `--yes` を付けると、確認を求めずに置き換える。

初めてのときは、`frontend/ios/.env.fastlane` を作る（git には入らない）。書くのは 1Password の参照だけで、鍵そのものは書かない。

```
APP_STORE_CONNECT_KEY_ID="op://<保管庫>/<項目>/<キー ID の欄>"
APP_STORE_CONNECT_ISSUER_ID="op://<保管庫>/<項目>/<Issuer ID の欄>"
APP_STORE_CONNECT_API_KEY="op://<保管庫>/<項目>/<秘密鍵の欄>"
```

次は [STORE_SUBMISSION.md](STORE_SUBMISSION.md) で審査に出す。
