# 公開前のバージョンに付けるビルドを、指定した番号のものに差し替える。審査には出さない。
#
# 使い方は docs/STORE_SUBMISSION.md。
require_relative 'app_store'
require_relative 'store_errors'
require_relative 'store_status'

module BuildSelection
  NUMBER_PATTERN = /\A[0-9]+\z/.freeze

  module_function

  def usable_builds(app, version)
    Spaceship::ConnectAPI::Build.all(app_id: app.id, version: version.version_string, platform: AppStore::PLATFORM)
                                .select { |build| build.processing_state == 'VALID' && !build.expired }
  end

  def build_problem(build, number)
    return "ビルド #{number} は使えません（無い・処理中・期限切れ・版が違う）。" if build.nil?

    "ビルド #{number} は暗号化の申告が済んでいません。" if build.uses_non_exempt_encryption.nil?
  end

  def current(version)
    Spaceship::ConnectAPI::AppStoreVersion.get(
      app_store_version_id: version.id, includes: Spaceship::ConnectAPI::AppStoreVersion::ESSENTIAL_INCLUDES
    )
  end

  def number_problem(number)
    return 'ビルドの番号が空です。' if number.empty?

    "ビルドの番号は数字だけで入れてください（入力: #{number.inspect}）。" unless NUMBER_PATTERN.match?(number)
  end

  def stop(problem)
    abort("#{problem}\n何も変えていません。")
  end

  def find_target(number)
    app = AppStore.find_app
    version = AppStore.draft_version(app)
    problem = AppStore.version_problem(app, version)
    stop(problem) if problem

    build = usable_builds(app, version).find { |item| item.version == number }
    problem = build_problem(build, number)
    problem ? stop(problem) : [version, build]
  end

  def replace(version, build)
    version.select_build(build_id: build.id)
  rescue Spaceship::AccessForbiddenError
    abort('鍵に、ビルドを選ぶ権限がありません。App Store Connect の画面で、鍵の役割を確かめてください。')
  rescue StandardError => e
    # fastlane は応答が届かないと送り直すため、失敗に見えても差し替わっていることがある。
    abort("ビルドを差し替える途中で失敗しました（#{e.class}）。差し替わっている場合もあります。#{StoreErrors::CHECK_FIRST}")
  end

  def read_back(version)
    current(version) || raise('応答が空です')
  rescue StandardError => e
    abort("ビルドを差し替えましたが、読み直せませんでした（#{e.class}）。#{StoreErrors::CHECK_FIRST}")
  end

  def verify!(version, build)
    return if version.build&.id == build.id

    abort("差し替えを送りましたが、ビルド #{build.version} が選ばれていません。#{StoreErrors::CHECK_FIRST}")
  end

  def run(number)
    problem = number_problem(number)
    stop(problem) if problem

    AppStore.connect!
    version, build = StoreErrors.with_safe_errors { find_target(number) }
    puts "いまのビルド: #{StoreStatus.describe_build(version)}"
    if version.build&.id == build.id
      return puts("✓ ビルド #{number} は、すでに選ばれています。何も変えていません。")
    end

    replace(version, build)
    updated = read_back(version)
    puts "差し替えたあとのビルド: #{StoreStatus.describe_build(updated)}"
    verify!(updated, build)
    puts '✓ ビルドを差し替えました。審査には出していません。'
  end
end

if $PROGRAM_NAME == __FILE__
  abort("使い方: #{$PROGRAM_NAME} <ビルドの番号>") unless ARGV.size == 1
  BuildSelection.run(ARGV.first)
end
