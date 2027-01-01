# 公開前のバージョンを審査に申請する。書いた "<版> (<ビルド>)" が下書きと合うときだけ申請する。
#
# GitHub Actions は --submit-selected を使う。違うビルドが選ばれていても、選び直さずに止める。
# 使い方は docs/STORE_SUBMISSION.md。
require_relative 'app_store'
require_relative 'age_rating'
require_relative 'select_build'
require_relative 'store_errors'
require_relative 'store_status'

module ReviewSubmission
  TARGET_PATTERN = /\A(?<version>[0-9.]+) \((?<build>[0-9]+)\)\z/.freeze
  SUBMITTED_STATES = [
    AppStore::VERSION_STATE::WAITING_FOR_REVIEW,
    AppStore::VERSION_STATE::IN_REVIEW
  ].freeze
  STATE_ATTEMPTS = 10
  STATE_INTERVAL_SECONDS = 15

  module_function

  def parse_target(text)
    match = TARGET_PATTERN.match(text) ||
            abort('申請するバージョンとビルドは "1.0.8 (15)" の形で指定してください。申請していません。')
    [match[:version], match[:build]]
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
      ("公開方法が分かりません: #{version.release_type.inspect}" unless AppStore::RELEASE_TYPES.key?(version.release_type)),
      in_progress_problem(in_progress),
      ('審査用の下書きに、先に入っているものがあります。App Store Connect の画面で確かめてください。' if draft&.items&.any?)
    ].compact
  end

  def show(version, builds, problems)
    numbers = builds.map(&:version).sort_by(&:to_i).reverse
    puts "バージョン: #{version.version_string}（#{version.app_version_state}）"
    puts "選択中のビルド: #{version.build&.version || 'なし'}（使えるビルド: #{numbers.first(5).join(', ')}）"
    AppStore.show_release(version)
    problems.each { |problem| puts "✗ #{problem}" }
  end

  def chosen_build(version, builds, target)
    version_string, build_number = parse_target(target)
    unless version_string == version.version_string
      abort("下書きは #{version.version_string} です。#{version_string} は申請できません。")
    end
    build = builds.find { |item| item.version == build_number }
    problem = BuildSelection.build_problem(build, build_number)
    problem ? abort("#{problem}申請していません。") : build
  end

  def require_selected!(version, build)
    return if version&.build&.id == build.id

    abort("選ばれているビルドは #{version&.build&.version || 'なし'} で、#{build.version} ではありません。" \
          '申請していません。先に「ビルドの差し替え」で選んでください。')
  end

  def wait_for_state(version, states, interval)
    STATE_ATTEMPTS.times do |attempt|
      sleep(interval) if attempt.positive?
      return true if states.include?(BuildSelection.current(version).app_version_state)
    end
    false
  end

  def select_build(version, build)
    version.select_build(build_id: build.id) unless version.build&.id == build.id
    abort("ビルド #{build.version} を選べませんでした。") unless BuildSelection.current(version).build&.id == build.id
  end

  def add_to_draft(app, version, interval)
    submission = app.get_ready_review_submission(platform: AppStore::PLATFORM) ||
                 app.create_review_submission(platform: AppStore::PLATFORM)
    submission.add_app_store_version_to_review_items(app_store_version_id: version.id)
    return submission if wait_for_state(version, [AppStore::VERSION_STATE::READY_FOR_REVIEW], interval)

    abort('審査用の下書きに入れましたが、申請できる状態になりません。まだ申請していません。App Store Connect の画面で確かめてください。')
  end

  def prepare(app, version, build, interval, keep_build)
    keep_build ? require_selected!(BuildSelection.current(version), build) : select_build(version, build)
    submission = add_to_draft(app, version, interval)
    return submission if BuildSelection.current(version).build&.id == build.id

    abort("審査用の下書きに入れるまでの間に、ビルドが #{build.version} から変わりました。まだ申請していません。" \
          'App Store Connect の画面で下書きから外して、やり直してください。')
  rescue Spaceship::AccessForbiddenError
    abort('鍵に、審査へ申請する権限がありません。まだ申請していません。App Store Connect の画面で、鍵の役割を確かめてください。')
  rescue StandardError => e
    abort("申請の準備の途中で失敗しました（#{e.class}）。まだ申請していませんが、審査用の下書きに入っている場合があります。" \
          "#{StoreErrors::CHECK_FIRST}足りない項目があるときは、App Store Connect の画面に理由が出ます。")
  end

  def send_submission(submission, version, interval)
    submission.submit_for_review
    return if wait_for_state(version, SUBMITTED_STATES, interval)

    abort("申請を送りましたが、審査待ちになったことを確かめられません。#{StoreErrors::CHECK_FIRST}")
  rescue StandardError => e
    abort("申請を送る途中で失敗しました（#{e.class}）。申請が届いている場合もあります。#{StoreErrors::CHECK_FIRST}")
  end

  def submit(app, version, build, interval: STATE_INTERVAL_SECONDS, keep_build: false)
    submission = prepare(app, version, build, interval, keep_build)
    send_submission(submission, version, interval)
    puts "✓ #{version.version_string} (#{build.version}) を審査に申請しました。" \
         "公開方法: #{AppStore.describe_release_type(version.release_type)}"
  end

  def inspect_draft
    app = AppStore.find_app
    version = AppStore.editable_version(app)
    builds = BuildSelection.usable_builds(app, version)
    found = problems(app, version)
    show(version, builds, found)
    [app, version, builds, found]
  end

  def run(target, keep_build: false)
    parse_target(target) if target
    AppStore.connect!
    app, version, builds, found = StoreErrors.with_safe_errors { inspect_draft }
    return puts('申請していません。申請するには --submit "<版> (<ビルド>)" を付けてください。') if target.nil?

    build = chosen_build(version, builds, target)
    require_selected!(version, build) if keep_build
    abort('上の問題が残っているため、申請していません。') if found.any?
    submit(app, version, build, keep_build: keep_build)
  end

  def run_command(arguments)
    option, target = arguments
    unless arguments.empty? || (arguments.size == 2 && %w[--submit --submit-selected].include?(option))
      abort("使い方: #{$PROGRAM_NAME} [--submit \"<版> (<ビルド>)\" | --submit-selected \"<版> (<ビルド>)\"]")
    end
    run(target, keep_build: option == '--submit-selected')
  end
end

ReviewSubmission.run_command(ARGV) if $PROGRAM_NAME == __FILE__
