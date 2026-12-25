require_relative 'test_helper'
require_relative '../submit_for_review'

class SubmitForReviewTest < Minitest::Test
  include AppStoreTestHelper

  Build = Struct.new(:id, :version, :processing_state, :expired, :uses_non_exempt_encryption)
  Submission = Struct.new(:state)

  class FakeVersion
    attr_accessor :build, :app_version_state, :release_type, :ignores_selection
    attr_reader :selections

    def initialize(build)
      @build = build
      @app_version_state = 'PREPARE_FOR_SUBMISSION'
      @release_type = 'AFTER_APPROVAL'
      @selections = []
    end

    def id = 'version'
    def version_string = '1.0.8'
    def earliest_release_date = nil

    def select_build(build_id:)
      selections << build_id
      self.build = Build.new(build_id, '15', 'VALID', false, false) unless ignores_selection
    end
  end

  class FakeApp
    attr_accessor :in_progress, :draft, :fails_on_submit
    attr_reader :log, :items

    def initialize(version, final_state)
      @version = version
      @final_state = final_state
      @in_progress = []
      @log = []
      @items = []
    end

    def id = 'app'
    def get_in_progress_review_submissions(**) = in_progress
    def get_ready_review_submission(**) = draft

    def create_review_submission(**)
      log << [:create]
      self
    end

    def add_app_store_version_to_review_items(app_store_version_id:)
      log << [:add, app_store_version_id]
      @version.app_version_state = 'READY_FOR_REVIEW'
    end

    def submit_for_review
      raise 'timeout' if fails_on_submit

      log << [:submit]
      @version.app_version_state = @final_state
    end
  end

  def setup
    @build = Build.new('b15', '15', 'VALID', false, false)
    @builds = [@build, Build.new('b14', '14', 'PROCESSING', false, false), Build.new('b13', '13', 'VALID', true, false),
               Build.new('b12', '12', 'VALID', false, nil)]
    @version = FakeVersion.new(@build)
    @app = FakeApp.new(@version, 'WAITING_FOR_REVIEW')
    @rating = { 'attributes' => AgeRating.answers }
  end

  def run_submission(target, &assertion)
    with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, @app], [AppStore, :editable_version, @version],
                [AgeRating, :fetch, @rating], [Spaceship::ConnectAPI::Build, :all, @builds],
                [Spaceship::ConnectAPI::AppStoreVersion, :get, @version]]) do
      assertion.call(-> { ReviewSubmission.run(target) })
    end
  end

  def assert_not_submitted(target, reason)
    run_submission(target) { |action| assert_aborts(reason, &action) }
    assert_empty @app.log
  end

  def test_only_shows_without_a_target
    run_submission(nil) do |action|
      output, = capture_io(&action)
      assert_match(/選択中のビルド: 15/, output)
      assert_match(/承認されたら自動で公開/, output)
    end
    assert_empty @app.log
  end

  def test_submits_the_matching_version_and_build
    run_submission('1.0.8 (15)') { |action| capture_io(&action) }
    assert_equal [[:create], [:add, 'version'], [:submit]], @app.log
    assert_empty @version.selections
  end

  def test_reuses_an_empty_draft
    @app.draft = @app
    run_submission('1.0.8 (15)') { |action| capture_io(&action) }
    assert_equal [[:add, 'version'], [:submit]], @app.log
  end

  def test_stops_when_the_build_cannot_be_selected
    @version.build = nil
    @version.ignores_selection = true
    assert_not_submitted('1.0.8 (15)', /選べませんでした/)
  end

  def test_stops_when_the_release_type_is_unknown
    @version.release_type = 'UNKNOWN'
    assert_not_submitted('1.0.8 (15)', /申請していません/)
  end

  def test_stops_when_the_age_rating_differs_from_the_file
    @rating = { 'attributes' => AgeRating.answers.merge('advertising' => false) }
    assert_not_submitted('1.0.8 (15)', /申請していません/)
  end

  def test_tells_a_rejected_submission_from_one_in_review
    assert_nil ReviewSubmission.in_progress_problem([])
    assert_match(/すでに審査/, ReviewSubmission.in_progress_problem([Submission.new('IN_REVIEW')]))
    assert_match(/却下/, ReviewSubmission.in_progress_problem([Submission.new('UNRESOLVED_ISSUES')]))
  end

  def test_warns_against_retrying_when_submitting_fails
    @app.fails_on_submit = true
    run_submission('1.0.8 (15)') { |action| assert_aborts(/やり直す前に/, &action) }
  end

  def test_selects_the_build_before_submitting
    @version.build = nil
    run_submission('1.0.8 (15)') { |action| capture_io(&action) }
    assert_equal 'b15', @version.build.id
    assert_equal [:submit], @app.log.last
  end

  def test_rejects_a_malformed_target
    ['1.0.8', '15', '1.0.8(15)', 'x1.0.8 (15)', "1.0.8 (15)\n", ''].each { |target| assert_not_submitted(target, /の形で指定/) }
  end

  def test_rejects_another_version
    assert_not_submitted('1.0.9 (15)', /1\.0\.9 は申請できません/)
  end

  def test_rejects_builds_that_cannot_be_used
    %w[14 13 99].each { |number| assert_not_submitted("1.0.8 (#{number})", /ビルド #{number} は使えません/) }
  end

  def test_rejects_a_build_without_the_encryption_answer
    assert_not_submitted('1.0.8 (12)', /暗号化の申告/)
  end

  def test_stops_when_the_age_rating_is_unanswered
    @rating = { 'attributes' => AgeRating.answers.merge('socialMedia' => nil) }
    assert_not_submitted('1.0.8 (15)', /申請していません/)
  end

  def test_stops_when_something_is_already_in_review
    @app.in_progress = [Submission.new('WAITING_FOR_REVIEW')]
    assert_not_submitted('1.0.8 (15)', /申請していません/)
  end

  def test_stops_when_the_draft_already_has_items
    @app.items << Object.new
    @app.draft = @app
    assert_not_submitted('1.0.8 (15)', /申請していません/)
  end

  def test_reports_when_the_state_does_not_change_after_submitting
    @app = FakeApp.new(@version, 'READY_FOR_REVIEW')
    with_stubs([[Spaceship::ConnectAPI::AppStoreVersion, :get, @version]]) do
      assert_aborts(/確かめられません/) { ReviewSubmission.submit(@app, @version, @build, interval: 0) }
    end
    assert_equal [:submit], @app.log.last
  end

  def test_does_not_submit_when_the_version_never_becomes_ready
    @app.define_singleton_method(:add_app_store_version_to_review_items) { |**| log << [:add] }
    with_stubs([[Spaceship::ConnectAPI::AppStoreVersion, :get, @version]]) do
      assert_aborts(/申請できる状態になりません/) { ReviewSubmission.submit(@app, @version, @build, interval: 0) }
    end
    assert_equal [[:create], [:add]], @app.log
  end
end
