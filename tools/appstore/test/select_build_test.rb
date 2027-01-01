require 'open3'
require 'rbconfig'
require_relative 'test_helper'
require_relative '../select_build'
require_relative 'fake_app_store_connect'

class SelectBuildTest < Minitest::Test
  include AppStoreTestHelper

  APPLE_ERROR = { errors: [{ title: 'Refused', detail: "Team ID: 'TEAM-SECRET' is not associated" }] }.freeze
  BUILDS = [
    { id: 'b20', number: '20', app_version: '1.3.0' },
    { id: 'b19', number: '19', app_version: '1.3.0' },
    { id: 'b18', number: '18', app_version: '1.3.0', state: 'PROCESSING' },
    { id: 'b17', number: '17', app_version: '1.3.0', expired: true },
    { id: 'b16', number: '16', app_version: '1.3.0', encryption: nil },
    { id: 'b15', number: '15', app_version: '1.2.0' },
    { id: 'b14', number: '14', app_version: '1.3.0', state: 'INVALID' },
    { id: 'b13', number: '13', app_version: '1.3.0', state: 'FAILED' }
  ].freeze

  def select(number, expected_version: '1.3.0')
    FakeAppStoreConnect.connect do
      FakeAppStoreConnect.versions = [%w[1.3.0 PREPARE_FOR_SUBMISSION], %w[1.2.0 READY_FOR_DISTRIBUTION]]
      FakeAppStoreConnect.builds = BUILDS
      FakeAppStoreConnect.selected_build = 'b19'
      FakeAppStoreConnect.allowed_writes = [:select_build]
      yield FakeAppStoreConnect if block_given?
      with_stubs([[AppStore, :expected_version, expected_version]]) { BuildSelection.run(number) }
    end
  end

  def failed_output(number = '20', **options, &block)
    capture_io { assert_raises(SystemExit) { select(number, **options, &block) } }
  end

  def assert_stops_without_changes(pattern, number = '20', **options, &block)
    output, message = failed_output(number, **options, &block)
    assert_match(pattern, message)
    assert_empty FakeAppStoreConnect.writes
    refute_match(/✓/, output)
    message
  end

  def test_replaces_the_build_and_reads_it_back
    output, = capture_io { select('20') }
    expected = { 'type' => 'appStoreVersions', 'id' => '1.3.0',
                 'relationships' => { 'build' => { 'data' => { 'type' => 'builds', 'id' => 'b20' } } } }
    assert_equal [[:select_build, expected]], FakeAppStoreConnect.writes
    assert_equal [:get, '/v1/appStoreVersions/1.3.0'], FakeAppStoreConnect.requests.last
    assert_match(/^いまのビルド: 1\.3\.0 \(19\)$/, output)
    assert_match(/^差し替えたあとのビルド: 1\.3\.0 \(20\)$/, output)
    assert_match(/^✓ ビルドを差し替えました/, output)
  end

  def test_selects_a_build_when_none_is_selected
    output, = capture_io { select('20') { |store| store.selected_build = nil } }
    assert_match(/^いまのビルド: 1\.3\.0（ビルドなし）$/, output)
    assert_equal 'b20', FakeAppStoreConnect.selected_build
  end

  def test_changes_nothing_when_the_build_is_already_selected
    output, = capture_io { select('19') }
    assert_match(/すでに選ばれています。何も変えていません/, output)
    assert_empty FakeAppStoreConnect.writes
  end

  def test_stops_before_connecting_when_the_number_is_malformed
    ['a', '1.3.0', '20 ', " 20", "20\n", '-1', '+20', '２０', '20; ls', '1.3.0 (20)'].each do |number|
      assert_match(/何も変えていません/, assert_stops_without_changes(/数字だけで/, number))
      assert_empty FakeAppStoreConnect.requests, number
    end
    assert_stops_without_changes(/番号が空です/, '')
    assert_empty FakeAppStoreConnect.requests
  end

  def test_stops_when_the_build_cannot_be_used
    %w[18 17 15 14 13 99].each do |number|
      assert_match(/何も変えていません/, assert_stops_without_changes(/ビルド #{number} は使えません/, number))
    end
    assert_stops_without_changes(/ビルド 16 は暗号化の申告が済んでいません/, '16')
  end

  def test_stops_when_there_is_no_editable_version
    %w[WAITING_FOR_REVIEW IN_REVIEW READY_FOR_REVIEW PENDING_DEVELOPER_RELEASE READY_FOR_DISTRIBUTION].each do |state|
      message = assert_stops_without_changes(/今は変更できません|編集できるバージョンがありません/) do |store|
        store.versions = [['1.3.0', state]]
      end
      assert_match(/何も変えていません/, message)
    end
  end

  def test_stops_when_the_draft_differs_from_pubspec
    assert_stops_without_changes(/版をそろえてください/, expected_version: '1.4.0')
  end

  def test_stops_without_a_usable_key_or_app
    assert_stops_without_changes(/鍵がありません: APP_STORE_CONNECT_API_KEY/) { ENV['APP_STORE_CONNECT_API_KEY'] = '' }
    assert_stops_without_changes(/com\.subslife\.app が見つかりません/) { |store| store.app_found = false }
  end

  def test_stops_without_changes_when_reading_fails
    message = assert_stops_without_changes(/鍵が受け付けられませんでした/) { |store| store.failure = [401, APPLE_ERROR] }
    refute_match(/TEAM-SECRET/, message)
  end

  def test_fails_without_showing_the_message_from_apple_when_refused
    { 403 => /ビルドを選ぶ権限がありません/, 409 => /差し替わっている場合もあります/, 500 => /差し替わっている場合もあります/ }.each do |status, reason|
      output, message = failed_output { |store| store.write_responses = { select_build: [status, APPLE_ERROR] } }
      assert_match(reason, message)
      refute_match(/TEAM-SECRET|✓/, output + message)
    end
  end

  def test_says_the_build_was_replaced_when_it_cannot_be_read_back
    [[404, APPLE_ERROR], [500, APPLE_ERROR], [200, {}]].each do |response|
      output, message = failed_output { |store| store.read_back_failure = response }
      assert_match(/差し替えましたが、読み直せませんでした.*「確認だけ」/, message)
      refute_match(/TEAM-SECRET|✓/, output + message)
    end
  end

  def test_fails_when_the_build_is_not_selected_after_all
    output, message = failed_output { |store| store.ignored_writes = [:select_build] }
    assert_match(/ビルド 20 が選ばれていません/, message)
    assert_match(/^差し替えたあとのビルド: 1\.3\.0 \(19\)$/, output)
  end

  def test_the_script_checks_the_given_number
    script = File.expand_path('../select_build.rb', __dir__)
    { [] => /使い方/, [''] => /番号が空です/, ['x'] => /数字だけで/ }.each do |arguments, reason|
      _, message, status = Open3.capture3(RbConfig.ruby, script, *arguments)
      assert_match(reason, message.force_encoding('UTF-8'))
      refute_predicate status, :success?
    end
  end
end
