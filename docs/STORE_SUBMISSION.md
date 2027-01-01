# App Store の審査に出す手順

新しいバージョンの作成と掲載文は [STORE_TEXT.md](STORE_TEXT.md)、画像は [SCREENSHOTS.md](SCREENSHOTS.md)。ここでは、そのあとの年齢制限・プライバシーの申告・ビルドの選択・審査への申請を扱う。

コマンドはリポジトリ直下で実行する。先に要るものは [SCREENSHOTS.md](SCREENSHOTS.md) の「Mac から登録する」と同じ。

**審査への申請は、承認されると自動で公開される。エージェントが動かすときは、版とビルドを示して、毎回、利用者の OK をもらってからにする。** 申請の取り下げと価格の変更は、GitHub Actions からは行わない。申請したあとの状態は、「Store Listing」の「確認だけ」で見られる（[STORE_TEXT.md](STORE_TEXT.md)）。

## 1. 年齢制限

回答は `frontend/ios/fastlane/metadata/age_rating.json` が正。`true` / `false` は「はい / いいえ」、`"NONE"` は「なし」。アプリの機能を変えたら、先に回答を見直す。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/age_rating.rb
```

ファイルと違う項目を表示するだけで、何も変えない。登録するときは、最後に `--apply` を付ける。Mac が無いときは、App Store Connect の画面で、回答をファイルと同じにする。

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

## 3. ビルドを選ぶ

申請するビルドは、先に TestFlight へ手動で配信しておく（やり方は [AGENTS.md](../AGENTS.md) の「CI と配信」）。

ビルドの番号は、App Store Connect の「TestFlight」で、その版の一覧を見て確かめる。配信のときに番号を付け直すので、`pubspec.yaml` の `+` の後ろとは違う。「CD」が緑になっても、Apple の処理が終わるまでは選べない。「使えません」と出たら、TestFlight の画面で処理中でないかを見て、終わってからやり直す。

1. リポジトリの「Actions」→「Store Listing」→「Run workflow」を開く
2. ブランチは `main` のまま、「行うこと」で「ビルドの差し替え」を選び、ビルドの番号の欄に数字だけ（例: `20`）を入れて実行する
3. 緑になれば、読み直して、そのビルドが選ばれていることまで確かめ終わっている。記録の「差し替えたあとのビルド」に、次の申請で書く `1.3.0 (20)` の形で出る（すでに選ばれていたときは「いまのビルド」）

**確認の画面は出ず、押すとすぐに差し替わる。** 審査には出さない。コマンドで動かすときは次のとおり。

```bash
gh workflow run store-listing.yml --ref main -f content=ビルドの差し替え -f build=<ビルド>
```

次のときは、何も変えずに赤で終わる。同じビルドがすでに選ばれているときは、何も変えずに緑で終わる。

- 番号が空、または数字でない
- 編集できるバージョンが無い、下書きのバージョンが `frontend/pubspec.yaml` と違う
- その番号のビルドが無い・処理中・期限切れ・版が違う・暗号化の申告が済んでいない
- 鍵が渡っていない

「差し替わっている場合もあります」「差し替えましたが」「差し替えを送りましたが」と出て赤で終わったときは、「確認だけ」で「選択中のビルド」を見る。違っていれば、もう一度「ビルドの差し替え」を動かす。

Mac からは、リポジトリ直下で次のコマンドを使う。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/select_build.rb <ビルド>
```

## 4. 審査に申請する

掲載文・画像・プライバシーの申告が正しいかは、どの方法でも調べないので、先に自分で確かめる。

追跡の許可の確認は、記録が 1 件以上あるときにホームで出る。起動しただけでは出ないので、審査で「見つからない」とされないよう、App Store Connect の「App Review に関する情報」のメモに次を書いておく。

> The App Tracking Transparency request appears on the Home tab after at least one subscription or expense has been added. To see it: open the Expenses tab, add any expense, then return to the Home tab.

次のときは申請しない。

- 書いたバージョンが下書きと違う、`frontend/pubspec.yaml` と下書きのバージョンが違う
- ビルドが無い・処理中・期限切れ・版が違う・暗号化の申告が済んでいない
- 審査待ちなどで変更できない、公開方法が読み取れない
- 年齢制限に未回答の質問がある、ファイルの回答と違う
- すでに審査に出ているものがある、審査用の下書きに先に入っているものがある

公開方法が「承認されたら自動で公開」のときは、承認された時点で App Store に出る。「バージョンを作る」で作ると、いつもこれになる。変えるときは App Store Connect の画面で直す。

### GitHub から申請する

**押すとすぐに申請される。動かす前に、毎回、利用者の OK をもらう。**

1. 「Store Listing」を「確認だけ」で動かし、「選択中のビルド」と「公開方法」を見る
2. もう一度「Run workflow」を開き、ブランチは `main` のまま、「行うこと」で「審査に提出」を選ぶ。版とビルドの欄に、申請するものを `1.3.0 (20)` の形で入れて実行する
3. 緑になれば、審査待ちになったことまで確かめ終わっている

```bash
gh workflow run store-listing.yml --ref main -f content=審査に提出 -f submission="<版> (<ビルド>)"
```

書いた版とビルドが、下書きの版と、**すでに選ばれているビルド**の両方に合うときだけ申請する。ビルドや掲載文は変えない。上の条件に加えて、別のビルドが選ばれているときも申請せずに止まる。

「ビルドの差し替え」と「審査に提出」は、終わった実行の「Re-run」では動かない。前回の入力のまま、確認なしで動くのを防ぐため。やり直すときは「Run workflow」から入れ直す。

### Mac から申請する

まず、申請する内容を表示する。何も変えない。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/submit_for_review.rb
```

バージョン・選択中のビルド・公開方法と、申請を止める問題が出る。

内容を確かめたら、バージョンとビルドを書いて申請する。

```bash
op run --env-file=frontend/ios/.env.fastlane -- bundle exec ruby tools/appstore/submit_for_review.rb --submit "<版> (<ビルド>)"
```

Mac から `--submit` で申請するときだけ、書いたビルドが選ばれていなければ、選び直してから申請する。

### 途中で失敗したとき

Apple の返事の文には Team ID などが入ることがあるため、記録には出さない。先に「確認だけ」で、進行中のバージョンの状態を見る。

| 状態 | 意味 | 次にすること |
|---|---|---|
| 申請の準備中（`PREPARE_FOR_SUBMISSION`）、自分で審査を取り下げた（`DEVELOPER_REJECTED`） | 申請していない | 原因を直して、もう一度申請する。足りない項目は、App Store Connect の画面で「審査用に追加」を押すと出る |
| 審査用の下書きに入っている（`READY_FOR_REVIEW`） | 下書きに入れただけで、申請していない | 「選択中のビルド」が申請したい番号なら、App Store Connect の画面で申請する。違うときは下書きから外す。外してもう一度ここから申請しても「先に入っているものがあります」と出るときは、画面から申請する |
| 審査待ち・審査中（`WAITING_FOR_REVIEW`・`IN_REVIEW`） | 申請できている | 何もしない |

却下されたあとの出し直しは、App Store Connect の画面から進める。

## テスト

App Store Connect につながずに、止まる条件を確かめる。

```bash
for t in tools/appstore/test/*_test.rb; do bundle exec ruby "$t" || break; done
```
