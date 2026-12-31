#!/usr/bin/env bash
#
# 架空のデータを入れたアプリを新しいシミュレータで動かし、App Store 用の画面を撮る。
#
# 使い方: tools/appstore/capture.sh <書き出し先> <iphone|ipad> <ja|en-US>

set -euo pipefail

usage() { echo "使い方: $0 <書き出し先> <iphone|ipad> <ja|en-US>" >&2; exit 1; }
[ $# -eq 3 ] || usage
case "$2" in
  iphone) device_type=iPhone-17-Pro-Max ;;
  ipad) device_type=iPad-Pro-13-inch-M5-12GB ;;
  *) usage ;;
esac
case "$3" in
  ja) region=ja_JP home=ホーム ;;
  en-US) region=en_US home=Home ;;
  *) usage ;;
esac
command -v maestro >/dev/null || { echo "maestro がありません。https://docs.maestro.dev を見て入れてください" >&2; exit 1; }

language=$3
mkdir -p "$1"
out=$(cd "$1" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
app=$(cd "$here/../../frontend" && pwd)
cd "$app"

# flutter build は ios/ を書き換える。終わったら戻せるよう、手元の変更が無いときだけ進める。
# 撮った画像も ios/ の下に置くため、戻す対象から外さないと、撮り終えた直後に前の画像へ戻ってしまう。
build_changes=(ios ":(exclude)ios/fastlane/screenshots")
if [ -n "$(git status --porcelain -- "${build_changes[@]}")" ]; then
  echo "frontend/ios にコミットしていない変更があります。先にコミットしてください" >&2
  exit 1
fi

device=
cleanup() {
  git -C "$app" checkout -q -- "${build_changes[@]}"
  # git の対象外の設定にも撮影用の入口が残り、Xcode から本番のつもりで架空データのアプリを作ってしまう。
  rm -f "$app/ios/Flutter/Generated.xcconfig" "$app/ios/Flutter/flutter_export_environment.sh"
  if [ -n "$device" ]; then
    xcrun simctl shutdown "$device" 2>/dev/null || true
    xcrun simctl delete "$device"
  fi
}
trap cleanup EXIT

fvm flutter build ios --simulator --debug -t demo/main.dart

# 前の撮影のデータが残らず、ほかの作業で使っている端末にも触れないよう、毎回作って最後に消す。
device=$(xcrun simctl create "SubsLife Screenshots" "com.apple.CoreSimulator.SimDeviceType.$device_type")
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b >/dev/null
# 新しい端末は Mac の言語になるので、撮る言語を必ず指定する。上端の日付は、起動し直すまで変わらない。
xcrun simctl spawn "$device" defaults write "Apple Global Domain" AppleLanguages -array "$language"
xcrun simctl spawn "$device" defaults write "Apple Global Domain" AppleLocale "$region"
xcrun simctl shutdown "$device"
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" -b >/dev/null
xcrun simctl status_bar "$device" override --time "9:41" \
  --batteryState discharging --batteryLevel 100 --cellularMode active --cellularBars 4 --wifiBars 3
xcrun simctl install "$device" build/ios/iphonesimulator/Runner.app

cd "$out"
maestro --device "$device" test -e HOME_TAB="$home" "$here/capture.yaml"

# 時計などは止めてあるので、画面が切り替わっていなければ同じ画像になる。
if [ -n "$(shasum ./*.png | cut -d' ' -f1 | sort | uniq -d)" ]; then
  echo "同じ画面が 2 枚撮れています。もう一度実行してください" >&2
  exit 1
fi
