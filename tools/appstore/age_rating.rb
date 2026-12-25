# 年齢制限の回答を、リポジトリの回答と比べる。--apply を付けたときだけ登録する。
#
# 使い方は docs/STORE_SUBMISSION.md。
require 'json'
require_relative 'app_store'

module AgeRating
  ANSWERS_PATH = File.expand_path('../../frontend/ios/fastlane/metadata/age_rating.json', __dir__).freeze

  # 質問ではなく、空のままで申請できる項目。
  OPTIONAL_KEYS = %w[developerAgeRatingInfoUrl gracRatingClassificationNumber kidsAgeBand].freeze

  module_function

  def answers
    JSON.parse(File.read(ANSWERS_PATH, encoding: 'UTF-8'))
  end

  def fetch(app)
    info = app.fetch_edit_app_info || abort('年齢制限を編集できる状態ではありません。')
    Spaceship::ConnectAPI.get_age_rating_declaration(app_info_id: info.id).body.fetch('data')
  end

  def differences(registered, wanted)
    wanted.reject { |key, value| registered[key] == value }
  end

  def unanswered(registered)
    registered.select { |key, value| value.nil? && !OPTIONAL_KEYS.include?(key) }.keys
  end

  # Apple が質問を増やしたとき、ファイルに無いまま気づかないのを防ぐ。
  def missing_from_file(registered, wanted)
    unanswered(registered) - wanted.keys
  end

  def run(apply:)
    wanted = answers
    AppStore.connect!
    app = AppStore.find_app
    version = AppStore.editable_version(app)
    declaration = fetch(app)
    registered = declaration.fetch('attributes')

    unknown = wanted.keys - registered.keys
    abort("App Store Connect に無い項目がファイルにあります: #{unknown.join(', ')}") if unknown.any?
    missing = missing_from_file(registered, wanted)
    abort("ファイルに回答が無い質問があります: #{missing.join(', ')}") if missing.any?

    changes = differences(registered, wanted)
    return puts("✓ バージョン #{version.version_string} の年齢制限は、ファイルと同じです。") if changes.empty?

    puts "バージョン #{version.version_string} の年齢制限で、ファイルと違う項目:"
    changes.each { |key, value| puts "  #{key}: #{registered[key].inspect} → #{value.inspect}" }
    return puts('何も変えていません。登録するには --apply を付けてください。') unless apply

    Spaceship::ConnectAPI.patch_age_rating_declaration(
      age_rating_declaration_id: declaration.fetch('id'), attributes: changes
    )
    remaining = differences(fetch(app).fetch('attributes'), wanted)
    abort("登録後の内容がファイルと違います: #{remaining.keys.join(', ')}") if remaining.any?
    puts "✓ 登録した項目: #{changes.keys.join(', ')}"
  end
end

if $PROGRAM_NAME == __FILE__
  abort("使い方: #{$PROGRAM_NAME} [--apply]") unless [[], ['--apply']].include?(ARGV)
  AgeRating.run(apply: ARGV.include?('--apply'))
end
