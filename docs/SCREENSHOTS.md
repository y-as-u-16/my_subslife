# App Store の掲載画像の作り方

撮る → 見出しを付ける（iPhone だけ）→ 登録する、の 3 段階。コマンドはどれもリポジトリ直下で実行する。画像は git に入れない。

## 1. 画面を撮る

先に要るもの: Xcode、`fvm`、[Maestro](https://docs.maestro.dev)（アプリを自動で操作する道具）、`frontend/.env`（README の手順で作る）。

```bash
tools/appstore/capture.sh /tmp/subslife-shots/ja iphone ja
tools/appstore/capture.sh /tmp/subslife-shots/en-US iphone en-US
tools/appstore/capture.sh frontend/ios/fastlane/screenshots/ja/ipad ipad ja
tools/appstore/capture.sh frontend/ios/fastlane/screenshots/en-US/ipad ipad en-US
```

端末（`iphone`・`ipad`）と言語（`ja`・`en-US`）を選んで、1 組ずつ撮る。iPad は撮った画面をそのまま登録するため、登録用のフォルダに直接書き出す。途中で失敗すると前の画像と混ざるため、最後まで撮れてから登録する。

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

## 3. App Store Connect に登録する

先に要るもの: `bundle install`（リポジトリ直下）、1Password の `op` コマンド。

**必ず、できた画像を目で確かめてから実行する。** 公開前のバージョンの、選んだ端末（iPhone は 6.9 インチ、iPad は 13 インチ）と言語の画像を全部消して置き換える。ほかの大きさの枠に古い画像があれば、App Store Connect の画面で消す。始める前に、消す枚数と新しい画像を示して確認を求める。大きさの違う画像が混ざっているときや、下書きのバージョンが `frontend/pubspec.yaml` と違うとき、審査待ちなどで変更できないときは、何も消さずに止まる。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb iphone ja
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb iphone en-US
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb ipad ja
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb ipad en-US
```

英語の画像は、英語の掲載文を登録したあとに登録する（[STORE_TEXT.md](STORE_TEXT.md)）。英語の欄が無いと止まる。

初めてのときは、`frontend/ios/.env.fastlane` を作る（git には入らない）。書くのは 1Password の参照だけで、鍵そのものは書かない。

```
APP_STORE_CONNECT_KEY_ID="op://<保管庫>/<項目>/<キー ID の欄>"
APP_STORE_CONNECT_ISSUER_ID="op://<保管庫>/<項目>/<Issuer ID の欄>"
APP_STORE_CONNECT_API_KEY="op://<保管庫>/<項目>/<秘密鍵の欄>"
```

次は [STORE_SUBMISSION.md](STORE_SUBMISSION.md) で審査に出す。
