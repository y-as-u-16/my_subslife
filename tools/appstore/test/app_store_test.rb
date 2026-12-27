require_relative 'test_helper'
require_relative '../app_store'

class AppStoreTest < Minitest::Test
  include AppStoreTestHelper

  Version = Struct.new(:version_string, :app_version_state)
  Localization = Struct.new(:locale)
  Draft = Struct.new(:items)
  FakeApp = Struct.new(:version, :draft) do
    def get_edit_app_store_version(**) = version
    def get_ready_review_submission(**) = draft
  end

  def editable(version, draft: nil)
    with_stubs([[AppStore, :expected_version, '1.0.8']]) { AppStore.editable_version(FakeApp.new(version, draft)) }
  end

  def test_returns_the_matching_editable_version
    version = Version.new('1.0.8', 'PREPARE_FOR_SUBMISSION')
    assert_same version, editable(version)
  end

  def test_stops_when_the_version_differs_from_pubspec
    assert_aborts(/版をそろえてください/) { editable(Version.new('1.0.9', 'PREPARE_FOR_SUBMISSION')) }
  end

  def test_stops_when_the_version_is_waiting_for_review
    assert_aborts(/今は変更できません/) { editable(Version.new('1.0.8', 'WAITING_FOR_REVIEW')) }
  end

  def test_stops_when_there_is_no_editable_version
    assert_aborts(/編集できるバージョンがありません/) { editable(nil) }
    assert_aborts(/編集できるバージョンがありません/) { editable(nil, draft: Draft.new([])) }
  end

  def test_points_to_the_draft_left_by_an_interrupted_submission
    assert_aborts(/審査用の下書きに入ったまま/) { editable(nil, draft: Draft.new([Object.new])) }
  end

  def test_reads_the_version_without_the_build_number
    assert_match(/\A\d+\.\d+\.\d+\z/, AppStore.expected_version)
  end

  def test_finds_the_localization_of_the_chosen_language
    japanese = Localization.new('ja')
    english = Localization.new('en-US')
    assert_same japanese, AppStore.in_locale([english, japanese], 'ja')
    assert_same english, AppStore.in_locale([english, japanese], 'en-US')
    assert_aborts(/ja がありません/) { AppStore.in_locale([english], 'ja') }
  end

  def test_names_the_missing_key_without_connecting
    original = ENV.to_h
    AppStore::KEY_NAMES.each { |name| ENV[name] = 'secret-value' }
    ENV['APP_STORE_CONNECT_API_KEY'] = ''
    _, message = capture_io { assert_raises(SystemExit) { AppStore.connect! } }
    assert_match(/APP_STORE_CONNECT_API_KEY/, message)
    refute_match(/secret-value/, message)
  ensure
    ENV.replace(original)
  end
end
