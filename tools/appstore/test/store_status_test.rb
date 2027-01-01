require 'yaml'
require_relative 'test_helper'
require_relative '../store_status'
require_relative 'fake_app_store_connect'

class StoreStatusTest < Minitest::Test
  include AppStoreTestHelper

  WORKFLOW_PATH = File.expand_path('../../../.github/workflows/store-listing.yml', __dir__)

  def run_status(expected_version: '1.2.0')
    FakeAppStoreConnect.connect do
      yield FakeAppStoreConnect if block_given?
      with_stubs([[AppStore, :expected_version, expected_version]]) { StoreStatus.run }
    end
  end

  def check(**options, &block)
    capture_io { run_status(**options, &block) }.first
  end

  def assert_check_aborts(pattern, &block)
    assert_aborts(pattern) { run_status(&block) }
  end

  def test_shows_the_live_and_upcoming_versions_and_that_both_can_be_registered
    output = check do |store|
      store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION], %w[1.1.0 READY_FOR_DISTRIBUTION], %w[1.0.8 REPLACED_WITH_NEW_VERSION]]
    end
    assert_match(/com\.subslife\.app が見つかりました/, output)
    assert_match(/^公開中のバージョン: 1\.1\.0（配信中: READY_FOR_DISTRIBUTION）$/, output)
    assert_match(/^進行中のバージョン: 1\.2\.0（申請の準備中: PREPARE_FOR_SUBMISSION）$/, output)
    assert_match(/^✓ 掲載文は、いま登録できる状態です。$/, output)
    assert_match(/^✓ 画像は、いま登録できる状態です。$/, output)
    refute_match(/1\.0\.8/, output)
  end

  def test_shows_the_build_selected_for_the_upcoming_version
    upcoming = [%w[1.2.0 READY_FOR_REVIEW], %w[1.1.0 READY_FOR_DISTRIBUTION]]
    output = check do |store|
      store.versions = upcoming
      store.builds = [{ id: 'b20', number: '20', app_version: '1.2.0' }]
      store.selected_build = 'b20'
    end
    assert_match(/^選択中のビルド: 1\.2\.0 \(20\)$/, output)
    assert_equal 1, output.scan('選択中のビルド').size
    assert_match(/^公開方法: 承認されたら自動で公開$/, output)
    assert_match(/^選択中のビルド: 1\.2\.0（ビルドなし）$/, check { |store| store.versions = upcoming })
  end

  def test_shows_the_date_when_the_release_is_scheduled
    output = check do |store|
      store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]]
      store.release_type = 'SCHEDULED'
    end
    assert_match(/^公開方法: 指定した日時以降に自動で公開\n指定日時: 2027-02-01T00:00:00Z$/, output)
  end

  def test_shows_only_the_newest_of_the_versions_that_apple_reports_as_live
    output = check do |store|
      store.versions = %w[1.9.0 1.10.0 1.2.0 1.0].map { |number| [number, 'READY_FOR_DISTRIBUTION'] }
    end
    assert_match(/^公開中のバージョン: 1\.10\.0（配信中: READY_FOR_DISTRIBUTION）$/, output)
    assert_match(/^進行中のバージョン: なし$/, output)
  end

  def test_says_that_the_permission_to_write_is_not_checked
    assert_match(/書き込みの権限.*確かめていません/, check)
  end

  def test_succeeds_with_the_reason_while_the_version_is_in_review
    output = check { |store| store.versions = [%w[1.2.0 IN_REVIEW], %w[1.1.0 READY_FOR_DISTRIBUTION]] }
    assert_match(/進行中のバージョン: 1\.2\.0（審査中: IN_REVIEW）/, output)
    assert_equal 2, output.scan('いまは登録できません').size
    assert_equal 2, output.scan('編集できるバージョンがありません').size
  end

  def test_succeeds_with_the_reason_while_the_version_is_waiting_for_review
    output = check { |store| store.versions = [%w[1.2.0 WAITING_FOR_REVIEW]] }
    assert_match(/公開中のバージョン: なし/, output)
    assert_equal 2, output.scan('1.2.0 は今は変更できません（状態: WAITING_FOR_REVIEW）').size
  end

  def test_succeeds_with_the_reason_when_there_is_no_upcoming_version
    output = check { |store| store.versions = [%w[1.2.0 READY_FOR_DISTRIBUTION]] }
    assert_match(/進行中のバージョン: なし/, output)
    assert_equal 2, output.scan('いまは登録できません').size
  end

  def test_succeeds_with_the_reason_when_the_version_differs_from_pubspec
    output = check(expected_version: '1.3.0') { |store| store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]] }
    assert_equal 2, output.scan('版をそろえてください').size
  end

  def test_points_to_the_draft_left_by_an_interrupted_submission
    output = check do |store|
      store.versions = [%w[1.2.0 READY_FOR_REVIEW]]
      store.draft_items = %w[1]
    end
    assert_equal 2, output.scan('審査用の下書きに入ったまま').size
  end

  def test_only_images_need_the_language_to_exist_beforehand
    output = check do |store|
      store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]]
      store.locales = %w[ja]
    end
    assert_match(/✓ 掲載文は、いま登録できる状態です/, output)
    assert_match(/✗ 画像は、いまは登録できません。\n  - 掲載情報に en-US がありません/, output)
  end

  def test_only_text_needs_the_editable_app_info
    output = check do |store|
      store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]]
      store.app_info_state = 'READY_FOR_DISTRIBUTION'
    end
    assert_match(/✗ 掲載文は、いまは登録できません。\n  - アプリ名とサブタイトルを編集できる状態ではありません/, output)
    assert_match(/✓ 画像は、いま登録できる状態です/, output)
  end

  def test_shows_problems_in_the_files_of_this_repository
    with_stubs([[StoreText, :problems, ['ja/name.txt が空です。']], [Screenshots, :files_problem, '画像がありません。']]) do
      output = check { |store| store.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]] }
      assert_match(/✗ 掲載文は.*\n  - ja\/name\.txt が空です。/, output)
      assert_match(/✗ 画像は.*\n  - 画像がありません。\n[^ ]/, output)
    end
  end

  def test_shows_a_state_added_by_apple_as_is
    output = check { |store| store.versions = [%w[1.2.0 BRAND_NEW_STATE]] }
    assert_match(/進行中のバージョン: 1\.2\.0（BRAND_NEW_STATE）/, output)
  end

  def test_fails_when_the_app_is_not_found
    assert_check_aborts(/com\.subslife\.app が見つかりません/) { |store| store.app_found = false }
  end

  def test_fails_when_a_key_is_missing_or_malformed
    assert_check_aborts(/鍵がありません: APP_STORE_CONNECT_KEY_ID/) { ENV['APP_STORE_CONNECT_KEY_ID'] = '' }
    assert_check_aborts(/秘密鍵の形が正しくありません/) { ENV['APP_STORE_CONNECT_API_KEY'] = 'broken' }
  end

  def test_fails_without_showing_the_message_from_apple
    detail = { errors: [{ title: 'Forbidden', detail: "Team ID: 'TEAM-SECRET' is not associated" }] }
    { 401 => /鍵が受け付けられませんでした/, 403 => /権限がありません/, 409 => /UnexpectedResponse/ }.each do |status, reason|
      output, message = capture_io do
        assert_raises(SystemExit) { run_status { |store| store.failure = [status, detail] } }
      end
      assert_match(reason, message)
      refute_match(/TEAM-SECRET/, output + message)
    end
  end

  def test_only_reads_from_app_store_connect
    states = AppStore::VERSION_STATE.constants.map { |name| AppStore::VERSION_STATE.const_get(name) }
    states.each do |state|
      check do |store|
        store.versions = [['1.2.0', state]]
        store.draft_items = %w[1]
      end
      refute_empty FakeAppStoreConnect.requests
      assert_equal [:get], FakeAppStoreConnect.requests.map(&:first).uniq, state
    end
  end

  def test_the_workflow_checks_only_unless_another_option_is_chosen
    workflow = YAML.load_file(WORKFLOW_PATH)
    # YAML では、引用符の無い on は true と読まれる。
    input = workflow.fetch(true).dig('workflow_dispatch', 'inputs', 'content')
    assert_equal '確認だけ', input.fetch('options').first
    assert_equal '確認だけ', input.fetch('default')

    script = workflow.dig('jobs', 'register', 'steps').last.fetch('run')
    assert_match(%r{^\s*確認だけ\) bundle exec ruby tools/appstore/store_status\.rb ;;$}, script)
  end
end
