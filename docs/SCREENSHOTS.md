# App Store の掲載画像の作り方

撮る → 見出しを付ける → 登録する、の 3 段階。コマンドはどれもリポジトリ直下で実行する。画像は git に入れない。

## 1. 画面を撮る

[Maestro](https://docs.maestro.dev)（アプリを自動で操作する道具）が要る。

```bash
tools/appstore/capture.sh /tmp/subslife-shots
```

`frontend/demo/main.dart` で架空のデータを入れたアプリを組み立て、専用のシミュレータ（iPhone 17 Pro Max）を作って 5 画面を撮り、最後にシミュレータを消す。本物のデータ・Firebase・広告は使わない。

- 写す画面と順番は `tools/appstore/capture.yaml` で決める
- 実在のサービスの名前やロゴは、架空のデータに入れない
- `flutter build` が `frontend/ios` を書き換えるため、終わったら自動で戻す。未コミットの変更があると始めない

## 2. 見出しを付ける

```bash
swift tools/appstore/compose-screenshots.swift /tmp/subslife-shots frontend/ios/fastlane/screenshots/ja
```

1320×2868（6.9 インチ）、透過なしの PNG ができる。見出しの文と色は `compose-screenshots.swift` の中にある。

## 3. App Store Connect に登録する

**必ず、できた画像を目で確かめてから実行する。** 公開前のバージョンの iPhone の画像を全部消して置き換える。始める前に、消す枚数と新しい画像を示して確認を求める。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/sync_screenshots.rb
```

`.env.fastlane` には 1Password の参照（`op://`）だけを書き、鍵そのものは書かない。

## 注意

- 今のアプリは iPad にも対応しているため、App Store は 13 インチの iPad の画像も求める。この手順で作るのは iPhone の画像だけ
- 合計や「あと◯日」の表示に既知の不具合（#16）があり、架空のデータはそれが出ない組み合わせにしている。直ったら年額のサブスクも入れてよい
