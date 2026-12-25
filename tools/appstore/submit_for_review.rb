# 公開前のバージョンを審査に申請する。--submit "<版> (<ビルド>)" が下書きと合うときだけ申請する。
#
# 使い方は docs/STORE_SUBMISSION.md。
require_relative 'app_store'
require_relative 'age_rating'

module ReviewSubmission
  RELEASE_TYPES = {
    'AFTER_APPROVAL' => '承認されたら自動で公開',
    'MANUAL' => '承認されたあと手動で公開',
    'SCHEDULED' => '指定した日時以降に自動で公開'
  }.freeze
  TARGET_PATTERN = /\A(?<version>[0-9.]+) \((?<build>[0-9]+)\)\z/.freeze
  SUBMITTED_STATES = [
    AppStore::VERSION_STATE::WAITING_FOR_REVIEW,
    AppStore::VERSION_STATE::IN_REVIEW
  ].freeze
  STATE_ATTEMPTS = 10
  STATE_INTERVAL_SECONDS = 15

  module_function

  def parse_target(text)
    match = TARGET_PATTERN.match(text) || abort('申請するバージョンとビルドは "1.0.8 (15)" の形で指定してください。')
    [match[:version], match[:build]]
  end

  def usable_builds(app, version)
    Spaceship::ConnectAPI::Build.all(app_id: app.id, version: version.version_string, platform: AppStore::PLATFORM)
                                .select { |build| build.processing_state == 'VALID' && !build.expired }
  end

  def in_progress_problem(submissions)
    return if submissions.empty?
    return 'すでに審査へ出ているものがあります。' if submissions.none? { |item| item.state == 'UNRESOLVED_ISSUES' }

    '却下への対応が残っている申請があります。App Store Connect の画面から出し直してください。'
  end

  def problems(app, version)
    rating = AgeRating.fetch(app).fetch('attributes')
    unanswered = AgeRating.unanswered(rating)
    different = AgeRating.differences(rating, AgeRating.answers).keys - unanswered
    in_progress = app.get_in_progress_review_submissions(platform: AppStore::PLATFORM)
    draft = app.get_ready_review_submission(platform: AppStore::PLATFORM, includes: 'items')
    [
      ("年齢制限に未回答の質問があります: #{unanswered.join(', ')}" if unanswered.any?),
      ("年齢制限がファイルと違います: #{different.join(', ')}" if different.any?),
      ("公開方法が分かりません: #{version.release_type.inspect}" unless RELEASE_TYPES.key?(version.release_type)),
      in_progress_problem(in_progress),
      ('審査用の下書きに、先に入っているものがあります。App Store Connect の画面で確かめてください。' if draft&.items&.any?)
    ].compact
  end

  def show(version, builds, problems)
    numbers = builds.map(&:version).sort_by(&:to_i).reverse
    puts "バージョン: #{version.version_string}（#{version.app_version_state}）"
    puts "選択中のビルド: #{version.build&.version || 'なし'}（使えるビルド: #{numbers.first(5).join(', ')}）"
    puts "公開方法: #{RELEASE_TYPES.fetch(version.release_type, version.release_type.inspect)}"
    puts "指定日時: #{version.earliest_release_date}" if version.release_type == 'SCHEDULED'
    problems.each { |problem| puts "✗ #{problem}" }
  end

  def chosen_build(version, builds, target)
    version_string, build_number = parse_target(target)
    unless version_string == version.version_string
      abort("下書きは #{version.version_string} です。#{version_string} は申請できません。")
    end
    build = builds.find { |item| item.version == build_number } ||
            abort("ビルド #{build_number} は使えません（無い・処理中・期限切れ）。")
    abort("ビルド #{build_number} は暗号化の申告が済んでいません。") if build.uses_non_exempt_encryption.nil?
    build
  end

  def current(version)
    Spaceship::ConnectAPI::AppStoreVersion.get(
      app_store_version_id: version.id, includes: Spaceship::ConnectAPI::AppStoreVersion::ESSENTIAL_INCLUDES
    )
  end

  def wait_for_state(version, states, interval)
    STATE_ATTEMPTS.times do |attempt|
      sleep(interval) if attempt.positive?
      return true if states.include?(current(version).app_version_state)
    end
    false
  end

  def select_build(version, build)
    version.select_build(build_id: build.id) unless version.build&.id == build.id
    abort("ビルド #{build.version} を選べませんでした。") unless current(version).build&.id == build.id
  end

  def add_to_draft(app, version, interval)
    submission = app.get_ready_review_submission(platform: AppStore::PLATFORM) ||
                 app.create_review_submission(platform: AppStore::PLATFORM)
    submission.add_app_store_version_to_review_items(app_store_version_id: version.id)
    return submission if wait_for_state(version, [AppStore::VERSION_STATE::READY_FOR_REVIEW], interval)

    abort('審査用の下書きに入れましたが、申請できる状態になりません。まだ申請していません。App Store Connect の画面で確かめてください。')
  end

  def submit(app, version, build, interval: STATE_INTERVAL_SECONDS)
    select_build(version, build)
    submission = add_to_draft(app, version, interval)
    submission.submit_for_review
    unless wait_for_state(version, SUBMITTED_STATES, interval)
      abort('申請を送りましたが、審査待ちになったことを確かめられません。やり直さず、App Store Connect の画面で確かめてください。')
    end
    puts "✓ #{version.version_string} (#{build.version}) を審査に申請しました。"
  rescue StandardError => e
    abort("途中で失敗しました（#{e.class}: #{e.message}）。申請が届いている場合もあります。やり直す前に、App Store Connect の画面で状態を確かめてください。")
  end

  def run(target)
    AppStore.connect!
    app = AppStore.find_app
    version = AppStore.editable_version(app)
    builds = usable_builds(app, version)
    found = problems(app, version)
    show(version, builds, found)
    return puts('申請していません。申請するには --submit "<版> (<ビルド>)" を付けてください。') if target.nil?

    build = chosen_build(version, builds, target)
    abort('上の問題が残っているため、申請していません。') if found.any?
    submit(app, version, build)
  end
end

if $PROGRAM_NAME == __FILE__
  usage = "使い方: #{$PROGRAM_NAME} [--submit \"<版> (<ビルド>)\"]"
  abort(usage) unless ARGV.empty? || (ARGV.size == 2 && ARGV.first == '--submit')
  ReviewSubmission.run(ARGV[1])
end
