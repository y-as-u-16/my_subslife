# App Store Connect の掲載文（日本語）を、リポジトリの文に置き換える。公開前のバージョンだけが対象。
#
# fastlane の deliver は、文章だけを送る指定でも段階的リリースの設定を消すため使わない。
# 使い方は docs/STORE_TEXT.md。
require 'spaceship'

APP_IDENTIFIER = 'com.subslife.app'.freeze
LOCALE = 'ja'.freeze
METADATA_DIR = File.expand_path("../../frontend/ios/fastlane/metadata/#{LOCALE}", __dir__).freeze
PUBSPEC_PATH = File.expand_path('../../frontend/pubspec.yaml', __dir__).freeze
KEY_NAMES = %w[APP_STORE_CONNECT_KEY_ID APP_STORE_CONNECT_ISSUER_ID APP_STORE_CONNECT_API_KEY].freeze

Field = Struct.new(:file, :attribute, :limit, :required, keyword_init: true)

VERSION_FIELDS = [
  Field.new(file: 'description.txt', attribute: 'description', limit: 4000, required: true),
  Field.new(file: 'release_notes.txt', attribute: 'whats_new', limit: 4000, required: true),
  Field.new(file: 'keywords.txt', attribute: 'keywords', limit: 100, required: true),
  Field.new(file: 'promotional_text.txt', attribute: 'promotional_text', limit: 170, required: false),
  Field.new(file: 'support_url.txt', attribute: 'support_url', limit: nil, required: true),
  Field.new(file: 'marketing_url.txt', attribute: 'marketing_url', limit: nil, required: true)
].freeze

APP_FIELDS = [
  Field.new(file: 'name.txt', attribute: 'name', limit: 30, required: true),
  Field.new(file: 'subtitle.txt', attribute: 'subtitle', limit: 30, required: true),
  Field.new(file: 'privacy_url.txt', attribute: 'privacy_policy_url', limit: nil, required: true)
].freeze

VERSION_STATE = Spaceship::ConnectAPI::AppStoreVersion::AppVersionState
EDITABLE_STATES = [
  VERSION_STATE::PREPARE_FOR_SUBMISSION,
  VERSION_STATE::DEVELOPER_REJECTED,
  VERSION_STATE::REJECTED,
  VERSION_STATE::METADATA_REJECTED,
  VERSION_STATE::INVALID_BINARY
].freeze

def read_text(field)
  path = File.join(METADATA_DIR, field.file)
  File.read(path, encoding: 'UTF-8').strip if File.exist?(path)
end

def problem_in(field, text)
  return (field.required ? "#{field.file} がありません。" : nil) if text.nil?
  return "#{field.file} が空です。" if text.empty?
  return if field.limit.nil? || text.length <= field.limit

  "#{field.file} が #{text.length} 字あります（上限 #{field.limit} 字）。"
end

def load_texts(fields)
  fields.to_h { |field| [field.attribute, read_text(field)] }.compact
end

def validate_files!
  problems = (VERSION_FIELDS + APP_FIELDS).filter_map { |field| problem_in(field, read_text(field)) }
  abort("掲載文に直すところがあるため、何も登録していません。\n#{problems.join("\n")}") if problems.any?
end

def expected_version
  File.read(PUBSPEC_PATH, encoding: 'UTF-8')[/^version: *([0-9.]+)/, 1] ||
    abort('pubspec.yaml からバージョンを読み取れません。')
end

def connect!
  missing = KEY_NAMES.select { |name| ENV[name].to_s.empty? }
  abort("鍵がありません: #{missing.join(', ')}。docs/STORE_TEXT.md の手順で実行してください。") if missing.any?

  Spaceship::ConnectAPI.token = Spaceship::ConnectAPI::Token.create(
    key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
    issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
    key: ENV.fetch('APP_STORE_CONNECT_API_KEY')
  )
end

def editable_version(app)
  version = app.get_edit_app_store_version(platform: 'IOS') ||
            abort('編集できるバージョンがありません。App Store Connect で新しいバージョンを作ってください。')
  unless version.version_string == expected_version
    abort("App Store Connect の下書きは #{version.version_string}、pubspec.yaml は #{expected_version} です。版をそろえてください。")
  end
  unless EDITABLE_STATES.include?(version.app_version_state)
    abort("#{version.version_string} は今は変更できません（状態: #{version.app_version_state}）。")
  end
  version
end

def in_locale(localizations)
  localizations.find { |item| item.locale == LOCALE } || abort("掲載情報に #{LOCALE} がありません。")
end

def verify!(localization, texts)
  different = texts.reject { |attribute, text| localization.public_send(attribute).to_s.strip == text }
  abort("登録後の内容がファイルと違います: #{different.keys.join(', ')}") if different.any?
end

validate_files!
version_texts = load_texts(VERSION_FIELDS)
app_texts = load_texts(APP_FIELDS)

connect!
app = Spaceship::ConnectAPI::App.find(APP_IDENTIFIER) || abort("#{APP_IDENTIFIER} が見つかりません。")
version = editable_version(app)
app_info = app.fetch_edit_app_info || abort('アプリ名とサブタイトルを編集できる状態ではありません。')

# 片方だけ登録して止まらないよう、両方の登録先を確かめてから書き込む。
version_localization = in_locale(version.get_app_store_version_localizations)
app_localization = in_locale(app_info.get_app_info_localizations)

puts "バージョン #{version.version_string}（#{LOCALE}）の掲載文を登録します。"
version_localization.update(attributes: version_texts)
app_localization.update(attributes: app_texts)

verify!(in_locale(version.get_app_store_version_localizations), version_texts)
verify!(in_locale(app_info.get_app_info_localizations), app_texts)

puts "✓ 登録した項目: #{(version_texts.keys + app_texts.keys).join(', ')}"
untouched = (VERSION_FIELDS + APP_FIELDS).map(&:attribute) - version_texts.keys - app_texts.keys
puts "- ファイルが無いため変えていない項目: #{untouched.join(', ')}" if untouched.any?
