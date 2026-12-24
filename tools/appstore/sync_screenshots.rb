# App Store Connect の iPhone（6.9 インチの枠）の掲載画像を、手元の画像に置き換える。公開前のバージョンだけが対象。
#
# fastlane の deliver は、削除が反映される前にアップロードして二重に登録することがあるため使わない。
# 使い方は docs/SCREENSHOTS.md。
require 'spaceship'

# op run を通すと出力が端末につながらず、確認の文が入力のあとまで表示されない。
$stdout.sync = true

APP_IDENTIFIER = 'com.subslife.app'.freeze
LOCALE = 'ja'.freeze
DISPLAY_TYPE = 'APP_IPHONE_67'.freeze
SCREENSHOTS_DIR = File.expand_path("../../frontend/ios/fastlane/screenshots/#{LOCALE}", __dir__).freeze
DELETE_TIMEOUT_SECONDS = 120
POLL_INTERVAL_SECONDS = 5

def connect!
  Spaceship::ConnectAPI.token = Spaceship::ConnectAPI::Token.create(
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key: ENV.fetch('APP_STORE_CONNECT_API_KEY')
  )
end

def edit_version
  app = Spaceship::ConnectAPI::App.find(APP_IDENTIFIER) || abort("#{APP_IDENTIFIER} が見つかりません。")
  app.get_edit_app_store_version(platform: 'IOS') ||
    abort('編集できるバージョンがありません。App Store Connect で新しいバージョンを作ってください。')
end

def localization
  edit_version.get_app_store_version_localizations.find { |item| item.locale == LOCALE } ||
    abort("掲載情報に #{LOCALE} がありません。")
end

def screenshot_set(target)
  target.get_app_screenshot_sets.find { |set| set.screenshot_display_type == DISPLAY_TYPE }
end

def registered_screenshots
  screenshot_set(localization)&.app_screenshots || []
end

def confirm!(version, files)
  puts "バージョン #{version.version_string}（#{LOCALE}）の画像 #{registered_screenshots.size} 枚を消し、次の #{files.size} 枚に置き換えます。"
  files.each { |path| puts "  #{File.basename(path)}" }
  print '続けるには yes と入力: '
  abort('中止しました。') unless $stdin.gets.to_s.strip == 'yes'
end

def delete_all
  registered_screenshots.each(&:delete!)

  deadline = Time.now + DELETE_TIMEOUT_SECONDS
  until registered_screenshots.empty?
    abort('削除がまだ反映されていません。少し待ってからやり直してください。') if Time.now > deadline
    sleep POLL_INTERVAL_SECONDS
  end
end

def upload(files)
  target = localization
  set = screenshot_set(target) ||
        target.create_app_screenshot_set(attributes: { screenshotDisplayType: DISPLAY_TYPE })
  files.each do |path|
    set.upload_screenshot(path: path, wait_for_processing: true)
    puts "✓ #{File.basename(path)}"
  end
end

files = Dir.glob(File.join(SCREENSHOTS_DIR, '*.png')).sort
abort("#{SCREENSHOTS_DIR} に画像がありません。先に docs/SCREENSHOTS.md の手順で作ってください。") if files.empty?

connect!
confirm!(edit_version, files)
delete_all
upload(files)

expected = files.map { |path| File.basename(path) }
actual = registered_screenshots.map(&:file_name).sort
abort("登録された画像が手元と違います: #{actual.join(', ')}") unless actual == expected
puts '完了しました。'
