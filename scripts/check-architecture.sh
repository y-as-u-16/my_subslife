#!/usr/bin/env bash
#
# docs/ARCHITECTURE.md の番号付きルールを機械的に検査する。違反があれば終了コード 1。
#
# 使い方: ./scripts/check-architecture.sh

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../frontend" || exit 1

LIB=lib
SELF='package:subslife'
MAX_LINES=800
STORAGE="package:(sqflite|sqflite_[a-z_]+|shared_preferences|cloud_firestore|firebase_[a-z_]+)/"
violations=0

if [ ! -d "$LIB/features" ]; then
  echo "検査する $LIB/features が見つかりません"
  exit 1
fi

fail() {
  echo "$1: $2"
  violations=$((violations + 1))
}

# 標準入力の「ファイル:行:本文」を 1 件ずつ違反として報告する。
report() {
  local message=$1 file line text
  while IFS=: read -r file line text; do
    fail "frontend/$file:$line" "$message"
    echo "    $text"
  done
}

dart_files() {
  find "$LIB" -name '*.dart' -path "$1" ! -name 'firebase_options.dart'
}

# $1 に合うパスのファイルから、import・export・part の行を取り出す。
directives() {
  dart_files "$1" | sort | while read -r file; do
    grep -nHE "^(import|export|part) " "$file" | tr '"' "'"
  done
}

code() {
  dart_files "$1" | sort | while read -r file; do
    grep -nHE "$2" "$file" | grep -vE '^[^:]+:[0-9]+: *//'
  done
}

# ルール 1: domain は純粋な Dart。使ってよいものだけを並べる。
while read -r hit; do
  report "domain が使えるのは dart: と core/repository・core/time・domain だけです（ルール 1）" <<<"$hit"
done < <(directives '*/features/*/domain/*' |
  grep -vE "'dart:(async|collection|convert|core|math)'" |
  grep -vE "'$SELF/core/(repository|time)/" |
  grep -vE "'$SELF/features/[a-z_]+/domain/")

# ルール 2: presentation は data と保存先を知らない。
while read -r hit; do
  report "presentation は domain の抽象クラスだけを見ます（ルール 2）" <<<"$hit"
done < <(directives '*/features/*/presentation/*' |
  grep -E "/data/|$SELF/core/(database|firebase)/|$STORAGE")

# ルール 3: ViewModel は画面の部品を知らない。使ってよいものだけを並べる。
while read -r hit; do
  report "ViewModel が使えるのは core/presentation・core/repository・core/time・domain だけです（ルール 3）" <<<"$hit"
done < <(directives '*_view_model.dart' |
  grep -vE "'dart:(async|collection|convert|core|math)'" |
  grep -vE "'$SELF/core/(presentation|repository|time)/" |
  grep -vE "'$SELF/features/[a-z_]+/domain/" |
  grep -vE "calendar_view_model\.dart:.*/calendar_event\.dart'")

# ルール 4: 画面は Repository を直接呼ばず、ViewModel に渡すだけにする。
while read -r hit; do
  report "Repository を使うのは ViewModel です（ルール 4）" <<<"$hit"
done < <(directives '*/features/*/presentation/*' |
  grep -vE '^[^:]+_view_model\.dart:' |
  grep -E '_repository\.dart')

# ルール 5: data は画面を知らず、ほかの機能の data も使わない。
while read -r hit; do
  report "data は presentation を参照できません（ルール 5）" <<<"$hit"
done < <(directives '*/features/*/data/*' | grep -E "/presentation/|package:flutter/(material|widgets|cupertino)")

for feature_dir in "$LIB"/features/*/; do
  feature=$(basename "$feature_dir")
  allowed=$feature
  # クラウド同期は、端末にあるサブスクと支出をまとめて送るのが役目なので例外。
  [ "$feature" = settings ] && allowed="settings|subscription|expense"
  while read -r hit; do
    report "ほかの機能の data は使えません。domain を通してください（ルール 5）" <<<"$hit"
  done < <(directives "*/features/$feature/*" |
    grep -E "$SELF/features/[a-z_]+/data/" |
    grep -vE "$SELF/features/($allowed)/data/")
done

# ルール 6: core は機能を知らず、機能は app を知らない。保存先に触れる core は 2 つだけ。
while read -r hit; do
  report "core は features と app を参照できません（ルール 6）" <<<"$hit"
done < <(directives "$LIB/core/*" | grep -E "$SELF/(features|app)/|$SELF/main\.dart")
while read -r hit; do
  report "features は app を参照できません（ルール 6）" <<<"$hit"
done < <(directives "$LIB/features/*" | grep -E "$SELF/app/|$SELF/main\.dart")
while read -r hit; do
  report "core で保存先に触れるのは database と firebase だけです（ルール 6）" <<<"$hit"
done < <(directives "$LIB/core/*" |
  grep -vE "^$LIB/core/(database|firebase)/" |
  grep -E "$SELF/core/(database|firebase)/|$STORAGE")

# ルール 7: 共有するものは app で組み立てて渡す。
while read -r hit; do
  report "シングルトンにせず、app/app_dependencies.dart で組み立てて渡してください（ルール 7）" <<<"$hit"
done < <(code "$LIB/*" 'static .*(_?instance\b|\b[A-Z][A-Za-z]*\._\()|static (late )?[A-Z][A-Za-z<>]*\? |Firebase[A-Za-z]*\.instance' |
  grep -v "^$LIB/main\.dart:")

# ルール 8: 現在時刻は Clock で受け取る。
while read -r hit; do
  report "現在時刻は Clock で受け取ってください（ルール 8）" <<<"$hit"
done < <(code "$LIB/*" 'DateTime\.(now|timestamp)\b' |
  grep -v "^$LIB/app/app_dependencies\.dart:")

# ルール 9: import は package: で書く。相対パスだと、上の検査をすり抜ける。
while read -r hit; do
  report "import は package:subslife/ から書いてください（ルール 9）" <<<"$hit"
done < <(directives "$LIB/*" | grep -vE "['\"](dart|package):")

# ルール 10: 決まった置き場所だけを使い、1 ファイルは 800 行まで。
# 決まった場所の外に置くと、層ごとの検査（ルール 1〜5）をすり抜ける。
while read -r file; do
  fail "frontend/$file" "app・core・features/<機能>/{domain,data,presentation} のどこかに置いてください（ルール 10）"
done < <(dart_files "$LIB/*" |
  grep -vE "^$LIB/(main\.dart$|app/|core/[a-z_]+/|features/[a-z_]+/(domain|data|presentation)/)")
while read -r folder; do
  fail "frontend/$folder" "機能別のフォルダに置いてください（ルール 10）"
done < <(find "$LIB" -type d | grep -E "/(screens|providers|services|models|constants)$|^$LIB/widgets$")
while read -r file; do
  lines=$(wc -l <"$file" | tr -d ' ')
  [ "$lines" -gt "$MAX_LINES" ] && fail "frontend/$file" "$lines 行あります。$MAX_LINES 行までに分けてください（ルール 10）"
done < <(dart_files "$LIB/*")

if [ "$violations" -gt 0 ]; then
  echo
  echo "構成の検査に失敗しました: 違反 $violations 件。docs/ARCHITECTURE.md を見てください。"
  exit 1
fi

echo "構成の検査に合格しました。"
