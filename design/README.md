# アプリアイコンと起動画面

`AppIcon.svg` が元データ。PNG は必ずここから書き出し、直接は描き直さない。追加のインストールは要らない（macOS の Swift と、プロジェクトの Flutter だけで動く）。

## 意図

緑の輪は 1 か月の予算、まんなかのオレンジの丸はコイン。以前のアイコン（黒地に緑の輪とコイン）の題材を引き継ぎ、影や立体感を外して平らな図形にした。輪の欠けた部分はホーム画面の予算のリングと同じ見せ方で、「まだ使える分」を表す。

| 色 | 使う場所 |
|---|---|
| `#1D5F42` | 地（アプリの主色） |
| `#164A34` | 輪の残り |
| `#8BE3B3` | 輪の使った分 |
| `#FFA032` | コイン |

色は `frontend/lib/core/theme/app_colors.dart` とそろえている。片方を変えたら、もう片方も合わせる。

## 作り直す手順

リポジトリ直下から実行する。

```bash
swift design/export-images.swift
```

```bash
(cd frontend && fvm dart run flutter_launcher_icons)
```

1 つ目が `frontend/assets/icon/` に 1024px の PNG を 2 枚書き出し（起動画面の画像も一緒に作る）、2 つ目がアイコンを iOS・Android・Web・macOS・Windows の各サイズに分ける。最後に、iOS の 1024px に透過が無いこと（`hasAlpha: no`）を確かめる。

```bash
sips -g pixelWidth -g pixelHeight -g hasAlpha "frontend/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"
```

## 守ること

| 決まり | 理由 |
|---|---|
| `AppIcon.svg` は正方形いっぱいに塗り、角を丸めない | 角丸は OS が付ける。自分で付けると縁に線が残る |
| 透過を入れない | App Store Connect に弾かれる |
| `AppIconForeground.svg` は `AppIcon.svg` から地を抜いただけにする | Android は地と絵柄を別々に受け取り、端末ごとの形に切り抜く。形を変えるときは両方そろえる |
| 見えかたは 120px 以下で判断する | ホーム画面の実寸。1024px では何でも良く見える |

## 起動画面（スプラッシュ）

`LaunchMark.svg`（ライト）と `LaunchMark-dark.svg`（ダーク）は、アイコンの輪とコインを、アプリの背景色の上で見えるように塗り替えたもの。形はアイコンと同じにする。

同じ絵を 3 か所で描いている。変えるときは全部そろえ、`design/export-images.swift` を流し直す。色のずれは `frontend/test/app/launch_colors_test.dart` が見つける。

| 場所 | 役割 |
|---|---|
| `frontend/ios/Runner/Assets.xcassets/LaunchMark.imageset`・`LaunchBackground.colorset` | iOS の起動画面。画像はスクリプトが書き出す |
| `frontend/android/app/src/main/res/` の `launch_mark.xml`・`launch_colors.xml` | Android の起動画面 |
| `frontend/lib/app/launch_mark.dart`・`launch_splash.dart` | アプリの最初の画面に重ねて、薄くして消す |

| 決めたこと | 理由 |
|---|---|
| 地をアイコンの緑ではなく、アプリの背景色にする | iOS の起動画面は色の数値を Display P3 として出すため、濃い緑だと鮮やかに変わり、切り替わりでちらつく |
| 起動に時間がかかったときは、見せる時間を足さない | 起動を遅くしないため |
| iOS のシミュレータで確かめるときは、新しい端末を作る | 起動画面の古い絵を覚えていて、入れ直しても残ることがある |
