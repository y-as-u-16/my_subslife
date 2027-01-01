require 'open3'
require 'rbconfig'
require_relative 'test_helper'
require_relative '../submit_for_review'
require_relative 'fake_app_store_connect'

# GitHub Actions からの申請（--submit-selected）を、通信まで通して確かめる。
class SubmitSelectedTest < Minitest::Test
  include AppStoreTestHelper

  APPLE_ERROR = { errors: [{ title: 'Refused', detail: "Team ID: 'TEAM-SECRET' is not associated" }] }.freeze
  BUILDS = [
    { id: 'b20', number: '20', app_version: '1.3.0' },
    { id: 'b19', number: '19', app_version: '1.3.0' }
  ].freeze
  TARGET = '1.3.0 (20)'.freeze

  def submit(target, option: '--submit-selected', expected_version: '1.3.0')
    FakeAppStoreConnect.connect do
      FakeAppStoreConnect.versions = [%w[1.3.0 PREPARE_FOR_SUBMISSION], %w[1.2.0 READY_FOR_DISTRIBUTION]]
      FakeAppStoreConnect.builds = BUILDS
      FakeAppStoreConnect.selected_build = 'b20'
      FakeAppStoreConnect.age_rating = AgeRating.answers
      FakeAppStoreConnect.allowed_writes = %i[create_draft add_item submit]
      yield FakeAppStoreConnect if block_given?
      with_stubs([[AppStore, :expected_version, expected_version], [ReviewSubmission, :sleep, nil]]) do
        ReviewSubmission.run_command([option, target])
      end
    end
  end

  def operations
    FakeAppStoreConnect.writes.map(&:first)
  end

  def failed_output(target = TARGET, **options, &block)
    output, message = capture_io { assert_raises(SystemExit) { submit(target, **options, &block) } }
    refute_match(/TEAM-SECRET|✓/, output + message)
    message
  end

  def assert_not_submitted(pattern, target = TARGET, **options, &block)
    assert_match(pattern, failed_output(target, **options, &block))
    assert_empty operations
  end

  def test_submits_when_the_version_and_the_selected_build_match
    output, = capture_io { submit(TARGET) }
    assert_equal %i[create_draft add_item submit], operations
    assert_equal({ 'submitted' => true }, FakeAppStoreConnect.writes.last.last.fetch('attributes'))
    assert_match(/✓ 1\.3\.0 \(20\) を審査に申請しました。公開方法: 承認されたら自動で公開/, output)
  end

  def test_stops_without_selecting_when_another_build_is_selected
    assert_not_submitted(/選ばれているビルドは 19 で、20 ではありません。申請していません/) { |store| store.selected_build = 'b19' }
    assert_not_submitted(/選ばれているビルドは なし で/) { |store| store.selected_build = nil }
  end

  def test_only_the_option_for_the_mac_selects_another_build
    capture_io do
      submit(TARGET, option: '--submit') do |store|
        store.selected_build = 'b19'
        store.allowed_writes += [:select_build]
      end
    end
    assert_equal %i[select_build create_draft add_item submit], operations
  end

  def test_stops_when_the_target_is_empty_or_malformed
    ['', '1.3.0', '20', '1.3.0(20)', "1.3.0 (20)\n", '1.3.0 (20); ls', '１.３.０ (20)'].each do |target|
      assert_not_submitted(/の形で指定してください。申請していません/, target)
      assert_empty FakeAppStoreConnect.requests, target
    end
  end

  def test_stops_when_the_version_or_build_does_not_match
    assert_not_submitted(/1\.2\.0 は申請できません/, '1.2.0 (20)')
    assert_not_submitted(/ビルド 99 は使えません.*申請していません/, '1.3.0 (99)')
    assert_not_submitted(/版をそろえてください/, expected_version: '1.4.0')
  end

  def test_stops_when_something_blocks_the_submission
    reason = /問題が残っているため、申請していません/
    assert_not_submitted(reason) { |store| store.submissions = %w[WAITING_FOR_REVIEW] }
    assert_not_submitted(reason) { |store| store.submissions = %w[UNRESOLVED_ISSUES] }
    assert_not_submitted(reason) { |store| store.draft_items = %w[1] }
    assert_not_submitted(reason) { |store| store.release_type = 'UNKNOWN' }
    assert_not_submitted(reason) { |store| store.age_rating = AgeRating.answers.merge('advertising' => false) }
    assert_not_submitted(reason) { |store| store.age_rating = AgeRating.answers.merge('newQuestion' => nil) }
  end

  def test_stops_without_a_key_or_when_reading_fails
    assert_not_submitted(/鍵がありません: APP_STORE_CONNECT_API_KEY/) { ENV['APP_STORE_CONNECT_API_KEY'] = '' }
    assert_not_submitted(/鍵が受け付けられませんでした/) { |store| store.failure = [401, APPLE_ERROR] }
    assert_not_submitted(/UnexpectedResponse/) { |store| store.failure = [409, APPLE_ERROR] }
  end

  def test_says_nothing_was_submitted_when_the_preparation_fails
    %i[create_draft add_item].each do |operation|
      { 403 => /審査へ申請する権限がありません。まだ申請していません/, 409 => /まだ申請していません.*「確認だけ」/, 500 => /まだ申請していません/ }
        .each do |status, reason|
          message = failed_output do |store|
            store.write_responses = { operation => [status, APPLE_ERROR] }
            store.ignored_writes = [operation]
          end
          assert_match(reason, message)
          refute_includes operations, :submit
        end
    end
  end

  def test_says_the_submission_may_have_arrived_when_sending_fails
    [403, 409, 500].each do |status|
      message = failed_output { |store| store.write_responses = { submit: [status, APPLE_ERROR] } }
      assert_match(/届いている場合もあります.*「確認だけ」/, message)
    end
  end

  def test_says_the_result_is_unknown_when_it_cannot_be_confirmed
    message = failed_output { |store| store.ignored_writes = [:submit] }
    assert_match(/審査待ちになったことを確かめられません.*「確認だけ」/, message)

    message = failed_output do |store|
      store.on_write = ->(operation) { store.read_back_failure = [409, APPLE_ERROR] if operation == :submit }
    end
    assert_match(/届いている場合もあります/, message)
  end

  def test_stops_when_the_build_changes_before_submitting
    version = Struct.new(:id, :build).new('1.3.0', Struct.new(:id, :version).new('b19', '19'))
    message = with_stubs([[BuildSelection, :current, version]]) { failed_output }
    assert_match(/選ばれているビルドは 19 で/, message)
    assert_empty operations
  end

  def test_does_not_send_when_the_build_changes_while_preparing
    message = failed_output do |store|
      store.on_write = ->(operation) { store.selected_build = 'b19' if operation == :add_item }
    end
    assert_match(/ビルドが 20 から変わりました。まだ申請していません/, message)
    assert_equal %i[create_draft add_item], operations
  end

  def test_the_script_never_submits_without_a_complete_target
    script = File.expand_path('../submit_for_review.rb', __dir__)
    { ['--submit-selected'] => /使い方/, ['--submit-selected', ''] => /の形で指定/, ['--other', TARGET] => /使い方/ }.each do |arguments, reason|
      _, message, status = Open3.capture3(RbConfig.ruby, script, *arguments)
      assert_match(reason, message.force_encoding('UTF-8'))
      refute_predicate status, :success?
    end
  end
end
