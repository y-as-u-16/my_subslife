#!/usr/bin/env bash
# 公開リポジトリに入れてはいけない値が混ざっていないか検査する。
# CI のログも公開されるため、見つけた値そのものは出力せず、場所だけを示す。
set -euo pipefail

cd "$(dirname "$0")/.."

violations=0

fail() {
  echo "::error file=$1,line=$2::$3"
  violations=$((violations + 1))
}

# git grep の終了コードは「一致なし」が 1、「検査自体の失敗」が 2 以上。
# 後者を合格と取り違えないよう区別する。
search() {
  local status=0
  git grep --untracked -InoE "$@" || status=$?
  [ "$status" -le 1 ] || { echo "検査を実行できませんでした（git grep: $status）" >&2; return "$status"; }
}

report() {
  local message=$1 hits=$2 file line
  while IFS=: read -r file line _; do
    [ -n "$file" ] || continue
    fail "$file" "$line" "$message"
  done <<< "$hits"
}

# Xcode は自動署名でプロジェクトを開くたびに Team ID を書き戻す。
hits=$(search '"?DEVELOPMENT_TEAM(\[[^]]*\])?"? *= *("[^"]+"|[^" ;][^;]*)|DevelopmentTeam *= *[^" ;][^;]*' \
  -- '*.pbxproj' '*.xcconfig')
report 'DEVELOPMENT_TEAM は空（""）に保ってください。Xcode が書き戻した場合は git checkout で戻せます' "$hits"

hits=$(search "(team_id|TEAM_ID|DEVELOPMENT_TEAM)[^A-Za-z0-9_]{1,6}[A-Z0-9]{10}([^A-Za-z0-9_]|\$)" \
  -- '*file' '*.rb' '*.yml' '*.yaml' '*.sh' '*.md' '*.plist')
report 'Team ID らしき値が直接書かれています。環境変数から読んでください' "$hits"

hits=$(search '<string>[A-Z0-9]{10}</string>' -- '*.plist')
report 'Team ID らしき値が plist に書かれています' "$hits"

hits=$(search 'BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{50,}|xox[baprs]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}')
report '鍵やトークンらしき値が含まれています' "$hits"

# grep も「一致なし」だけを許し、検査自体の失敗では止める。
filter() {
  grep -E "$@" || [ $? -eq 1 ]
}

# 画像名の「@2x.png」と SSH の「git@github.com」はメールアドレスと同じ形になる。
hits=$(search '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')
hits=$(filter -v '\.(png|jpe?g|svg|webp)$|:git@github\.com$|@users\.noreply\.github\.com$|@([a-z0-9-]+\.)*example\.(com|org|net)$' <<< "$hits")
report 'メールアドレスらしき値が含まれています' "$hits"

hits=$(search '^// +Created by ' -- '*.swift')
report 'Xcode が入れる作成者名のヘッダーが残っています。冒頭の // ブロックごと削除してください' "$hits"

all_files=$(git -c core.quotepath=off ls-files --cached --others --exclude-standard)
forbidden_files=$(filter '(^|/)(\.env(\.[^/]*)?|firebase_options\.dart|GoogleService-Info\.plist|google-services\.json|[^/]+\.(p8|p12|cer|mobileprovision|jks|keystore)|key\.properties)$' <<< "$all_files" \
  | filter -v '\.example$')
report '公開してはいけないファイルが git に入っています' "$(printf '%s' "$forbidden_files" | sed 's/$/:1:/')"

if [ "$violations" -gt 0 ]; then
  echo "機密情報の検査に失敗しました: 違反 $violations 件"
  exit 1
fi

echo "機密情報の検査に合格しました。"
