# App Store の審査に出す手順

新しいバージョンの作成と掲載文は [STORE_TEXT.md](STORE_TEXT.md)、画像は [SCREENSHOTS.md](SCREENSHOTS.md)。ここでは、そのあとの年齢制限・プライバシーの申告・審査への申請を扱う。

コマンドはリポジトリ直下で実行する。先に要るものは [SCREENSHOTS.md](SCREENSHOTS.md) の「Mac から登録する」と同じ。

審査への申請と価格の変更は、GitHub Actions からは行わない。申請したあとの状態は、「Store Listing」の「確認だけ」で見られる（[STORE_TEXT.md](STORE_TEXT.md)）。

## 1. 年齢制限

回答は `frontend/ios/fastlane/metadata/age_rating.json` が正。`true` / `false` は「はい / いいえ」、`"NONE"` は「なし」。アプリの機能を変えたら、先に回答を見直す。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/age_rating.rb
```

ファイルと違う項目を表示するだけで、何も変えない。登録するときは、最後に `--apply` を付ける。

Apple が質問を増やすと「ファイルに回答が無い質問があります」と出て止まる。App Store Connect の画面で質問の意味を確かめ、ファイルに回答を足す。

## 2. 「アプリのプライバシー」の申告

App Store Connect API の鍵では変えられない（[fastlane の説明](https://docs.fastlane.tools/uploading-app-privacy-details/)）ため、画面（アプリのプライバシー →「データタイプ」の編集）で直す。**種類ごとに「公開」を押した時点で、公開中のバージョンの表示も変わる。**

今の申告（2026-12-27 に公開）。集めるのは広告と同意の SDK（AdMob・UMP）だけで、アプリに入力した記録は端末の外に出ない。

| データタイプ | 個人情報との関連付け | トラッキング | 「アプリの機能」の目的 |
|---|---|---|---|
| おおよその場所 | あり | いいえ | あり |
| デバイスID | あり | はい | なし |
| 製品の操作 | あり | いいえ | あり |
| 広告データ | あり | いいえ | なし |
| クラッシュデータ | なし | いいえ | なし |
| パフォーマンスデータ | なし | いいえ | あり |
| その他の診断データ | なし | いいえ | なし |

目的には、どれも「サードパーティ広告」と「アナリティクス」が入る。

- デバイスID のトラッキングが「はい」なのは、追跡を許可した人の広告識別子（IDFA）を使うため（[ADS.md](ADS.md)）
- 「アプリの機能」があるのは、同意を確かめる Google の UMP がこの目的で集めるため

広告のほかに、参考の為替レートを Frankfurter から取る。送るのは通貨の名前だけで、利用者の金額やサブスク名は送らない。ただし、通信なので IP アドレスは相手に伝わる。

広告の SDK を更新したとき、解析・ログイン・外部への送信を足したときは、次の 3 つが合っているかを見直す。

- この申告
- 紹介サイトのプライバシーポリシー
- SDK の `PrivacyInfo.xcprivacy`（`frontend/ios/Pods/Google-Mobile-Ads-SDK/` の中）。同意の SDK は `GoogleUserMessagingPlatform/` の中

## 3. 審査に申請する

申請するビルドは、先に TestFlight へ手動で配信しておく（やり方は [AGENTS.md](../AGENTS.md) の「CI と配信」）。

追跡の許可の確認は、記録が 1 件以上あるときにホームで出る。起動しただけでは出ないので、審査で「見つからない」とされないよう、App Store Connect の「App Review に関する情報」のメモに次を書いておく。

> The App Tracking Transparency request appears on the Home tab after at least one subscription or expense has been added. To see it: open the Expenses tab, add any expense, then return to the Home tab.

まず、申請する内容を表示する。何も変えない。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/submit_for_review.rb
```

バージョン・選択中のビルド・公開方法と、申請を止める問題が出る。公開方法が「承認されたら自動で公開」のときは、承認された時点で App Store に出る。変えるときは App Store Connect の画面で直す。

内容を確かめたら、バージョンとビルドを書いて申請する。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/submit_for_review.rb --submit "<版> (<ビルド>)"
```

書いたビルドが選ばれていなければ、選び直してから申請する。次のときは申請しない。

- 書いたバージョンが下書きと違う、`frontend/pubspec.yaml` と下書きのバージョンが違う
- ビルドが無い・処理中・期限切れ・暗号化の申告が済んでいない
- 審査待ちなどで変更できない、公開方法が読み取れない
- 年齢制限に未回答の質問がある、ファイルの回答と違う
- すでに審査に出ているものがある、審査用の下書きに先に入っているものがある

掲載文・画像・プライバシーの申告が正しいかは調べないので、先に自分で確かめる。途中で止まったときや、却下されたあとの出し直しは、App Store Connect の画面で状態を確かめてから進める。

## テスト

App Store Connect につながずに、止まる条件を確かめる。

```bash
for t in tools/appstore/test/*_test.rb; do bundle exec ruby "$t" || break; done
```
