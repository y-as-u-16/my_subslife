# App Store Connect につながるかと、版・ビルドの状態、掲載文と画像をいま登録できるかを調べる。読み取るだけで、何も変えない。
#
# 使い方は docs/STORE_TEXT.md。
require_relative 'app_store'
require_relative 'store_errors'
require_relative 'sync_text'
require_relative 'sync_screenshots'

module StoreStatus
  STATE = AppStore::VERSION_STATE
  LIVE_STATES = [STATE::READY_FOR_DISTRIBUTION].freeze
  PAST_STATES = [STATE::REPLACED_WITH_NEW_VERSION].freeze
  STATE_LABELS = {
    STATE::ACCEPTED => '承認済み',
    STATE::DEVELOPER_REJECTED => '自分で審査を取り下げた',
    STATE::IN_REVIEW => '審査中',
    STATE::INVALID_BINARY => 'ビルドに問題あり',
    STATE::METADATA_REJECTED => '掲載情報が却下された',
    STATE::PENDING_APPLE_RELEASE => 'Apple による公開待ち',
    STATE::PENDING_DEVELOPER_RELEASE => '承認済み・自分で公開するのを待っている',
    STATE::PREPARE_FOR_SUBMISSION => '申請の準備中',
    STATE::PROCESSING_FOR_DISTRIBUTION => '公開の処理中',
    STATE::READY_FOR_DISTRIBUTION => '配信中',
    STATE::READY_FOR_REVIEW => '審査用の下書きに入っている',
    STATE::REJECTED => '却下された',
    STATE::WAITING_FOR_EXPORT_COMPLIANCE => '暗号化の申告の確認待ち',
    STATE::WAITING_FOR_REVIEW => '審査待ち'
  }.freeze

  module_function

  def describe(versions)
    return 'なし' if versions.empty?

    versions.map do |version|
      state = version.app_version_state
      "#{version.version_string}（#{[STATE_LABELS[state], state].compact.join(': ')}）"
    end.join('、')
  end

  def describe_build(version)
    version.build ? "#{version.version_string} (#{version.build.version})" : "#{version.version_string}（ビルドなし）"
  end

  def versions(app)
    app.get_app_store_versions(filter: { platform: AppStore::PLATFORM }, includes: 'build')
  end

  # App Store Connect は、新しい版に置き換わった過去の版にも READY_FOR_DISTRIBUTION を返す。
  def newest_live(versions)
    versions.select { |version| LIVE_STATES.include?(version.app_version_state) }
            .max_by { |version| Gem::Version.new(version.version_string) }
  end

  # Apple が増やした知らない状態も、進行中として扱う。
  def in_progress(versions)
    versions.reject { |version| (LIVE_STATES + PAST_STATES).include?(version.app_version_state) }
  end

  def show_versions(app)
    found = versions(app)
    puts "公開中のバージョン: #{describe([newest_live(found)].compact)}"
    upcoming = in_progress(found)
    puts "進行中のバージョン: #{describe(upcoming)}"
    upcoming.each do |version|
      puts "選択中のビルド: #{describe_build(version)}"
      AppStore.show_release(version)
    end
  end

  def text_problems(app)
    StoreText.problems(StoreText::ROOT) + [(StoreText::NO_APP_INFO unless app.fetch_edit_app_info)].compact
  end

  def image_problems(version)
    missing = AppStore::LOCALES - version.get_app_store_version_localizations.map(&:locale)
    Screenshots.all_devices.filter_map { |device| Screenshots.files_problem(device) }.uniq +
      missing.map { |locale| AppStore.missing_locale_problem(locale) }
  end

  def show_readiness(label, problems)
    return puts("✓ #{label}は、いま登録できる状態です。") if problems.empty?

    puts "✗ #{label}は、いまは登録できません。"
    problems.each { |problem| puts "  - #{problem}" }
  end

  def show(app)
    puts "✓ App Store Connect につながり、#{AppStore::APP_IDENTIFIER} が見つかりました。"
    show_versions(app)
    version = AppStore.draft_version(app)
    problem = AppStore.version_problem(app, version)
    show_readiness('掲載文', problem ? [problem] : text_problems(app))
    show_readiness('画像', problem ? [problem] : image_problems(version))
    puts '何も変えていません。書き込みの権限があるかは、登録するまで分からないため、確かめていません。'
  end

  def run
    AppStore.connect!
    StoreErrors.with_safe_errors { show(AppStore.find_app) }
  end
end

StoreStatus.run if $PROGRAM_NAME == __FILE__
