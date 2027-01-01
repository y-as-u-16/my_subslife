# App Store Connect に触れるスクリプトの共通部分。
require 'spaceship'

# op run を通すと出力が端末につながらず、止まった理由や入力待ちの文と表示の順が入れ替わる。
$stdout.sync = true

module AppStore
  APP_IDENTIFIER = 'com.subslife.app'.freeze
  PLATFORM = 'IOS'.freeze
  LOCALES = %w[ja en-US].freeze
  PUBSPEC_PATH = File.expand_path('../../frontend/pubspec.yaml', __dir__).freeze
  KEY_NAMES = %w[APP_STORE_CONNECT_KEY_ID APP_STORE_CONNECT_ISSUER_ID APP_STORE_CONNECT_API_KEY].freeze

  VERSION_STATE = Spaceship::ConnectAPI::AppStoreVersion::AppVersionState
  EDITABLE_STATES = [
    VERSION_STATE::PREPARE_FOR_SUBMISSION,
    VERSION_STATE::DEVELOPER_REJECTED,
    VERSION_STATE::REJECTED,
    VERSION_STATE::METADATA_REJECTED,
    VERSION_STATE::INVALID_BINARY
  ].freeze
  RELEASE_TYPES = {
    'AFTER_APPROVAL' => '承認されたら自動で公開',
    'MANUAL' => '承認されたあと手動で公開',
    'SCHEDULED' => '指定した日時以降に自動で公開'
  }.freeze

  module_function

  def connect!
    missing = KEY_NAMES.select { |name| ENV[name].to_s.empty? }
    abort("鍵がありません: #{missing.join(', ')}。docs/SCREENSHOTS.md の「App Store Connect に登録する」の手順で用意してください。") if missing.any?

    Spaceship::ConnectAPI.token = Spaceship::ConnectAPI::Token.create(
      key_id: ENV.fetch('APP_STORE_CONNECT_KEY_ID'),
      issuer_id: ENV.fetch('APP_STORE_CONNECT_ISSUER_ID'),
      key: ENV.fetch('APP_STORE_CONNECT_API_KEY')
    )
  rescue OpenSSL::OpenSSLError, JWT::EncodeError, ArgumentError
    abort('秘密鍵の形が正しくありません。APP_STORE_CONNECT_API_KEY に、.p8 ファイルの中身が全部入っているかを確かめてください。')
  end

  def find_app
    Spaceship::ConnectAPI::App.find(APP_IDENTIFIER) || abort("#{APP_IDENTIFIER} が見つかりません。")
  end

  def expected_version
    File.read(PUBSPEC_PATH, encoding: 'UTF-8')[/^version: *([0-9.]+)/, 1] ||
      abort('pubspec.yaml からバージョンを読み取れません。')
  end

  # 審査用の下書きに入ったバージョンは、編集できるバージョンの検索に出てこない。
  def missing_version_problem(app)
    if app.get_ready_review_submission(platform: PLATFORM, includes: 'items')&.items&.any?
      return '審査用の下書きに入ったまま、申請されていないものがあります。App Store Connect の画面で、申請するか下書きから外してください。'
    end
    '編集できるバージョンがありません。App Store Connect で審査中でないかを確かめ、無ければ新しいバージョンを作ってください（docs/STORE_TEXT.md の「新しいバージョンを作る」）。'
  end

  def version_problem(app, version)
    return missing_version_problem(app) if version.nil?
    unless version.version_string == expected_version
      return "App Store Connect の下書きは #{version.version_string}、pubspec.yaml は #{expected_version} です。版をそろえてください。"
    end
    return if EDITABLE_STATES.include?(version.app_version_state)

    "#{version.version_string} は今は変更できません（状態: #{version.app_version_state}）。"
  end

  def draft_version(app)
    app.get_edit_app_store_version(platform: PLATFORM)
  end

  def editable_version(app)
    version = draft_version(app)
    problem = version_problem(app, version)
    problem ? abort(problem) : version
  end

  def describe_release_type(release_type)
    RELEASE_TYPES.fetch(release_type, release_type.inspect)
  end

  def show_release(version)
    puts "公開方法: #{describe_release_type(version.release_type)}"
    puts "指定日時: #{version.earliest_release_date}" if version.release_type == 'SCHEDULED'
  end

  def missing_locale_problem(locale)
    "掲載情報に #{locale} がありません。"
  end

  def in_locale(localizations, locale)
    localizations.find { |item| item.locale == locale } || abort(missing_locale_problem(locale))
  end
end
