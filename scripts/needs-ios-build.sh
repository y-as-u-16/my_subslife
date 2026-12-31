#!/usr/bin/env bash
# 比較元のコミットから HEAD までに、iOS のビルドに関わる変更があるかを true / false で出力する。
# 使い方: ./scripts/needs-ios-build.sh <比較元のコミット>
set -euo pipefail

cd "$(dirname "$0")/.."

base=${1:-}

# Gemfile・Gemfile.lock・.ruby-version は、pod install に使う CocoaPods と Ruby の版を決める。
targets=(
  frontend/ios
  ':(exclude)frontend/ios/fastlane/metadata'
  ':(exclude)frontend/ios/fastlane/screenshots'
  frontend/pubspec.yaml
  frontend/pubspec.lock
  frontend/.fvmrc
  frontend/l10n.yaml
  Gemfile
  Gemfile.lock
  .ruby-version
  .github/workflows/ci.yml
  scripts/needs-ios-build.sh
)

# 終了コードは「変更なし」が 0、「変更あり」が 1、「比較の失敗」がそれ以外。
status=0
git diff --quiet "$base" HEAD -- "${targets[@]}" || status=$?

case "$status" in
  0) echo false ;;
  1) echo true ;;
  *)
    echo "変更を比べられないため、ビルドする側に倒します（git diff: $status）" >&2
    echo true
    ;;
esac
