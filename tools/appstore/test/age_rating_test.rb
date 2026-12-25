require_relative 'test_helper'
require_relative '../age_rating'

class AgeRatingTest < Minitest::Test
  include AppStoreTestHelper

  Info = Struct.new(:id)
  Version = Struct.new(:version_string)
  Response = Struct.new(:body)
  FakeApp = Struct.new(:info) do
    def fetch_edit_app_info = info
  end

  def run_with(registered, apply:, accepts: true)
    patches = []
    current = registered.dup
    get = ->(**) { Response.new({ 'data' => { 'id' => 'rating', 'attributes' => current } }) }
    patch = lambda do |attributes:, **|
      patches << attributes
      current = current.merge(attributes) if accepts
    end
    with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, FakeApp.new(Info.new('info'))],
                [AppStore, :editable_version, Version.new('1.0.8')],
                [Spaceship::ConnectAPI, :get_age_rating_declaration, get],
                [Spaceship::ConnectAPI, :patch_age_rating_declaration, patch]]) do
      yield -> { AgeRating.run(apply: apply) }, patches
    end
  end

  def test_does_not_write_without_apply
    run_with(AgeRating.answers.merge('socialMedia' => nil), apply: false) do |action, patches|
      output, = capture_io(&action)
      assert_match(/socialMedia: nil → false/, output)
      assert_empty patches
    end
  end

  def test_writes_only_the_differences
    run_with(AgeRating.answers.merge('socialMedia' => nil), apply: true) do |action, patches|
      capture_io(&action)
      assert_equal [{ 'socialMedia' => false }], patches
    end
  end

  def test_does_not_write_when_already_the_same
    run_with(AgeRating.answers, apply: true) do |action, patches|
      capture_io(&action)
      assert_empty patches
    end
  end

  def test_stops_when_apple_adds_a_question
    run_with(AgeRating.answers.merge('newQuestion' => nil), apply: true) do |action, patches|
      assert_aborts(/newQuestion/, &action)
      assert_empty patches
    end
  end

  def test_stops_when_the_file_has_an_unknown_key
    run_with(AgeRating.answers.reject { |key, _| key == 'gambling' }, apply: true) do |action, patches|
      assert_aborts(/gambling/, &action)
      assert_empty patches
    end
  end

  def test_fails_when_the_answer_is_not_saved
    run_with(AgeRating.answers.merge('socialMedia' => nil), apply: true, accepts: false) do |action, _|
      assert_aborts(/登録後の内容がファイルと違います/, &action)
    end
  end

  def test_optional_keys_are_not_unanswered
    assert_equal ['socialMedia'], AgeRating.unanswered('kidsAgeBand' => nil, 'socialMedia' => nil, 'gambling' => false)
  end
end
