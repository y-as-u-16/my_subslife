require 'open3'
require 'rbconfig'
require 'yaml'
require_relative 'test_helper'
require_relative '../create_version'
require_relative 'fake_app_store_connect'

class CreateVersionTest < Minitest::Test
  include AppStoreTestHelper

  WORKFLOW_PATH = File.expand_path('../../../.github/workflows/store-listing.yml', __dir__)
  LIVE = [%w[1.2.0 READY_FOR_DISTRIBUTION], %w[1.1.0 READY_FOR_DISTRIBUTION], %w[1.0 REPLACED_WITH_NEW_VERSION]].freeze
  APPLE_ERROR = { errors: [{ title: 'Refused', detail: "Team ID: 'TEAM-SECRET' is not associated" }] }.freeze

  def create(number, expected_version: number)
    FakeAppStoreConnect.connect do
      FakeAppStoreConnect.versions = LIVE
      FakeAppStoreConnect.created_attributes = {}
      yield FakeAppStoreConnect if block_given?
      with_stubs([[AppStore, :expected_version, expected_version]]) { VersionCreation.run(number) }
    end
  end

  def failed_output(number = '1.3.0', **options, &block)
    capture_io { assert_raises(SystemExit) { create(number, **options, &block) } }
  end

  def assert_stops_without_creating(pattern, number = '1.3.0', **options, &block)
    _, message = failed_output(number, **options, &block)
    assert_match(pattern, message)
    assert_empty FakeAppStoreConnect.creations
    assert_empty FakeAppStoreConnect.requests.map(&:first) - [:get]
    message
  end

  def test_creates_a_version_released_automatically_after_approval
    output, = capture_io { create('1.3.0') }
    expected = {
      'type' => 'appStoreVersions',
      'attributes' => { 'versionString' => '1.3.0', 'platform' => 'IOS', 'releaseType' => 'AFTER_APPROVAL' },
      'relationships' => { 'app' => { 'data' => { 'type' => 'apps', 'id' => FakeAppStoreConnect::APP_ID } } }
    }
    assert_equal [expected], FakeAppStoreConnect.creations
    assert_equal [:get, '/v1/appStoreVersions/new'], FakeAppStoreConnect.requests.last
    assert_match(/^作ったバージョン: 1\.3\.0（申請の準備中: PREPARE_FOR_SUBMISSION）$/, output)
    assert_match(/^公開方法: 承認されたら自動で公開$/, output)
    assert_match(/^✓ バージョンを作りました/, output)
  end

  def test_stops_before_connecting_when_the_number_is_malformed
    ['1.3', '1.3.0.1', 'v1.3.0', '1.3.0+12', ' 1.3.0', "1.3.0\n", '1.03.0', '１.３.０', '1.3.0; ls'].each do |number|
      message = assert_stops_without_creating(/1\.2\.3 の形で/, number)
      assert_match(/何も変えていません/, message)
      assert_empty FakeAppStoreConnect.requests, number
    end
    assert_stops_without_creating(/番号が空です/, '')
  end

  def test_stops_before_connecting_when_the_number_differs_from_pubspec
    assert_stops_without_creating(/入力した番号は 1\.3\.0、pubspec\.yaml は 1\.2\.0/, expected_version: '1.2.0')
    assert_empty FakeAppStoreConnect.requests
  end

  def test_stops_when_the_number_is_not_newer_than_the_live_version
    %w[1.2.0 1.1.9].each { |number| assert_stops_without_creating(/公開中の 1\.2\.0 より新しくありません/, number) }
  end

  def test_compares_versions_as_numbers
    capture_io { create('1.10.0') { |store| store.versions = [%w[1.9.0 READY_FOR_DISTRIBUTION]] } }
    assert_equal 1, FakeAppStoreConnect.creations.size
    assert_stops_without_creating(/公開中の 1\.10\.0 より/, '1.9.0') do |store|
      store.versions = %w[1.9.0 1.10.0 1.2.0].map { |number| [number, 'READY_FOR_DISTRIBUTION'] }
    end
  end

  def test_stops_when_any_version_is_in_progress
    known = AppStore::VERSION_STATE.constants.map { |name| AppStore::VERSION_STATE.const_get(name) }
    finished = %w[READY_FOR_DISTRIBUTION REPLACED_WITH_NEW_VERSION]
    (known - finished + ['BRAND_NEW_STATE']).each do |state|
      %w[1.2.5 1.3.0].each do |number|
        assert_stops_without_creating(/進行中のバージョンがすでにあります: #{number}（.*#{state}）/) do |store|
          store.versions = LIVE + [[number, state]]
        end
      end
    end
  end

  def test_stops_when_the_live_version_cannot_be_read
    assert_stops_without_creating(/公開中のバージョンを読み取れません/) { |store| store.versions = [] }
  end

  def test_stops_without_a_usable_key_or_app
    assert_stops_without_creating(/鍵がありません: APP_STORE_CONNECT_API_KEY/) { ENV['APP_STORE_CONNECT_API_KEY'] = '' }
    assert_stops_without_creating(/秘密鍵の形が正しくありません/) { ENV['APP_STORE_CONNECT_API_KEY'] = 'broken' }
    assert_stops_without_creating(/com\.subslife\.app が見つかりません/) { |store| store.app_found = false }
  end

  def test_stops_without_creating_when_reading_fails
    message = assert_stops_without_creating(/鍵が受け付けられませんでした/) { |store| store.failure = [401, APPLE_ERROR] }
    refute_match(/TEAM-SECRET/, message)
    message = assert_stops_without_creating(/読み取れませんでした/) { |store| store.list_failure = [409, APPLE_ERROR] }
    refute_match(/TEAM-SECRET/, message)
  end

  def test_fails_without_showing_the_message_from_apple_when_creation_is_refused
    { 403 => /バージョンを作る権限がありません/, 409 => /作られている場合もあります/, 500 => /作られている場合もあります/ }.each do |status, reason|
      output, message = failed_output { |store| store.creation_failure = [status, APPLE_ERROR] }
      assert_match(reason, message)
      refute_match(/TEAM-SECRET/, output + message)
      refute_match(/✓/, output)
    end
  end

  def test_points_to_the_agreement_that_blocks_creation
    code = 'FORBIDDEN.REQUIRED_AGREEMENTS_MISSING_OR_EXPIRED'
    _, message = failed_output { |store| store.creation_failure = [403, { errors: [{ code: code }] }] }
    assert_match(/契約に、同意が要るもの/, message)
  end

  def test_says_the_version_may_exist_when_the_creation_response_is_unreadable
    _, message = failed_output { |store| store.creation_failure = [201, {}] }
    assert_match(/作られている場合もあります/, message)
  end

  def test_says_the_version_was_created_when_it_cannot_be_read_back
    [[404, APPLE_ERROR], [500, APPLE_ERROR], [200, {}], [200, { data: [] }]].each do |response|
      output, message = failed_output { |store| store.read_back_failure = response }
      assert_equal 1, FakeAppStoreConnect.creations.size
      assert_match(/作りましたが、読み直せませんでした/, message)
      refute_match(/TEAM-SECRET|✓/, output + message)
    end
  end

  def test_the_script_checks_the_given_number
    script = File.expand_path('../create_version.rb', __dir__)
    { [] => /使い方/, ['1.3'] => /1\.2\.3 の形で/ }.each do |arguments, reason|
      _, message, status = Open3.capture3(RbConfig.ruby, script, *arguments)
      assert_match(reason, message.force_encoding('UTF-8'))
      refute_predicate status, :success?
    end
  end

  def test_fails_when_the_created_version_is_not_as_requested
    { 'versionString' => ['1.3.1', /番号が予定と違います/], 'appVersionState' => ['REJECTED', /状態が予定と違います/],
      'releaseType' => ['MANUAL', /公開方法が予定と違います/] }.each do |attribute, (value, reason)|
      output, message = failed_output { |store| store.created_attributes = { attribute => value } }
      assert_match(reason, message)
      assert_match(/^作ったバージョン: /, output)
      refute_match(/✓/, output)
    end
  end

  def test_the_workflow_uses_the_keys_only_on_main
    job = YAML.load_file(WORKFLOW_PATH).dig('jobs', 'register')
    assert_equal "github.ref == 'refs/heads/main'", job.fetch('if')
    checkout = job.fetch('steps').find { |step| step['uses'].to_s.start_with?('actions/checkout@') }
    assert_equal 'main', checkout.dig('with', 'ref')
  end

  def test_the_workflow_creates_a_version_only_when_chosen
    workflow = YAML.load_file(WORKFLOW_PATH)
    # YAML では、引用符の無い on は true と読まれる。
    inputs = workflow.fetch(true).dig('workflow_dispatch', 'inputs')
    assert_includes inputs.dig('content', 'options'), 'バージョンを作る'
    refute inputs.dig('version', 'required')

    step = workflow.dig('jobs', 'register', 'steps').last
    assert_equal '${{ inputs.version }}', step.dig('env', 'VERSION')
    refute_includes step.fetch('run'), '${{'
    creating = step.fetch('run').lines.grep(/create_version/).map(&:strip)
    assert_equal ['バージョンを作る) bundle exec ruby tools/appstore/create_version.rb "$VERSION" ;;'], creating
  end
end
