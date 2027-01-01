# App Store Connect に新しいバージョンを作る。進行中のバージョンが 1 つも無いときだけが対象。
#
# fastlane の ensure_version! は、下書きがあるとその番号を書き換えるため使わない。
# 使い方は docs/STORE_TEXT.md。
require_relative 'app_store'
require_relative 'store_errors'
require_relative 'store_status'

module VersionCreation
  NUMBER_PATTERN = /\A(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*)){2}\z/.freeze
  STATE = AppStore::VERSION_STATE::PREPARE_FOR_SUBMISSION
  RELEASE_TYPE = Spaceship::ConnectAPI::AppStoreVersion::ReleaseType::AFTER_APPROVAL

  module_function

  def number_problem(number)
    return 'バージョン番号が空です。1.2.3 の形で入れてください。' if number.empty?
    return "バージョン番号は 1.2.3 の形で入れてください（入力: #{number.inspect}）。" unless NUMBER_PATTERN.match?(number)
    return if number == AppStore.expected_version

    "入力した番号は #{number}、pubspec.yaml は #{AppStore.expected_version} です。版をそろえてください。"
  end

  def existing_problem(versions, number)
    in_progress = StoreStatus.in_progress(versions)
    return "進行中のバージョンがすでにあります: #{StoreStatus.describe(in_progress)}" if in_progress.any?

    live = StoreStatus.newest_live(versions)
    return '公開中のバージョンを読み取れません。App Store Connect の画面で確かめてください。' if live.nil?
    return if Gem::Version.new(number) > Gem::Version.new(live.version_string)

    "#{number} は、公開中の #{live.version_string} より新しくありません。"
  end

  def stop(problem)
    abort("#{problem}\n何も変えていません。")
  end

  def create(app, number)
    attributes = { versionString: number, platform: AppStore::PLATFORM, releaseType: RELEASE_TYPE }
    Spaceship::ConnectAPI.post_app_store_version(app_id: app.id, attributes: attributes).first
  rescue StandardError => e
    abort(creation_failure_reason(e))
  end

  def creation_failure_reason(error)
    case error
    when Spaceship::AccessForbiddenError
      '鍵に、バージョンを作る権限がありません。App Store Connect の画面で、鍵の役割を確かめてください。'
    when Spaceship::ProgramLicenseAgreementUpdated
      StoreErrors.failure_reason(error)
    else
      # fastlane は、作れたのに応答が届かなかったときも送り直す。失敗に見えても、できていることがある。
      "バージョンを作る途中で失敗しました（#{error.class}）。作られている場合もあります。#{StoreErrors::CHECK_FIRST}"
    end
  end

  def read_back(version)
    Spaceship::ConnectAPI::AppStoreVersion.get(app_store_version_id: version.id) || raise('応答が空です')
  rescue StandardError => e
    abort("バージョンは作りましたが、読み直せませんでした（#{e.class}）。#{StoreErrors::CHECK_FIRST}")
  end

  def show(version)
    puts "作ったバージョン: #{StoreStatus.describe([version])}"
    puts "公開方法: #{AppStore.describe_release_type(version.release_type)}"
  end

  def verify!(version, number)
    expected = { '番号' => [version.version_string, number], '状態' => [version.app_version_state, STATE],
                 '公開方法' => [version.release_type, RELEASE_TYPE] }
    different = expected.reject { |_, (actual, wanted)| actual == wanted }.keys
    return if different.empty?

    abort("バージョンは作りましたが、#{different.join('・')}が予定と違います。App Store Connect の画面で確かめてください。")
  end

  def run(number)
    problem = number_problem(number)
    stop(problem) if problem

    AppStore.connect!
    app, versions = StoreErrors.with_safe_errors do
      found = AppStore.find_app
      [found, StoreStatus.versions(found)]
    end
    problem = existing_problem(versions, number)
    stop(problem) if problem

    puts "バージョン #{number} を作ります。"
    version = read_back(create(app, number))
    show(version)
    verify!(version, number)
    puts '✓ バージョンを作りました。次は、掲載文を登録してください。'
  end
end

if $PROGRAM_NAME == __FILE__
  abort("使い方: #{$PROGRAM_NAME} <版>") unless ARGV.size == 1
  VersionCreation.run(ARGV.first)
end
